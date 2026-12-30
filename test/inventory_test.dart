import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rack_finder/backup.dart';
import 'package:rack_finder/csv.dart';
import 'package:rack_finder/inventory.dart';
import 'package:rack_finder/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

  const part = Part(
    partNo: 'T-1',
    name: 'Test filter',
    stock: [StockLine(RackCode(2, 'A'), 2), StockLine(RackCode(11, 'B'), 3)],
  );

  test('adds, edits and deletes a part with its locations', () async {
    await inventory.save(part);
    expect(inventory.parts.single.totalQty, 5);

    await inventory.save(
      Part(
        id: inventory.parts.single.id,
        partNo: 'T-1',
        name: 'Renamed',
        price: 99.5,
        stock: const [StockLine(RackCode(14, 'B'), 7)],
      ),
    );
    final edited = inventory.parts.single;
    expect(edited.name, 'Renamed');
    expect(edited.price, 99.5);
    expect(edited.totalQty, 7);

    await inventory.delete(edited.id!);
    expect(inventory.parts, isEmpty);
    // The stock rows go too, so a re-added part starts clean.
    await inventory.save(part);
    expect(inventory.parts.single.totalQty, 5);
  });

  test('rejects a duplicate part number, whatever the case', () async {
    await inventory.save(part);
    await expectLater(
      inventory.save(const Part(partNo: 't-1', name: 'Copy')),
      throwsA(isA<DuplicatePartNumber>()),
    );
    expect(inventory.parts, hasLength(1));
  });

  test('searches by name, part number and rack code', () async {
    await inventory.save(part);
    final saved = inventory.parts.single;
    for (final q in ['filter', 't-1', '11b', '2A', '']) {
      expect(saved.matches(q), isTrue, reason: q);
    }
    // 1B must not match 11B.
    expect(saved.matches('1B'), isFalse);
  });

  test(
    'imports CSV, reports bad rows, and does not double on re-import',
    () async {
      const text =
          'part_no,name,qty,rack,brand,models,price\n'
          'A-1,"Seal, rear",4,14b,Acme,"LPT 1613, LPT 2518","1,250"\n'
          'A-1,"Seal, rear",1,2C\n'
          'A-2,Bad qty,many,3A\n'
          'A-3,Bad rack,1,shelf\n';
      final result = parseStockCsv(text, RackLayout.standard);
      expect(result.rows, hasLength(2));
      expect(result.errors, hasLength(2));

      await inventory.importRows(result.rows);
      await inventory.importRows(result.rows);
      final saved = inventory.parts.single;
      expect(saved.totalQty, 5);
      expect(saved.name, 'Seal, rear');
      // The second row's blank columns did not wipe the first row's values.
      expect(saved.brand, 'Acme');
      expect(saved.price, 1250);
    },
  );

  test('accepts tab separated text pasted from a spreadsheet', () {
    final result = parseStockCsv(
      'B-1\tBearing, front\t2\t5D',
      RackLayout.standard,
    );
    expect(result.rows.single.name, 'Bearing, front');
  });

  test('a backup can be imported again', () async {
    await inventory.save(part);
    final backup = toStockCsv(inventory.parts);
    await inventory.deleteAll();
    await inventory.importRows(parseStockCsv(backup, RackLayout.standard).rows);
    expect(inventory.parts.single.totalQty, 5);
  });

  test('starts with racks 1 to 36 and rows A to G', () {
    for (final good in ['1A', '36G', ' 14b ']) {
      expect(inventory.layout.tryParse(good), isNotNull, reason: good);
    }
    for (final bad in ['0A', '37A', '14H', '14', 'A']) {
      expect(inventory.layout.tryParse(bad), isNull, reason: bad);
    }
  });

  test('formats rupees with Indian grouping', () {
    expect(formatRupees(950), '₹950');
    expect(formatRupees(1234567.5), '₹12,34,567.50');
  });

  const shelf = RackCode(2, 'A');

  test('stock in and out changes the shelf and is logged', () async {
    await inventory.save(part);
    final id = inventory.parts.single.id!;
    await inventory.move(id, shelf, 5);
    await inventory.move(id, shelf, -3);
    expect(inventory.parts.single.stock.first.qty, 4);
    final newest = inventory.history(id).take(2).toList();
    expect(newest.map((m) => m.change), [-3, 5]);
    expect(newest.first.reason, MoveReason.stockOut);
  });

  test('cannot take out more than the shelf holds', () async {
    await inventory.save(part);
    final id = inventory.parts.single.id!;
    final logged = inventory.history(id).length;
    await expectLater(
      inventory.move(id, shelf, -3),
      throwsA(isA<NotEnoughStock>()),
    );
    expect(inventory.parts.single.totalQty, 5);
    expect(inventory.history(id), hasLength(logged));
  });

  test('edits and imports are logged, so history adds up', () async {
    await inventory.save(part);
    final id = inventory.parts.single.id!;
    // Move everything to a new shelf, then import a different count for it.
    await inventory.save(
      Part(
        id: id,
        partNo: 'T-1',
        name: 'Test filter',
        stock: const [StockLine(RackCode(3, 'C'), 4)],
      ),
    );
    await inventory.importRows(
      parseStockCsv('T-1,Test filter,9,3C', RackLayout.standard).rows,
    );
    await inventory.importRows(
      parseStockCsv('T-1,Test filter,9,3C', RackLayout.standard).rows,
    );
    final history = inventory.history(id);
    expect(history.every((m) => m.reason == MoveReason.adjust), isTrue);
    expect(history.fold(0, (sum, m) => sum + m.change), 9);
    // Two new shelves, one new, two emptied, one recount.
    expect(history, hasLength(6));

    await inventory.delete(id);
    expect(inventory.history(id), isEmpty);
  });

  test('a version 1 database keeps its stock when upgraded', () async {
    final dir = await Directory.systemTemp.createTemp('rack_finder');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/old.db';
    final old = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE parts (id INTEGER PRIMARY KEY, '
          'part_no TEXT NOT NULL UNIQUE COLLATE NOCASE, name TEXT NOT NULL, '
          "brand TEXT NOT NULL DEFAULT '', models TEXT NOT NULL DEFAULT '', "
          'price REAL)',
        );
        await db.execute(
          'CREATE TABLE stock (part_id INTEGER NOT NULL REFERENCES parts(id) '
          'ON DELETE CASCADE, rack INTEGER NOT NULL, level TEXT NOT NULL, '
          'qty INTEGER NOT NULL CHECK (qty >= 0), '
          'PRIMARY KEY (part_id, rack, level))',
        );
      },
    );
    await old.insert('parts', {'id': 1, 'part_no': 'OLD-1', 'name': 'Kept'});
    await old.insert('stock', {
      'part_id': 1,
      'rack': 2,
      'level': 'A',
      'qty': 6,
    });
    await old.close();

    final upgraded = await Inventory.open(path: path, seed: false);
    addTearDown(upgraded.close);
    expect(upgraded.parts.single.totalQty, 6);
    await upgraded.move(1, shelf, -1);
    expect(upgraded.parts.single.totalQty, 5);
    expect(upgraded.history(1).single.change, -1);
  });

  test('a backup file restores stock and history', () async {
    await inventory.save(part);
    await inventory.move(inventory.parts.single.id!, shelf, -1);
    final text = encodeBackup(inventory.backup());
    final before = inventory.history(inventory.parts.single.id!);

    await inventory.deleteAll();
    await inventory.save(const Part(partNo: 'OTHER', name: 'Replaced'));
    await inventory.restore(decodeBackup(text));

    final restored = inventory.parts.single;
    expect(restored.partNo, 'T-1');
    expect(restored.totalQty, 4);
    final history = inventory.history(restored.id!);
    expect(history.map((m) => m.change), before.map((m) => m.change));
    expect(history.map((m) => m.at), before.map((m) => m.at));
  });

  test('a bad backup file changes nothing', () async {
    await inventory.save(part);
    for (final text in ['', 'part_no,name', '{}', '{"app":"rack_finder"}']) {
      expect(() => decodeBackup(text), throwsA(isA<BadBackup>()), reason: text);
    }
    // Reads fine, but the same part number twice cannot be stored.
    await expectLater(
      inventory.restore(const Backup([part, part], {})),
      throwsA(isA<BadBackup>()),
    );
    expect(inventory.parts.single.totalQty, 5);
  });
}
