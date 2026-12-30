import 'models.dart';

const csvHeader = 'part_no,name,qty,rack,brand,models,price';

class CsvRow {
  const CsvRow({
    required this.partNo,
    required this.name,
    required this.qty,
    required this.code,
    required this.brand,
    required this.models,
    required this.price,
  });

  final String partNo, name, brand, models;
  final int qty;
  final RackCode code;
  final double? price;
}

class CsvResult {
  const CsvResult(this.rows, this.errors);

  final List<CsvRow> rows;
  final List<CsvError> errors;
}

enum CsvProblem { names, qty, rack, price }

/// A row that was skipped. The screen words it in the chosen language.
class CsvError {
  const CsvError(this.line, this.problem, [this.value = '']);

  final int line;
  final CsvProblem problem;

  /// The text that could not be read.
  final String value;
}

/// Splits CSV (or tab separated text pasted from a spreadsheet) into records,
/// honouring quoted fields.
List<List<String>> splitCsv(String text) {
  final delimiter = text.split('\n').first.contains('\t') ? '\t' : ',';
  final records = <List<String>>[];
  var record = <String>[];
  final field = StringBuffer();
  var quoted = false;

  void endField() {
    record.add(field.toString().trim());
    field.clear();
  }

  void endRecord() {
    endField();
    if (record.any((f) => f.isNotEmpty)) records.add(record);
    record = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c != '"') {
        field.write(c);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"' && field.toString().trim().isEmpty) {
      field.clear();
      quoted = true;
    } else if (c == delimiter) {
      endField();
    } else if (c == '\n') {
      endRecord();
    } else if (c != '\r') {
      field.write(c);
    }
  }
  endRecord();
  return records;
}

/// Rows whose rack is outside [layout] are reported, not added.
CsvResult parseStockCsv(String text, RackLayout layout) {
  final records = splitCsv(text.replaceFirst('﻿', ''));
  final rows = <CsvRow>[];
  final errors = <CsvError>[];

  for (var i = 0; i < records.length; i++) {
    final r = records[i];
    if (i == 0 && r.first.toLowerCase() == 'part_no') continue;
    String at(int n) => n < r.length ? r[n] : '';
    void fail(CsvProblem why, [String value = '']) =>
        errors.add(CsvError(i + 1, why, value));

    final qty = int.tryParse(at(2));
    final code = layout.tryParse(at(3));
    final priceText = at(6).replaceAll(RegExp('[₹,]'), '');
    final price = double.tryParse(priceText);

    if (at(0).isEmpty || at(1).isEmpty) {
      fail(CsvProblem.names);
    } else if (qty == null || qty < 0) {
      fail(CsvProblem.qty, at(2));
    } else if (code == null) {
      fail(CsvProblem.rack, at(3));
    } else if (priceText.isNotEmpty && (price == null || price < 0)) {
      fail(CsvProblem.price, at(6));
    } else {
      rows.add(
        CsvRow(
          partNo: at(0),
          name: at(1),
          qty: qty,
          code: code,
          brand: at(4),
          models: at(5),
          price: price,
        ),
      );
    }
  }
  return CsvResult(rows, errors);
}

String _escape(String s) =>
    s.contains(RegExp('[",\n\t]')) ? '"${s.replaceAll('"', '""')}"' : s;

String toStockCsv(List<Part> parts) {
  final out = StringBuffer('$csvHeader\n');
  for (final p in parts) {
    for (final s in p.stock) {
      out.writeln(
        [
          p.partNo,
          p.name,
          '${s.qty}',
          '${s.code}',
          p.brand,
          p.models,
          p.price?.toString() ?? '',
        ].map(_escape).join(','),
      );
    }
  }
  return out.toString();
}
