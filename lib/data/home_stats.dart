import 'package:drift/drift.dart';

import '../core/finance/day.dart';
import 'app_database.dart';
import 'lending.dart';
import 'tables.dart';

/// Numbers for the home dashboard. All money in paise.
///
/// Definitions:
/// * "Received" figures come from non-reversed [Collections] rows, bucketed by
///   the collection day.
/// * interestDueThisMonth = interest accruals (ledger type 2) with effective
///   day in the month, ignoring reversed ones.
/// * disbursedThisMonth = non-reversed openingPrincipal rows (type 0) in the
///   month, EXCLUDING loans flagged isOpeningBalance (migrated balances are
///   not new lending). totalDisbursed includes every openingPrincipal row.
/// * Active loan = status active with outstanding total > 0.
/// * overdueLoans = active loans whose pending interest (incl. opening
///   interest) is still > 0 after removing interest accrued in the current
///   calendar month, i.e. interest from earlier months is unpaid.
/// * collectionRate = interestReceivedThisMonth /
///   (interestReceivedThisMonth + pending interest on active loans), 0 if
///   the denominator is 0.
class HomeStats {
  const HomeStats({
    required this.profitThisMonth,
    required this.profitLastMonth,
    required this.profitYear,
    required this.profitLastYear,
    required this.yearMonthly,
    required this.interestDueThisMonth,
    required this.principalCollectedThisMonth,
    required this.disbursedThisMonth,
    required this.totalDisbursed,
    required this.activeLoans,
    required this.activeBorrowers,
    required this.overdueLoans,
    required this.topBorrowers,
    required this.collectionRate,
  });

  final int profitThisMonth, profitLastMonth, profitYear, profitLastYear;

  /// Interest received, January..December of the current year (12 entries).
  final List<int> yearMonthly;
  final int interestDueThisMonth,
      principalCollectedThisMonth,
      disbursedThisMonth,
      totalDisbursed;
  final int activeLoans, activeBorrowers, overdueLoans;

  /// Top 5 by principal + interest across active loans, largest first.
  final List<(String name, int outstanding)> topBorrowers;

  /// 0..1
  final double collectionRate;
}

class HomeStatsService {
  HomeStatsService(this._db);
  final AppDatabase _db;

  Future<HomeStats> load({DateTime? now}) async {
    final n = now ?? DateTime.now();
    final monthStart = dayNum(DateTime.utc(n.year, n.month, 1));
    final nextMonthStart = dayNum(DateTime.utc(n.year, n.month + 1, 1));
    final lastMonthStart = dayNum(DateTime.utc(n.year, n.month - 1, 1));
    final yearStart = dayNum(DateTime.utc(n.year, 1, 1));
    final lastYearStart = dayNum(DateTime.utc(n.year - 1, 1, 1));

    // 1) Collections since the start of last year, one row per day.
    final colRows = await _db.customSelect(
      '''SELECT day, SUM(interest_paise) AS i, SUM(principal_paise) AS p
         FROM collections
         WHERE reversed_at IS NULL AND day >= ?1 AND day < ?2
         GROUP BY day''',
      variables: [Variable.withInt(lastYearStart), Variable.withInt(nextMonthStart)],
      readsFrom: {_db.collections},
    ).get();
    var thisMonth = 0, lastMonth = 0, year = 0, lastYear = 0, principal = 0;
    final monthly = List<int>.filled(12, 0);
    for (final r in colRows) {
      final day = r.read<int>('day');
      final i = r.read<int>('i');
      if (day >= yearStart) {
        year += i;
        monthly[dayToDate(day).month - 1] += i;
      } else {
        lastYear += i;
      }
      if (day >= monthStart) {
        thisMonth += i;
        principal += r.read<int>('p');
      } else if (day >= lastMonthStart) {
        lastMonth += i;
      }
    }
    // Days of last year past Dec are impossible (day < yearStart), but last
    // year's slice must stop at the year boundary: already guaranteed above.

    // 2) Ledger aggregates (non-reversed rows only), one query.
    final led = (await _db.customSelect(
      '''SELECT
           COALESCE(SUM(CASE WHEN e.type = 2 AND e.effective_day >= ?1
               AND e.effective_day < ?2 THEN e.amount_paise END), 0) AS due,
           COALESCE(SUM(CASE WHEN e.type = 0 THEN e.amount_paise END), 0) AS total,
           COALESCE(SUM(CASE WHEN e.type = 0 AND l.is_opening_balance = 0
               AND e.effective_day >= ?1 AND e.effective_day < ?2
               THEN e.amount_paise END), 0) AS month
         FROM ledger_entries e JOIN loans l ON l.id = e.loan_id
         WHERE e.type IN (0, 2)
           AND NOT EXISTS (SELECT 1 FROM ledger_entries r WHERE r.reverses_id = e.id)''',
      variables: [Variable.withInt(monthStart), Variable.withInt(nextMonthStart)],
      readsFrom: {_db.ledgerEntries, _db.loans},
    ).getSingle());

    // 3) Current-month accrual per loan (for the overdue test).
    final accRows = await _db.customSelect(
      '''SELECT e.loan_id AS loan_id, SUM(e.amount_paise) AS a
         FROM ledger_entries e
         WHERE e.type = 2 AND e.effective_day >= ?1
           AND NOT EXISTS (SELECT 1 FROM ledger_entries r WHERE r.reverses_id = e.id)
         GROUP BY e.loan_id''',
      variables: [Variable.withInt(monthStart)],
      readsFrom: {_db.ledgerEntries},
    ).get();
    final curAcc = {
      for (final r in accRows) r.read<int>('loan_id'): r.read<int>('a'),
    };

    // 4) Active loans + borrower names, balances from the shared aggregate.
    final bal = await LendingService(_db).allBalances();
    final loans = await (_db.select(_db.loans).join([
      innerJoin(_db.borrowers, _db.borrowers.id.equalsExp(_db.loans.borrowerId)),
    ])..where(_db.loans.status.equals(LoanStatus.active.index))).get();

    var activeLoans = 0, overdue = 0, pending = 0;
    final borrowerIds = <int>{};
    final perBorrower = <int, int>{};
    final names = <int, String>{};
    for (final r in loans) {
      final loan = r.readTable(_db.loans);
      final b = bal[loan.id];
      if (b == null || b.total <= 0) continue;
      activeLoans++;
      borrowerIds.add(loan.borrowerId);
      names[loan.borrowerId] = r.readTable(_db.borrowers).name;
      perBorrower[loan.borrowerId] = (perBorrower[loan.borrowerId] ?? 0) + b.total;
      if (b.interest > 0) pending += b.interest;
      if (b.interest - (curAcc[loan.id] ?? 0) > 0) overdue++;
    }
    final top = perBorrower.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final denom = thisMonth + pending;
    return HomeStats(
      profitThisMonth: thisMonth,
      profitLastMonth: lastMonth,
      profitYear: year,
      profitLastYear: lastYear,
      yearMonthly: monthly,
      interestDueThisMonth: led.read<int>('due'),
      principalCollectedThisMonth: principal,
      disbursedThisMonth: led.read<int>('month'),
      totalDisbursed: led.read<int>('total'),
      activeLoans: activeLoans,
      activeBorrowers: borrowerIds.length,
      overdueLoans: overdue,
      topBorrowers: [for (final e in top.take(5)) (names[e.key]!, e.value)],
      collectionRate: denom <= 0 ? 0.0 : (thisMonth / denom).clamp(0.0, 1.0),
    );
  }
}
