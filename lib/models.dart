/// A position such as 14B: rack number 14, row B.
class RackCode implements Comparable<RackCode> {
  const RackCode(this.rack, this.level);

  final int rack;
  final String level;

  static final _pattern = RegExp(r'^(\d{1,4})\s*([A-Z])$');

  /// Returns null if [text] is not written like "14B". The place may be outside
  /// the shop's layout: use [RackLayout.tryParse] for what a person types in.
  static RackCode? tryParse(String text) {
    final m = _pattern.firstMatch(text.trim().toUpperCase());
    if (m == null) return null;
    final rack = int.parse(m[1]!);
    return rack == 0 ? null : RackCode(rack, m[2]!);
  }

  @override
  String toString() => '$rack$level';

  @override
  int compareTo(RackCode other) =>
      rack != other.rack ? rack - other.rack : level.compareTo(other.level);

  @override
  bool operator ==(Object other) =>
      other is RackCode && other.rack == rack && other.level == level;

  @override
  int get hashCode => Object.hash(rack, level);
}

/// How many racks the shop has, and how many rows are on each of them.
class RackLayout {
  const RackLayout(this.racks, this.rows)
    : assert(racks >= 1 && racks <= maxRacks),
      assert(rows >= 1 && rows <= maxRows);

  static const maxRacks = 99;
  static const maxRows = 12;

  /// What the app starts with: racks 1 to 36, rows A to G.
  static const standard = RackLayout(36, 7);

  /// Returns null if the numbers are missing or out of range.
  static RackLayout? tryCreate(int? racks, int? rows) =>
      racks == null ||
          racks < 1 ||
          racks > maxRacks ||
          rows == null ||
          rows < 1 ||
          rows > maxRows
      ? null
      : RackLayout(racks, rows);

  static String _letter(int row) => String.fromCharCode(64 + row);
  static int _number(String level) => level.codeUnitAt(0) - 64;

  /// Racks are numbered 1 to this.
  final int racks;

  /// Rows on every rack.
  final int rows;

  /// The rows on every rack, top to bottom.
  List<String> get levels => [for (var r = 1; r <= rows; r++) _letter(r)];

  String get lastLevel => _letter(rows);

  /// A code that fits this layout, to show how one is written.
  RackCode get example =>
      RackCode(racks < 14 ? racks : 14, rows < 2 ? 'A' : 'B');

  bool contains(RackCode code) =>
      code.rack >= 1 && code.rack <= racks && _number(code.level) <= rows;

  /// Returns null if [text] is not a code like "14B" within this layout.
  RackCode? tryParse(String text) {
    final code = RackCode.tryParse(text);
    return code != null && contains(code) ? code : null;
  }

  /// This layout, made larger where needed to hold [codes].
  RackLayout widenedFor(Iterable<RackCode> codes) {
    var racks = this.racks, rows = this.rows;
    for (final code in codes) {
      final level = _number(code.level);
      if (code.rack > racks) racks = code.rack;
      if (level > rows) rows = level;
    }
    return RackLayout(
      racks > maxRacks ? maxRacks : racks,
      rows > maxRows ? maxRows : rows,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RackLayout && other.racks == racks && other.rows == rows;

  @override
  int get hashCode => Object.hash(racks, rows);
}

class StockLine {
  const StockLine(this.code, this.qty);

  final RackCode code;
  final int qty;
}

/// Why a quantity changed: stock taken in or out on the part screen, or a
/// correction made by editing the part or importing a spreadsheet.
enum MoveReason { stockIn, stockOut, adjust }

class Movement {
  const Movement(this.code, this.change, this.reason, this.at);

  final RackCode code;

  /// Positive when stock arrived, negative when it left.
  final int change;
  final MoveReason reason;
  final DateTime at;
}

class Part {
  const Part({
    this.id,
    required this.partNo,
    required this.name,
    this.brand = '',
    this.models = '',
    this.price,
    this.stock = const [],
  });

  final int? id;
  final String partNo;
  final String name;
  final String brand;

  /// Compatible truck models, comma separated.
  final String models;
  final double? price;
  final List<StockLine> stock;

  int get totalQty => stock.fold(0, (sum, s) => sum + s.qty);

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (stock.any((s) => s.code.toString().toLowerCase() == q)) return true;
    return [
      partNo,
      name,
      brand,
      models,
    ].any((f) => f.toLowerCase().contains(q));
  }
}

/// Formats rupees with Indian digit grouping, e.g. ₹12,34,567.50.
String formatRupees(double value) {
  final fixed = value.toStringAsFixed(2);
  final dot = fixed.indexOf('.');
  var whole = fixed.substring(0, dot);
  final paise = fixed.substring(dot);
  if (whole.length > 3) {
    var head = whole.substring(0, whole.length - 3);
    final groups = <String>[whole.substring(whole.length - 3)];
    while (head.length > 2) {
      groups.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    groups.insert(0, head);
    whole = groups.join(',');
  }
  return '₹$whole${paise == '.00' ? '' : paise}';
}

/// For example 12 Dec 2026, 6:05 pm.
String formatWhen(DateTime t, {bool hindi = false}) {
  const english = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const devanagari = [
    'जन', 'फ़र', 'मार्च', 'अप्रैल', 'मई', 'जून', //
    'जुलाई', 'अग', 'सित', 'अक्तू', 'नव', 'दिस',
  ];
  final months = hindi ? devanagari : english;
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final half = t.hour < 12 ? 'am' : 'pm';
  return '${t.day} ${months[t.month - 1]} ${t.year}, $hour:$minute $half';
}
