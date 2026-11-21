/// Day numbers: whole days since 1970-01-01 (UTC). Storing dates this way
/// avoids any time-zone shifting.
int dayNum(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

DateTime dayToDate(int n) =>
    DateTime.fromMillisecondsSinceEpoch(n * 86400000, isUtc: true);

int todayNum() => dayNum(DateTime.now());
