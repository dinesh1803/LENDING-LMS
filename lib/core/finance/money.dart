/// Money is always an integer number of paise (1 INR = 100 paise).
/// Never use double for financial values.
typedef Paise = int;

/// Rate is stored in basis points of a percent: 2% == 200, 2.5% == 250.
typedef RateBp = int;

/// Divides [numerator] by [denominator] rounding half-up (ties away from
/// zero for positives). Both must be non-negative / positive respectively.
int divRoundHalfUp(int numerator, int denominator) {
  if (denominator <= 0) {
    throw ArgumentError.value(denominator, 'denominator', 'must be > 0');
  }
  if (numerator < 0) {
    throw ArgumentError.value(numerator, 'numerator', 'must be >= 0');
  }
  return (2 * numerator + denominator) ~/ (2 * denominator);
}

/// Parses a decimal percent string such as "2", "2.5", "2.75" to basis points.
RateBp percentToBp(String percent) {
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(percent.trim());
  if (m == null) {
    throw FormatException('Invalid percent (max 2 decimals)', percent);
  }
  final whole = int.parse(m.group(1)!);
  if (m.group(1)!.length > 3) {
    throw FormatException('Percent is too large', percent);
  }
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(frac);
}

/// Parses a rupee string such as "1,00,000.50" to paise.
Paise rupeesToPaise(String rupees) {
  final cleaned = rupees.replaceAll(RegExp(r'[,\s₹]'), '');
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
  if (m == null) {
    throw FormatException('Invalid rupee amount', rupees);
  }
  // 11 rupee digits (< Rs 10,000 crore): keeps paise sums far below 2^63.
  if (m.group(1)!.length > 11) {
    throw FormatException('Amount is too large', rupees);
  }
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return int.parse(m.group(1)!) * 100 + int.parse(frac);
}

/// Formats paise using Indian digit grouping, e.g. 10000000 -> "₹1,00,000.00".
String formatInr(Paise paise, {bool showPaise = true}) {
  final negative = paise < 0;
  final abs = paise.abs();
  final rupees = (abs ~/ 100).toString();
  final fraction = (abs % 100).toString().padLeft(2, '0');
  String grouped;
  if (rupees.length <= 3) {
    grouped = rupees;
  } else {
    final head = rupees.substring(0, rupees.length - 3);
    final tail = rupees.substring(rupees.length - 3);
    final parts = <String>[];
    var i = head.length;
    while (i > 0) {
      final start = i - 2 < 0 ? 0 : i - 2;
      parts.insert(0, head.substring(start, i));
      i = start;
    }
    grouped = '${parts.join(',')},$tail';
  }
  return '${negative ? '-' : ''}₹$grouped${showPaise ? '.$fraction' : ''}';
}
