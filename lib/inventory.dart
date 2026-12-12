import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'csv.dart';
import 'models.dart';
import 'sample_data.dart';

class DuplicatePartNumber implements Exception {}

/// The stock database. Keeps an in-memory copy of all parts for the screens.
class Inventory extends ChangeNotifier {
  Inventory._(this._db);

  final Database _db;
  List<Part> _parts = [];

  /// All parts, sorted by name.
  List<Part> get parts => _parts;

  static Future<Inventory> open({String? path, bool seed = true}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'rack_finder.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE parts (
            id INTEGER PRIMARY KEY,
            part_no TEXT NOT NULL UNIQUE COLLATE NOCASE,
            name TEXT NOT NULL,
            brand TEXT NOT NULL DEFAULT '',
            models TEXT NOT NULL DEFAULT '',
            price REAL
          )''');
        await db.execute('''
          CREATE TABLE stock (
            part_id INTEGER NOT NULL REFERENCES parts(id) ON DELETE CASCADE,
            rack INTEGER NOT NULL,
            level TEXT NOT NULL,
            qty INTEGER NOT NULL CHECK (qty >= 0),
            PRIMARY KEY (part_id, rack, level)
          )''');
        if (seed) await _write(db, parseStockCsv(sampleCsv).rows);
      },
    );
    final inventory = Inventory._(db);
    await inventory._reload();
    return inventory;
  }

  Future<void> close() => _db.close();

  Future<void> _reload() async {
    final stock = <int, List<StockLine>>{};
    for (final r in await _db.query('stock', orderBy: 'rack, level')) {
      (stock[r['part_id'] as int] ??= []).add(
        StockLine(
          RackCode(r['rack'] as int, r['level'] as String),
          r['qty'] as int,
        ),
      );
    }
    _parts = [
      for (final r in await _db.query('parts', orderBy: 'name COLLATE NOCASE'))
        Part(
          id: r['id'] as int,
          partNo: r['part_no'] as String,
          name: r['name'] as String,
          brand: r['brand'] as String,
          models: r['models'] as String,
          price: (r['price'] as num?)?.toDouble(),
          stock: stock[r['id']] ?? const [],
        ),
    ];
    notifyListeners();
  }

  /// Adds the part, or updates it if it has an id. Replaces its locations.
  Future<void> save(Part part) async {
    final values = {
      'part_no': part.partNo.trim(),
      'name': part.name.trim(),
      'brand': part.brand.trim(),
      'models': part.models.trim(),
      'price': part.price,
    };
    try {
      await _db.transaction((txn) async {
        var id = part.id;
        if (id == null) {
          id = await txn.insert('parts', values);
        } else {
          await txn.update('parts', values, where: 'id = ?', whereArgs: [id]);
          await txn.delete('stock', where: 'part_id = ?', whereArgs: [id]);
        }
        for (final s in part.stock) {
          await txn.insert('stock', {
            'part_id': id,
            'rack': s.code.rack,
            'level': s.code.level,
            'qty': s.qty,
          });
        }
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError('parts.part_no')) {
        throw DuplicatePartNumber();
      }
      rethrow;
    }
    await _reload();
  }

  Future<void> delete(int id) async {
    await _db.delete('parts', where: 'id = ?', whereArgs: [id]);
    await _reload();
  }

  Future<void> deleteAll() async {
    await _db.delete('parts');
    await _reload();
  }

  /// Imports rows from a spreadsheet. A row sets the quantity at its location,
  /// so importing the same file twice does not double the stock.
  Future<void> importRows(List<CsvRow> rows) async {
    await _db.transaction((txn) => _write(txn, rows));
    await _reload();
  }

  static Future<void> _write(DatabaseExecutor db, List<CsvRow> rows) async {
    for (final row in rows) {
      final found = await db.query(
        'parts',
        columns: ['id'],
        where: 'part_no = ?',
        whereArgs: [row.partNo],
      );
      // Blank optional columns leave the existing values alone.
      final values = {
        'name': row.name,
        if (row.brand.isNotEmpty) 'brand': row.brand,
        if (row.models.isNotEmpty) 'models': row.models,
        if (row.price != null) 'price': row.price,
      };
      final int id;
      if (found.isEmpty) {
        id = await db.insert('parts', {'part_no': row.partNo, ...values});
      } else {
        id = found.first['id'] as int;
        await db.update('parts', values, where: 'id = ?', whereArgs: [id]);
      }
      await db.insert('stock', {
        'part_id': id,
        'rack': row.code.rack,
        'level': row.code.level,
        'qty': row.qty,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
