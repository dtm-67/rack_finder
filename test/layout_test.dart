import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rack_finder/backup.dart';
import 'package:rack_finder/csv.dart';
import 'package:rack_finder/inventory.dart';
import 'package:rack_finder/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Part partAt(String partNo, Map<String, int> stock, {int? id}) => Part(
  id: id,
  partNo: partNo,
  name: 'Test part',
  stock: [
    for (final MapEntry(:key, :value) in stock.entries)
      StockLine(RackCode.tryParse(key)!, value),
  ],
);

Matcher inUse(List<String> places) => throwsA(
  isA<LayoutInUse>().having((e) => e.places.map((c) => '$c'), 'places', places),
);

void main() {
  late Inventory inventory;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    inventory = await Inventory.open(path: inMemoryDatabasePath, seed: false);
  });
  tearDown(() => inventory.close());

  /// A database file as version 1.3.0 of the app left it.
  Future<String> version2(List<(int, String, int)> stock) async {
    final dir = await Directory.systemTemp.createTemp('rack_finder');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/old.db';
    const place =
        'part_id INTEGER NOT NULL REFERENCES parts(id) ON DELETE CASCADE, '
        'rack INTEGER NOT NULL, level TEXT NOT NULL, ';
    final old = await openDatabase(
      path,
      version: 2,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE parts (id INTEGER PRIMARY KEY, '
          'part_no TEXT NOT NULL UNIQUE COLLATE NOCASE, name TEXT NOT NULL, '
          "brand TEXT NOT NULL DEFAULT '', models TEXT NOT NULL DEFAULT '', "
          'price REAL)',
        );
        await db.execute(
          'CREATE TABLE stock ($place qty INTEGER NOT NULL CHECK (qty >= 0), '
          'PRIMARY KEY (part_id, rack, level))',
        );
        await db.execute(
          'CREATE TABLE movements (id INTEGER PRIMARY KEY, $place '
          'change INTEGER NOT NULL, reason TEXT NOT NULL, at INTEGER NOT NULL)',
        );
      },
    );
    await old.insert('parts', {'id': 1, 'part_no': 'OLD-1', 'name': 'Kept'});
    for (final (rack, level, qty) in stock) {
      final at = {'part_id': 1, 'rack': rack, 'level': level};
      await old.insert('stock', {...at, 'qty': qty});
      await old.insert('movements', {
        ...at,
        'change': qty,
        'reason': 'stockIn',
        'at': 1000,
      });
    }
    await old.close();
    return path;
  }

  test(
    'updating from 1.3.0 keeps stock, history and the usual racks',
    () async {
      final path = await version2([(2, 'A', 6)]);
      final upgraded = await Inventory.open(path: path, seed: false);
      addTearDown(upgraded.close);
      expect(upgraded.layout, RackLayout.standard);
      expect(upgraded.parts.single.totalQty, 6);
      expect(upgraded.history(1).single.change, 6);
    },
  );

  test('updating makes room for stock outside the usual racks', () async {
    final path = await version2([(40, 'A', 1), (2, 'I', 1)]);
    final upgraded = await Inventory.open(path: path, seed: false);
    addTearDown(upgraded.close);
    expect(upgraded.layout, const RackLayout(40, 9));
  });

  test('the layout is remembered after closing the app', () async {
    final path = await version2([]);
    final first = await Inventory.open(path: path, seed: false);
    await first.setLayout(const RackLayout(10, 4));
    await first.close();
    final second = await Inventory.open(path: path, seed: false);
    addTearDown(second.close);
    expect(second.layout, const RackLayout(10, 4));
  });

  test('limits are 1 to 99 racks and 1 to 12 rows', () {
    expect(RackLayout.tryCreate(1, 1), isNotNull);
    expect(RackLayout.tryCreate(99, 12)!.lastLevel, 'L');
    for (final (racks, rows) in [(0, 1), (100, 1), (1, 0), (1, 13)]) {
      expect(RackLayout.tryCreate(racks, rows), isNull);
    }
    expect(RackLayout.tryCreate(null, 7), isNull);
  });

  test('the example code always fits the layout', () {
    for (final (racks, rows) in [(1, 1), (5, 2), (36, 7), (99, 12)]) {
      final layout = RackLayout(racks, rows);
      expect(layout.contains(layout.example), isTrue, reason: '$racks $rows');
    }
    expect('${RackLayout.standard.example}', '14B');
  });

  test('cannot remove places with parts, even with 0 pieces', () async {
    await inventory.save(partAt('A', {'1A': 5, '30A': 1}));
    await inventory.save(partAt('B', {'2G': 0, '30A': 4}));
    await expectLater(
      inventory.setLayout(const RackLayout(10, 4)),
      inUse(['2G', '30A']),
    );
    expect(inventory.layout, RackLayout.standard);
    expect(inventory.parts, hasLength(2));
    await inventory.setLayout(const RackLayout(30, 7));
    expect(inventory.layout, const RackLayout(30, 7));
  });

  test('old history does not block shrinking, or break the backup', () async {
    await inventory.save(partAt('A', {'30G': 5}));
    final id = inventory.parts.single.id!;
    await inventory.save(partAt('A', {'1A': 5}, id: id));
    await inventory.setLayout(const RackLayout(3, 2));

    final text = encodeBackup(inventory.backup());
    await inventory.deleteAll();
    await inventory.setLayout(const RackLayout(50, 5));
    await inventory.restore(decodeBackup(text));

    expect(inventory.layout, const RackLayout(3, 2));
    final restored = inventory.parts.single;
    expect(restored.totalQty, 5);
    expect(
      inventory.history(restored.id!).map((m) => '${m.code}'),
      containsAll(['30G', '1A']),
    );
  });

  test('stock beyond the largest layout does not block changes', () async {
    final path = await version2([(120, 'A', 1)]);
    final upgraded = await Inventory.open(path: path, seed: false);
    addTearDown(upgraded.close);
    expect(upgraded.layout.racks, 99);
    await upgraded.setLayout(const RackLayout(20, 7));
    expect(upgraded.layout.racks, 20);
    expect(upgraded.parts.single.totalQty, 1);
  });

  test('a backup from 1.3.0 restores and keeps the phone layout', () async {
    String old(String code) => jsonEncode({
      'app': 'rack_finder',
      'format': 1,
      'parts': [
        {
          'partNo': 'OLD-1',
          'name': 'Kept',
          'brand': '',
          'models': '',
          'price': null,
          'stock': [
            {'code': code, 'qty': 3},
          ],
          'history': [
            {'code': code, 'change': 3, 'reason': 'stockIn', 'at': 1000},
          ],
        },
      ],
    });
    await inventory.setLayout(const RackLayout(10, 4));
    await inventory.restore(decodeBackup(old('2A')));
    expect(inventory.layout, const RackLayout(10, 4));
    // Grows when the stock would not fit.
    await inventory.restore(decodeBackup(old('36G')));
    expect(inventory.layout, RackLayout.standard);
    expect(inventory.parts.single.totalQty, 3);
  });

  test('a backup with an impossible layout is refused', () {
    for (final layout in [
      {'racks': 0, 'rows': 7},
      {'racks': 500, 'rows': 7},
      {'racks': 5},
      {'racks': 'x', 'rows': 7},
    ]) {
      final text = jsonEncode({
        'app': 'rack_finder',
        'format': 2,
        'layout': layout,
        'parts': <Object>[],
      });
      expect(
        () => decodeBackup(text),
        throwsA(isA<BadBackup>()),
        reason: '$layout',
      );
    }
  });

  test('a backup that cannot be stored leaves the layout alone', () async {
    final same = partAt('A', {'1A': 1});
    await expectLater(
      inventory.restore(
        Backup([same, same], const {}, layout: const RackLayout(5, 5)),
      ),
      throwsA(isA<BadBackup>()),
    );
    expect(inventory.layout, RackLayout.standard);
  });

  test('CSV import follows the layout and never adds racks', () async {
    const csv = 'P-1,One,1,63B\nP-2,Two,1,2K\nP-3,Three,1,3C';
    final standard = parseStockCsv(csv, RackLayout.standard);
    expect(standard.rows.map((r) => r.partNo), ['P-3']);
    expect(standard.errors.map((e) => e.value), ['63B', '2K']);
    expect(parseStockCsv(csv, const RackLayout(99, 12)).errors, isEmpty);

    await inventory.importRows(standard.rows);
    expect(inventory.layout, RackLayout.standard);
  });
}
