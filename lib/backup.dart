import 'dart:convert';

import 'models.dart';

/// The file is not a Rack Finder backup, or it is damaged.
class BadBackup implements Exception {}

/// Everything in the app: the rack layout, and each part with its stock and
/// history.
class Backup {
  const Backup(this.parts, this.history, {this.layout});

  final List<Part> parts;

  /// Keyed by part number.
  final Map<String, List<Movement>> history;

  /// Null in files from before version 1.4.0, which did not store it.
  final RackLayout? layout;
}

String encodeBackup(Backup backup) =>
    const JsonEncoder.withIndent(' ').convert({
      'app': 'rack_finder',
      'format': 2,
      if (backup.layout case final layout?)
        'layout': {'racks': layout.racks, 'rows': layout.rows},
      'parts': [
        for (final p in backup.parts)
          {
            'partNo': p.partNo,
            'name': p.name,
            'brand': p.brand,
            'models': p.models,
            'price': p.price,
            'stock': [
              for (final s in p.stock) {'code': '${s.code}', 'qty': s.qty},
            ],
            'history': [
              for (final m in backup.history[p.partNo] ?? const <Movement>[])
                {
                  'code': '${m.code}',
                  'change': m.change,
                  'reason': m.reason.name,
                  'at': m.at.millisecondsSinceEpoch,
                },
            ],
          },
      ],
    });

/// Reads the whole file before anything is changed. Throws [BadBackup].
Backup decodeBackup(String text) {
  try {
    final json = jsonDecode(text) as Map<String, dynamic>;
    final format = json['format'];
    if (json['app'] != 'rack_finder' || (format != 1 && format != 2)) {
      throw BadBackup();
    }
    RackLayout? layout;
    if (json['layout'] case final Map<String, dynamic> saved) {
      layout = RackLayout.tryCreate(
        saved['racks'] as int?,
        saved['rows'] as int?,
      );
      if (layout == null) throw BadBackup();
    }
    final parts = <Part>[];
    final history = <String, List<Movement>>{};
    for (final p in json['parts'] as List) {
      final partNo = p['partNo'] as String;
      parts.add(
        Part(
          partNo: partNo,
          name: p['name'] as String,
          brand: p['brand'] as String,
          models: p['models'] as String,
          price: (p['price'] as num?)?.toDouble(),
          stock: [
            for (final s in p['stock'] as List)
              StockLine(
                RackCode.tryParse(s['code'] as String)!,
                s['qty'] as int,
              ),
          ],
        ),
      );
      history[partNo] = [
        for (final m in p['history'] as List)
          Movement(
            RackCode.tryParse(m['code'] as String)!,
            m['change'] as int,
            MoveReason.values.byName(m['reason'] as String),
            DateTime.fromMillisecondsSinceEpoch(m['at'] as int),
          ),
      ];
    }
    return Backup(parts, history, layout: layout);
  } catch (_) {
    throw BadBackup();
  }
}
