/// Calendar helpers. All dates are date-only UTC values.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;

int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

void _checkDueDay(int dueDay) {
  if (dueDay < 1 || dueDay > 31) {
    throw RangeError.range(dueDay, 1, 31, 'dueDay');
  }
}

/// Due date in the given month. If the month is shorter than [dueDay], the
/// last calendar day of the month is used (31 -> 28/29/30).
DateTime dueDateFor(int year, int month, int dueDay) {
  _checkDueDay(dueDay);
  final dim = daysInMonth(year, month);
  return DateTime.utc(year, month, dueDay > dim ? dim : dueDay);
}

/// First due date strictly after [date].
DateTime nextDueAfter(DateTime date, int dueDay) {
  final d = dateOnly(date);
  var candidate = dueDateFor(d.year, d.month, dueDay);
  if (!candidate.isAfter(d)) {
    candidate = dueDateFor(d.year, d.month + 1, dueDay);
  }
  return candidate;
}

/// The due date immediately before [due] (a due date of this schedule).
DateTime previousDue(DateTime due, int dueDay) =>
    dueDateFor(due.year, due.month - 1, dueDay);
