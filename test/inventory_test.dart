import 'package:flutter_test/flutter_test.dart';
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
      final result = parseStockCsv(text);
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
    final result = parseStockCsv('B-1\tBearing, front\t2\t5D');
    expect(result.rows.single.name, 'Bearing, front');
  });

  test('a backup can be imported again', () async {
    await inventory.save(part);
    final backup = toStockCsv(inventory.parts);
    await inventory.deleteAll();
    await inventory.importRows(parseStockCsv(backup).rows);
    expect(inventory.parts.single.totalQty, 5);
  });

  test('accepts only racks 1 to 36 and rows A to G', () {
    for (final good in ['1A', '36G', ' 14b ']) {
      expect(RackCode.tryParse(good), isNotNull, reason: good);
    }
    for (final bad in ['0A', '37A', '14H', '14', 'A']) {
      expect(RackCode.tryParse(bad), isNull, reason: bad);
    }
  });

  test('formats rupees with Indian grouping', () {
    expect(formatRupees(950), '₹950');
    expect(formatRupees(1234567.5), '₹12,34,567.50');
  });
}
