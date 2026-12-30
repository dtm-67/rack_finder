import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'backup.dart';
import 'csv.dart';
import 'models.dart';
import 'sample_data.dart';

class DuplicatePartNumber implements Exception {}

class NotEnoughStock implements Exception {
  NotEnoughStock(this.available);

  final int available;
}

/// The new layout would leave out places that still have parts listed.
class LayoutInUse implements Exception {
  LayoutInUse(this.places);

  /// In rack order, without repeats.
  final List<RackCode> places;
}

/// The stock database. Keeps an in-memory copy of all parts for the screens.
class Inventory extends ChangeNotifier {
  Inventory._(this._db);

  final Database _db;
  List<Part> _parts = [];
  Map<int, List<Movement>> _history = {};
  RackLayout _layout = RackLayout.standard;

  /// The shop's racks and rows.
  RackLayout get layout => _layout;

  /// All parts, sorted by name.
  List<Part> get parts => _parts;

  /// Changes to a part's stock, newest first.
  List<Movement> history(int partId) => _history[partId] ?? const [];

  static Future<Inventory> open({String? path, bool seed = true}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'rack_finder.db'),
      version: 3,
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
        await _createMovements(db);
        await _createLayout(db);
        if (seed) await _seed(db);
      },
      // Version 1 had no history and version 2 no layout. Parts and stock are
      // left as they are.
      onUpgrade: (db, from, _) async {
        if (from < 2) await _createMovements(db);
        if (from < 3) await _createLayout(db);
      },
    );
    final inventory = Inventory._(db);
    await inventory._reload();
    return inventory;
  }

  Future<void> close() => _db.close();

  static Future<void> _createMovements(DatabaseExecutor db) => db.execute('''
    CREATE TABLE movements (
      id INTEGER PRIMARY KEY,
      part_id INTEGER NOT NULL REFERENCES parts(id) ON DELETE CASCADE,
      rack INTEGER NOT NULL,
      level TEXT NOT NULL,
      change INTEGER NOT NULL,
      reason TEXT NOT NULL,
      at INTEGER NOT NULL
    )''');

  /// Starts with the standard layout, or a larger one if there is already stock
  /// outside it.
  static Future<void> _createLayout(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE layout (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        rack_count INTEGER NOT NULL,
        row_count INTEGER NOT NULL
      )''');
    await _storeLayout(
      db,
      RackLayout.standard.widenedFor(await _stockedPlaces(db)),
    );
  }

  static Future<void> _storeLayout(DatabaseExecutor db, RackLayout layout) =>
      db.insert('layout', {
        'id': 1,
        'rack_count': layout.racks,
        'row_count': layout.rows,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Every place with a part listed, even if its quantity is 0.
  static Future<List<RackCode>> _stockedPlaces(DatabaseExecutor db) async => [
    for (final r in await db.query(
      'stock',
      distinct: true,
      columns: ['rack', 'level'],
      orderBy: 'rack, level',
    ))
      RackCode(r['rack'] as int, r['level'] as String),
  ];

  /// Changes the racks and rows. Throws [LayoutInUse], changing nothing, if
  /// that would remove a place where a part is listed.
  Future<void> setLayout(RackLayout layout) async {
    await _db.transaction((txn) async {
      final removed = [
        for (final code in await _stockedPlaces(txn))
          if (_layout.contains(code) && !layout.contains(code)) code,
      ];
      if (removed.isNotEmpty) throw LayoutInUse(removed);
      await _storeLayout(txn, layout);
    });
    await _reload();
  }

  static Future<void> _log(
    DatabaseExecutor db,
    int partId,
    RackCode code,
    int change,
    MoveReason reason, [
    DateTime? at,
  ]) async {
    if (change == 0) return;
    await db.insert('movements', {
      'part_id': partId,
      'rack': code.rack,
      'level': code.level,
      'change': change,
      'reason': reason.name,
      'at': (at ?? DateTime.now()).millisecondsSinceEpoch,
    });
  }

  /// The made-up demo stock, with a little made-up history.
  static Future<void> _seed(DatabaseExecutor db) async {
    await _write(
      db,
      parseStockCsv(sampleCsv, RackLayout.standard).rows,
      log: false,
    );
    Future<void> demo(
      String partNo,
      RackCode code,
      int change,
      int daysAgo,
    ) async {
      final part = await db.query(
        'parts',
        columns: ['id'],
        where: 'part_no = ?',
        whereArgs: [partNo],
      );
      await _log(
        db,
        part.single['id'] as int,
        code,
        change,
        change > 0 ? MoveReason.stockIn : MoveReason.stockOut,
        DateTime.now().subtract(Duration(days: daysAgo)),
      );
    }

    await demo('DEMO-1002', const RackCode(1, 'B'), 10, 6);
    await demo('DEMO-1002', const RackCode(1, 'B'), -2, 1);
    await demo('DEMO-2001', const RackCode(4, 'A'), -1, 2);
  }

  Future<void> _reload() async {
    final saved = (await _db.query('layout')).single;
    _layout = RackLayout(saved['rack_count'] as int, saved['row_count'] as int);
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
    final history = <int, List<Movement>>{};
    for (final r in await _db.query('movements', orderBy: 'at DESC, id DESC')) {
      (history[r['part_id'] as int] ??= []).add(
        Movement(
          RackCode(r['rack'] as int, r['level'] as String),
          r['change'] as int,
          MoveReason.values.byName(r['reason'] as String),
          DateTime.fromMillisecondsSinceEpoch(r['at'] as int),
        ),
      );
    }
    _history = history;
    notifyListeners();
  }

  Backup backup() => Backup(_parts, {
    for (final p in _parts) p.partNo: history(p.id!),
  }, layout: _layout);

  /// Replaces everything with the backup. A file without a layout keeps this
  /// phone's, made larger if the stock needs it. If any of it cannot be stored,
  /// nothing changes and [BadBackup] is thrown.
  Future<void> restore(Backup backup) async {
    try {
      await _db.transaction((txn) async {
        await txn.delete('parts');
        for (final part in backup.parts) {
          final id = await txn.insert('parts', {
            'part_no': part.partNo,
            'name': part.name,
            'brand': part.brand,
            'models': part.models,
            'price': part.price,
          });
          for (final s in part.stock) {
            await txn.insert('stock', {
              'part_id': id,
              'rack': s.code.rack,
              'level': s.code.level,
              'qty': s.qty,
            });
          }
          // Oldest first, so equal times keep their order.
          final history = backup.history[part.partNo] ?? const [];
          for (final m in history.reversed) {
            await _log(txn, id, m.code, m.change, m.reason, m.at);
          }
        }
        await _storeLayout(
          txn,
          (backup.layout ?? _layout).widenedFor(await _stockedPlaces(txn)),
        );
      });
    } on DatabaseException {
      throw BadBackup();
    }
    await _reload();
  }

  /// Takes stock in (positive [change]) or out (negative) at one location.
  Future<void> move(int partId, RackCode code, int change) async {
    const at = 'part_id = ? AND rack = ? AND level = ?';
    final args = [partId, code.rack, code.level];
    await _db.transaction((txn) async {
      final line = await txn.query('stock', where: at, whereArgs: args);
      final qty = line.single['qty'] as int;
      if (qty + change < 0) throw NotEnoughStock(qty);
      await txn.update(
        'stock',
        {'qty': qty + change},
        where: at,
        whereArgs: args,
      );
      await _log(
        txn,
        partId,
        code,
        change,
        change > 0 ? MoveReason.stockIn : MoveReason.stockOut,
      );
    });
    await _reload();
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
        // What each location held before, so the history adds up.
        final before = <RackCode, int>{};
        if (id != null) {
          for (final r in await txn.query(
            'stock',
            where: 'part_id = ?',
            whereArgs: [id],
          )) {
            final code = RackCode(r['rack'] as int, r['level'] as String);
            before[code] = r['qty'] as int;
          }
        }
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
          final was = before.remove(s.code) ?? 0;
          await _log(txn, id, s.code, s.qty - was, MoveReason.adjust);
        }
        // Locations that were removed.
        for (final MapEntry(:key, :value) in before.entries) {
          await _log(txn, id, key, -value, MoveReason.adjust);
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
  /// so importing the same file twice does not double the stock. The layout
  /// grows if a row is outside it, which only the sample data can be.
  Future<void> importRows(List<CsvRow> rows) async {
    await _db.transaction((txn) async {
      await _write(txn, rows);
      await _storeLayout(txn, _layout.widenedFor(rows.map((r) => r.code)));
    });
    await _reload();
  }

  static Future<void> _write(
    DatabaseExecutor db,
    List<CsvRow> rows, {
    bool log = true,
  }) async {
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
      final line = await db.query(
        'stock',
        columns: ['qty'],
        where: 'part_id = ? AND rack = ? AND level = ?',
        whereArgs: [id, row.code.rack, row.code.level],
      );
      final was = line.isEmpty ? 0 : line.single['qty'] as int;
      if (log) await _log(db, id, row.code, row.qty - was, MoveReason.adjust);
      await db.insert('stock', {
        'part_id': id,
        'rack': row.code.rack,
        'level': row.code.level,
        'qty': row.qty,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
