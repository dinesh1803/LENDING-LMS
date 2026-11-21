import 'package:intl/intl.dart';

import '../core/finance/money.dart';

final _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);
final _inr0 = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String inr(Paise p, {bool compact = false}) =>
    (compact && p % 100 == 0 ? _inr0 : _inr).format(p / 100);

String fmtDay(int day) => DateFormat('dd MMM yyyy')
    .format(DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true));

String fmtDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
