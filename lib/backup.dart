import 'dart:convert';

import 'models.dart';

/// The file is not a Rack Finder backup, or it is damaged.
class BadBackup implements Exception {}

/// Everything in the app: each part with its stock and history.
class Backup {
  const Backup(this.parts, this.history);

  final List<Part> parts;

  /// Keyed by part number.
  final Map<String, List<Movement>> history;
}

String encodeBackup(Backup backup) =>
    const JsonEncoder.withIndent(' ').convert({
      'app': 'rack_finder',
      'format': 1,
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
    if (json['app'] != 'rack_finder' || json['format'] != 1) throw BadBackup();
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
    return Backup(parts, history);
  } catch (_) {
    throw BadBackup();
  }
}
