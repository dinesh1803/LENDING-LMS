import 'due_date.dart';
import 'money.dart';

enum InterestMethod {
  /// Cycle interest = principal at cycle start x rate. Repayments made during
  /// the cycle only affect the next cycle.
  fullCycle,

  /// Interest follows the principal outstanding on each day. A repayment
  /// changes the balance from its effective date. The daily rate is the
  /// monthly rate divided by the length (days) of the due-date-to-due-date
  /// cycle, so an unchanged balance always gives exactly the monthly interest.
  dailyProRata,
}

/// A rate in force from [effectiveFrom] (inclusive).
class RateTerm {
  RateTerm(DateTime effectiveFrom, this.rateBp)
    : effectiveFrom = dateOnly(effectiveFrom);
  final DateTime effectiveFrom;
  final RateBp rateBp;
}

/// A change in principal effective on [date] (inclusive, i.e. the new balance
/// applies to the whole of that day). Repayments are negative deltas.
class PrincipalChange {
  PrincipalChange(DateTime date, this.deltaPaise) : date = dateOnly(date);
  final DateTime date;
  final Paise deltaPaise;
}

/// One due-date-to-due-date interest cycle.
class Cycle {
  const Cycle({
    required this.nominalStart,
    required this.accrueFrom,
    required this.end,
  });

  /// Previous due date; used for the cycle length (day-count denominator).
  final DateTime nominalStart;

  /// First day interest accrues (later than [nominalStart] only for the first
  /// cycle after disbursement / migration).
  final DateTime accrueFrom;

  /// The due date on which this cycle's interest falls due (exclusive end).
  final DateTime end;

  int get lengthDays => daysBetween(nominalStart, end);

  @override
  String toString() => 'Cycle($accrueFrom..$end)';
}

Paise principalOn(
  Paise opening,
  Iterable<PrincipalChange> changes,
  DateTime date,
) {
  final d = dateOnly(date);
  var p = opening;
  for (final c in changes) {
    if (!c.date.isAfter(d)) p += c.deltaPaise;
  }
  return p < 0 ? 0 : p;
}

RateBp rateOn(List<RateTerm> terms, DateTime date) {
  if (terms.isEmpty) throw StateError('Loan has no interest terms');
  final d = dateOnly(date);
  RateTerm? best;
  for (final t in terms) {
    if (!t.effectiveFrom.isAfter(d) &&
        (best == null || t.effectiveFrom.isAfter(best.effectiveFrom))) {
      best = t;
    }
  }
  // Before the earliest term: use the earliest.
  best ??= terms.reduce(
    (a, b) => a.effectiveFrom.isBefore(b.effectiveFrom) ? a : b,
  );
  return best.rateBp;
}

/// Interest for one [cycle] in paise (rounded half-up once, at the end).
///
/// [openingPrincipal] is the principal before any of [changes] are applied.
/// Calculation never includes pending/unpaid interest, so nothing compounds.
Paise cycleInterest({
  required InterestMethod method,
  required Cycle cycle,
  required Paise openingPrincipal,
  required List<PrincipalChange> changes,
  required List<RateTerm> rates,
}) {
  switch (method) {
    case InterestMethod.fullCycle:
      final p = principalOn(openingPrincipal, changes, cycle.accrueFrom);
      final r = rateOn(rates, cycle.accrueFrom);
      return divRoundHalfUp(p * r, 10000);
    case InterestMethod.dailyProRata:
      final boundaries = <DateTime>{cycle.accrueFrom, cycle.end};
      for (final c in changes) {
        if (c.date.isAfter(cycle.accrueFrom) && c.date.isBefore(cycle.end)) {
          boundaries.add(c.date);
        }
      }
      for (final t in rates) {
        if (t.effectiveFrom.isAfter(cycle.accrueFrom) &&
            t.effectiveFrom.isBefore(cycle.end)) {
          boundaries.add(t.effectiveFrom);
        }
      }
      final sorted = boundaries.toList()..sort();
      var numerator = 0; // sum(principal * rateBp * days)
      for (var i = 0; i < sorted.length - 1; i++) {
        final a = sorted[i];
        final days = daysBetween(a, sorted[i + 1]);
        numerator +=
            principalOn(openingPrincipal, changes, a) * rateOn(rates, a) * days;
      }
      return divRoundHalfUp(numerator, 10000 * cycle.lengthDays);
  }
}

/// Cycles that have fallen due (end <= [asOf]) after [accruedThrough].
///
/// [accruedThrough] is the date up to which interest is already accounted for
/// (disbursement date, migration "start" date, or last cycle end). Cycles whose
/// `end` is in [alreadyPostedEnds] are skipped, which is what prevents posting
/// interest twice for the same loan and period.
List<Cycle> dueCycles({
  required int dueDay,
  required DateTime accruedThrough,
  required DateTime asOf,
  Set<DateTime> alreadyPostedEnds = const {},
}) {
  final out = <Cycle>[];
  var start = dateOnly(accruedThrough);
  final limit = dateOnly(asOf);
  var end = nextDueAfter(start, dueDay);
  while (!end.isAfter(limit)) {
    if (!alreadyPostedEnds.contains(end)) {
      out.add(
        Cycle(
          nominalStart: previousDue(end, dueDay),
          accrueFrom: start,
          end: end,
        ),
      );
    }
    start = end;
    end = nextDueAfter(start, dueDay);
  }
  return out;
}
