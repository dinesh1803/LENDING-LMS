import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/finance/day.dart';
import '../core/finance/due_date.dart';
import '../core/finance/interest.dart';
import '../core/finance/ledger.dart' hide LedgerEntry;
import '../core/finance/ledger.dart' as dl show LedgerEntry;
import '../core/finance/money.dart';
import 'app_database.dart';
import 'repositories.dart' show ValidationException;
import 'tables.dart';

class LoanBalance {
  const LoanBalance(this.principal, this.interest);
  final Paise principal;
  final Paise interest;
  Paise get total => principal + interest;
}

class DueRow {
  const DueRow({
    required this.loanId,
    required this.borrowerId,
    required this.borrowerName,
    required this.groupId,
    required this.groupName,
    required this.dueDay,
    required this.interestDue,
    required this.principalDue,
    required this.outstandingPrincipal,
    this.carriedInterest,
    this.rateBp,
  });
  final int loanId, borrowerId, dueDay;

  /// Interest from earlier periods that is still unpaid (null for frozen
  /// snapshots, which only store the total).
  final Paise? carriedInterest;

  /// Monthly rate in basis points on the due date (null for snapshots).
  final int? rateBp;
  final String borrowerName;
  final int? groupId;
  final String? groupName;
  final Paise interestDue, principalDue, outstandingPrincipal;
  Paise get totalDue => interestDue + principalDue;
}

/// All money movement goes through here, inside transactions, so the ledger,
/// collections and audit trail can never disagree.
class LendingService {
  LendingService(this._db);
  final AppDatabase _db;

  // ---- helpers ------------------------------------------------------------

  Future<void> _audit(
    String entity,
    int id,
    String action,
    Map<String, Object?> d,
  ) => _db
      .into(_db.auditLogs)
      .insert(
        AuditLogsCompanion.insert(
          entity: entity,
          entityId: id,
          action: action,
          detail: Value(jsonEncode(d)),
          at: DateTime.now(),
        ),
      );

  dl.LedgerEntry _toDomain(LedgerEntry r) => dl.LedgerEntry(
    id: '${r.id}',
    loanId: '${r.loanId}',
    type: TxType.values[r.type],
    amountPaise: r.amountPaise,
    effectiveDate: dayToDate(r.effectiveDay),
    reversesId: r.reversesId?.toString(),
  );

  Future<List<LedgerEntry>> entriesOf(int loanId) =>
      (_db.select(_db.ledgerEntries)
            ..where((e) => e.loanId.equals(loanId))
            ..orderBy([
              (e) => OrderingTerm.asc(e.effectiveDay),
              (e) => OrderingTerm.asc(e.id),
            ]))
          .get();

  Stream<List<LedgerEntry>> watchEntries(int loanId) =>
      (_db.select(_db.ledgerEntries)
            ..where((e) => e.loanId.equals(loanId))
            ..orderBy([
              (e) => OrderingTerm.desc(e.effectiveDay),
              (e) => OrderingTerm.desc(e.id),
            ]))
          .watch();

  Future<Loan> _loan(int id) async {
    final l = await (_db.select(
      _db.loans,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (l == null) throw ValidationException('Loan not found');
    return l;
  }

  Future<List<RateTerm>> _rates(int loanId) async =>
      (await (_db.select(_db.loanRates)
                ..where((r) => r.loanId.equals(loanId))
                ..orderBy([(r) => OrderingTerm.asc(r.effectiveFromDay)]))
              .get())
          .map((r) => RateTerm(dayToDate(r.effectiveFromDay), r.rateBp))
          .toList();

  Future<LoanBalance> balanceOf(int loanId, {int? asOfDay}) async {
    final b = balanceFromLedger(
      (await entriesOf(loanId)).map(_toDomain),
      asOf: asOfDay == null ? null : dayToDate(asOfDay),
    );
    return LoanBalance(b.principal, b.interest);
  }

  /// Balances for every loan in one grouped query (reversed rows excluded).
  Future<Map<int, LoanBalance>> allBalances() async {
    final rows = await _db
        .customSelect(
          '''
      SELECT e.loan_id AS loan_id,
        SUM(CASE e.type WHEN 0 THEN e.amount_paise WHEN 4 THEN -e.amount_paise
                        WHEN 6 THEN e.amount_paise ELSE 0 END) AS principal,
        SUM(CASE e.type WHEN 1 THEN e.amount_paise WHEN 2 THEN e.amount_paise
                        WHEN 5 THEN e.amount_paise WHEN 3 THEN -e.amount_paise ELSE 0 END) AS interest
      FROM ledger_entries e
      WHERE e.type != 7
        AND NOT EXISTS (SELECT 1 FROM ledger_entries r WHERE r.reverses_id = e.id)
      GROUP BY e.loan_id''',
          readsFrom: {_db.ledgerEntries},
        )
        .get();
    return {
      for (final r in rows)
        r.read<int>('loan_id'): LoanBalance(
          r.read<int>('principal'),
          r.read<int>('interest'),
        ),
    };
  }

  Stream<Map<int, LoanBalance>> watchBalances() async* {
    yield await allBalances();
    await for (final _ in _db.tableUpdates(
      TableUpdateQuery.onTable(_db.ledgerEntries),
    )) {
      yield await allBalances();
    }
  }

  // ---- loans --------------------------------------------------------------

  Future<int> createLoan({
    required int borrowerId,
    required DateTime startDate,
    required int dueDay,
    required RateBp rateBp,
    required InterestMethod method,
    required RepaymentMode repaymentMode,
    Paise? monthlyPrincipalPaise,
    required Paise principalPaise,
    Paise openingInterestPaise = 0,
    bool isOpeningBalance = false,
    String? notes,
    int? batchId,
  }) async {
    if (dueDay < 1 || dueDay > 31)
      throw ValidationException('Due day must be 1 to 31');
    if (rateBp < 0) throw ValidationException('Interest rate cannot be negative');
    if (principalPaise <= 0 &&
        !(isOpeningBalance && openingInterestPaise > 0)) {
      throw ValidationException('Principal must be above 0');
    }
    if (openingInterestPaise < 0)
      throw ValidationException('Pending interest cannot be negative');
    if (repaymentMode != RepaymentMode.flexible &&
        (monthlyPrincipalPaise == null || monthlyPrincipalPaise <= 0)) {
      throw ValidationException('Enter the fixed monthly principal');
    }
    final start = dayNum(startDate);
    return _db.transaction(() async {
      final loanId = await _db
          .into(_db.loans)
          .insert(
            LoansCompanion.insert(
              borrowerId: borrowerId,
              startDay: start,
              dueDay: dueDay,
              method: method.index,
              repaymentMode: repaymentMode.index,
              monthlyPrincipalPaise: Value(
                repaymentMode == RepaymentMode.flexible
                    ? null
                    : monthlyPrincipalPaise,
              ),
              accruedThroughDay: start,
              isOpeningBalance: Value(isOpeningBalance),
              notes: Value(notes),
              createdAt: DateTime.now(),
            ),
          );
      await _db
          .into(_db.loanRates)
          .insert(
            LoanRatesCompanion.insert(
              loanId: loanId,
              effectiveFromDay: start,
              rateBp: rateBp,
              createdAt: DateTime.now(),
            ),
          );
      if (principalPaise > 0) {
        await _post(
          loanId,
          TxType.openingPrincipal,
          principalPaise,
          start,
          note: isOpeningBalance ? 'Opening principal' : 'Loan disbursed',
          batchId: batchId,
        );
      }
      if (openingInterestPaise > 0) {
        await _post(
          loanId,
          TxType.openingInterest,
          openingInterestPaise,
          start,
          note: 'Opening pending interest',
          batchId: batchId,
        );
      }
      await _audit('loan', loanId, 'create', {
        'borrowerId': borrowerId,
        'principal': principalPaise,
        'openingInterest': openingInterestPaise,
        'rateBp': rateBp,
        'dueDay': dueDay,
        'method': method.name,
        'mode': repaymentMode.name,
        'opening': isOpeningBalance,
      });
      return loanId;
    });
  }

  Future<int> _post(
    int loanId,
    TxType type,
    Paise amount,
    int day, {
    int? reverses,
    int? periodEnd,
    int? collectionId,
    int? batchId,
    String? note,
  }) => _db
      .into(_db.ledgerEntries)
      .insert(
        LedgerEntriesCompanion.insert(
          loanId: loanId,
          type: type.index,
          amountPaise: amount,
          effectiveDay: day,
          reversesId: Value(reverses),
          periodEndDay: Value(periodEnd),
          collectionId: Value(collectionId),
          batchId: Value(batchId),
          note: Value(note),
          createdAt: DateTime.now(),
        ),
      );

  /// Adds a new rate from [effective]. Past, already-accrued cycles are never
  /// rewritten, so the date must be on or after the accrued-through day.
  Future<void> changeRate(int loanId, DateTime effective, RateBp rateBp) async {
    if (rateBp < 0) throw ValidationException('Interest rate cannot be negative');
    await _db.transaction(() async {
      final loan = await _loan(loanId);
      final day = dayNum(effective);
      if (day < loan.accruedThroughDay) {
        throw ValidationException(
          'Interest is already posted up to ${_fmt(loan.accruedThroughDay)}; choose a later date',
        );
      }
      final same =
          await (_db.select(_db.loanRates)..where(
                (r) => r.loanId.equals(loanId) & r.effectiveFromDay.equals(day),
              ))
              .get();
      if (same.isNotEmpty)
        throw ValidationException('A rate already starts on that date');
      await _db
          .into(_db.loanRates)
          .insert(
            LoanRatesCompanion.insert(
              loanId: loanId,
              effectiveFromDay: day,
              rateBp: rateBp,
              createdAt: DateTime.now(),
            ),
          );
      await _audit('loan', loanId, 'rate_change', {
        'from': _fmt(day),
        'rateBp': rateBp,
      });
    });
  }

  Future<void> closeLoan(int loanId) async {
    await _db.transaction(() async {
      final loan = await _loan(loanId);
      await _accrueLoan(loan, todayNum());
      final b = await balanceOf(loanId);
      if (!canClose(Balance(principal: b.principal, interest: b.interest))) {
        throw ValidationException(
          'Cannot close: principal and interest must both be zero',
        );
      }
      await (_db.update(_db.loans)..where((l) => l.id.equals(loanId))).write(
        LoansCompanion(
          status: Value(LoanStatus.closed.index),
          closedDay: Value(todayNum()),
        ),
      );
      await _audit('loan', loanId, 'close', {});
    });
  }

  // ---- interest accrual ---------------------------------------------------

  List<({Cycle cycle, Paise interest})> _plan(
    Loan loan,
    List<LedgerEntry> entries,
    List<RateTerm> rates,
    int asOfDay, {
    Set<DateTime> posted = const {},
  }) {
    final cycles = dueCycles(
      dueDay: loan.dueDay,
      accruedThrough: dayToDate(loan.accruedThroughDay),
      asOf: dayToDate(asOfDay),
      alreadyPostedEnds: posted,
    );
    if (cycles.isEmpty) return const [];
    final live = _liveEntries(entries);
    final changes = <PrincipalChange>[
      for (final e in live)
        if (TxType.values[e.type] == TxType.openingPrincipal)
          PrincipalChange(dayToDate(e.effectiveDay), e.amountPaise)
        else if (TxType.values[e.type] == TxType.principalRepayment)
          PrincipalChange(dayToDate(e.effectiveDay), -e.amountPaise)
        else if (TxType.values[e.type] == TxType.principalAdjustment)
          PrincipalChange(dayToDate(e.effectiveDay), e.amountPaise),
    ];
    return [
      for (final c in cycles)
        (
          cycle: c,
          interest: cycleInterest(
            method: InterestMethod.values[loan.method],
            cycle: c,
            openingPrincipal: 0,
            changes: changes,
            rates: rates,
          ),
        ),
    ];
  }

  List<LedgerEntry> _liveEntries(List<LedgerEntry> all) {
    final reversed = {
      for (final e in all)
        if (e.reversesId != null) e.reversesId!,
    };
    return all
        .where(
          (e) => e.type != TxType.reversal.index && !reversed.contains(e.id),
        )
        .toList();
  }

  Future<int> _accrueLoan(Loan loan, int asOfDay) async {
    if (loan.status != LoanStatus.active.index) return 0;
    final entries = await entriesOf(loan.id);
    final posted = {
      for (final e in entries)
        if (e.type == TxType.interestAccrual.index && e.periodEndDay != null)
          dayToDate(e.periodEndDay!),
    };
    final plan = _plan(
      loan,
      entries,
      await _rates(loan.id),
      asOfDay,
      posted: posted,
    );
    if (plan.isEmpty) return 0;
    var n = 0;
    for (final p in plan) {
      if (p.interest > 0) {
        await _post(
          loan.id,
          TxType.interestAccrual,
          p.interest,
          dayNum(p.cycle.end),
          periodEnd: dayNum(p.cycle.end),
          note: 'Interest for cycle ending ${_fmt(dayNum(p.cycle.end))}',
        );
        n++;
      }
    }
    await (_db.update(_db.loans)..where((l) => l.id.equals(loan.id))).write(
      LoansCompanion(accruedThroughDay: Value(dayNum(plan.last.cycle.end))),
    );
    return n;
  }

  /// Posts every due interest cycle up to [asOf] for all active loans.
  /// Idempotent: running it twice posts nothing new. Only loans that actually
  /// have a cycle due are loaded in full.
  Future<int> accrueAll({DateTime? asOf}) async {
    final day = dayNum(asOf ?? DateTime.now());
    final active = await (_db.select(
      _db.loans,
    )..where((l) => l.status.equals(LoanStatus.active.index))).get();
    var posted = 0;
    for (final loan in active) {
      final next = nextDueAfter(dayToDate(loan.accruedThroughDay), loan.dueDay);
      if (dayNum(next) > day) continue;
      posted += await _db.transaction(() => _accrueLoan(loan, day));
    }
    return posted;
  }

  // ---- collections --------------------------------------------------------

  Future<int> collect({
    required int loanId,
    required DateTime date,
    required Paise interestPaise,
    required Paise principalPaise,
    String paymentMode = 'Cash',
    String? note,
  }) async {
    final day = dayNum(date);
    if (day > todayNum())
      throw ValidationException('Collection date cannot be in the future');
    return _db.transaction(() async {
      final loan = await _loan(loanId);
      if (day < loan.startDay)
        throw ValidationException('Date is before the loan started');
      await _accrueLoan(loan, todayNum());
      final b = await balanceOf(loanId);
      try {
        allocatePayment(
          balance: Balance(principal: b.principal, interest: b.interest),
          interestPaise: interestPaise,
          principalPaise: principalPaise,
          loanActive: loan.status == LoanStatus.active.index,
        );
      } on PostingException catch (e) {
        throw ValidationException(e.message);
      }
      final cid = await _db
          .into(_db.collections)
          .insert(
            CollectionsCompanion.insert(
              loanId: loanId,
              borrowerId: loan.borrowerId,
              day: day,
              interestPaise: interestPaise,
              principalPaise: principalPaise,
              paymentMode: Value(paymentMode),
              note: Value(note),
              createdAt: DateTime.now(),
            ),
          );
      if (interestPaise > 0) {
        await _post(
          loanId,
          TxType.interestCollection,
          interestPaise,
          day,
          collectionId: cid,
          note: note,
        );
      }
      if (principalPaise > 0) {
        await _post(
          loanId,
          TxType.principalRepayment,
          principalPaise,
          day,
          collectionId: cid,
          note: note,
        );
      }
      await _audit('collection', cid, 'create', {
        'loanId': loanId,
        'interest': interestPaise,
        'principal': principalPaise,
        'day': _fmt(day),
      });
      // Fully paid off: close the loan automatically (a reversal reopens it).
      if (loan.status == LoanStatus.active.index &&
          b.principal - principalPaise == 0 &&
          b.interest - interestPaise == 0) {
        await _db.update(_db.loans).replace(
          loan.copyWith(
            status: LoanStatus.closed.index,
            closedDay: Value(todayNum()),
          ),
        );
        await _audit('loan', loanId, 'close', {'auto': true});
      }
      return cid;
    });
  }

  /// Settles everything owed today in one collection and closes the loan.
  /// Returns the amount settled (principal + interest) in paise.
  Future<int> foreclose(
    int loanId, {
    String paymentMode = 'Cash',
    String? note,
  }) async {
    return _db.transaction(() async {
      final loan = await _loan(loanId);
      if (loan.status != LoanStatus.active.index) {
        throw ValidationException('Loan is already closed');
      }
      await _accrueLoan(loan, todayNum());
      final b = await balanceOf(loanId);
      if (b.principal + b.interest > 0) {
        await collect(
          loanId: loanId,
          date: DateTime.now(),
          interestPaise: b.interest,
          principalPaise: b.principal,
          paymentMode: paymentMode,
          note: note ?? 'Foreclosure',
        );
      } else {
        await closeLoan(loanId);
      }
      return b.principal + b.interest;
    });
  }

  /// Cancels a collection by posting reversal rows. Nothing is deleted.
  Future<void> reverseCollection(
    int collectionId, {
    required String reason,
  }) async {
    if (reason.trim().isEmpty)
      throw ValidationException('A reason is required');
    await _db.transaction(() async {
      final c = await (_db.select(
        _db.collections,
      )..where((t) => t.id.equals(collectionId))).getSingleOrNull();
      if (c == null) throw ValidationException('Collection not found');
      if (c.reversedAt != null) throw ValidationException('Already reversed');
      final rows = await (_db.select(
        _db.ledgerEntries,
      )..where((e) => e.collectionId.equals(collectionId))).get();
      for (final r in rows) {
        await _post(
          r.loanId,
          TxType.reversal,
          r.amountPaise,
          r.effectiveDay,
          reverses: r.id,
          collectionId: collectionId,
          note: 'Reversed: ${reason.trim()}',
        );
      }
      await (_db.update(_db.collections)
            ..where((t) => t.id.equals(collectionId)))
          .write(CollectionsCompanion(reversedAt: Value(DateTime.now())));
      final loan = await _loan(c.loanId);
      if (loan.status == LoanStatus.closed.index) {
        await (_db.update(_db.loans)..where((l) => l.id.equals(loan.id))).write(
          LoansCompanion(
            status: Value(LoanStatus.active.index),
            closedDay: const Value(null),
          ),
        );
      }
      await _audit('collection', collectionId, 'reverse', {
        'reason': reason.trim(),
      });
    });
  }

  /// Signed correction to interest or principal, with a mandatory reason.
  Future<void> adjust({
    required int loanId,
    required bool isInterest,
    required Paise signedPaise,
    required String reason,
  }) async {
    if (reason.trim().isEmpty)
      throw ValidationException('A reason is required');
    if (signedPaise == 0)
      throw ValidationException('Adjustment cannot be zero');
    await _db.transaction(() async {
      final loan = await _loan(loanId);
      if (loan.status != LoanStatus.active.index) {
        throw ValidationException('Cannot adjust a closed loan');
      }
      final b = await balanceOf(loanId);
      if ((isInterest ? b.interest : b.principal) + signedPaise < 0) {
        throw ValidationException('Adjustment would make the balance negative');
      }
      await _post(
        loanId,
        isInterest ? TxType.interestAdjustment : TxType.principalAdjustment,
        signedPaise,
        todayNum(),
        note: reason.trim(),
      );
      await _audit('loan', loan.id, 'adjust', {
        'kind': isInterest ? 'interest' : 'principal',
        'amount': signedPaise,
        'reason': reason.trim(),
      });
    });
  }

  // ---- due sheet ----------------------------------------------------------

  /// What is due for [year]-[month]: interest already pending, plus the cycle
  /// interest that falls due this month but is not posted yet, plus the fixed
  /// monthly principal where configured.
  Future<List<DueRow>> dueSheet(int year, int month) async {
    final monthEnd = dayNum(
      DateTime.utc(year, month, daysInMonth(year, month)),
    );
    final loans = await (_db.select(
      _db.loans,
    )..where((l) => l.status.equals(LoanStatus.active.index))).get();
    if (loans.isEmpty) return const [];
    final bal = await allBalances();
    final borrowers = {
      for (final b in await _db.select(_db.borrowers).get()) b.id: b,
    };
    final groups = {
      for (final g in await _db.select(_db.borrowerGroups).get()) g.id: g.name,
    };
    final rows = <DueRow>[];
    for (final loan in loans) {
      final b = bal[loan.id] ?? const LoanBalance(0, 0);
      var upcoming = 0;
      final due = dueDateFor(year, month, loan.dueDay);
      if (dayNum(due) > loan.accruedThroughDay) {
        final entries = await entriesOf(loan.id);
        final posted = {
          for (final e in entries)
            if (e.type == TxType.interestAccrual.index &&
                e.periodEndDay != null)
              dayToDate(e.periodEndDay!),
        };
        upcoming = _plan(
          loan,
          entries,
          await _rates(loan.id),
          dayNum(due),
          posted: posted,
        ).fold(0, (s, p) => s + p.interest);
      }
      var principalDue = 0;
      if (loan.repaymentMode != RepaymentMode.flexible.index &&
          loan.monthlyPrincipalPaise != null) {
        final monthStart = dayNum(DateTime.utc(year, month, 1));
        var before = 0; // principal at month end, before this month's repayments
        var paid = 0; // principal repaid inside the month
        for (final e in _liveEntries(await entriesOf(loan.id))) {
          final t = TxType.values[e.type];
          if (t == TxType.openingPrincipal || t == TxType.principalAdjustment) {
            if (e.effectiveDay <= monthEnd) before += e.amountPaise;
          } else if (t == TxType.principalRepayment) {
            if (e.effectiveDay < monthStart) {
              before -= e.amountPaise;
            } else if (e.effectiveDay <= monthEnd) {
              paid += e.amountPaise;
            }
          }
        }
        final instalment = scheduledPrincipalDue(
          monthlyPaise: loan.monthlyPrincipalPaise!,
          carriedOverPaise: 0,
          outstandingPrincipal: before < 0 ? 0 : before,
        );
        principalDue = instalment > paid ? instalment - paid : 0;
        if (principalDue > b.principal) principalDue = b.principal;
      }
      final interestDue = b.interest + upcoming;
      if (interestDue == 0 && principalDue == 0) continue;
      final br = borrowers[loan.borrowerId]!;
      rows.add(
        DueRow(
          loanId: loan.id,
          borrowerId: br.id,
          borrowerName: br.name,
          groupId: br.groupId,
          groupName: br.groupId == null ? null : groups[br.groupId],
          dueDay: due.day,
          interestDue: interestDue,
          principalDue: principalDue,
          outstandingPrincipal: b.principal,
          carriedInterest: b.interest,
          rateBp: rateOn(await _rates(loan.id), due),
        ),
      );
    }
    rows.sort((a, b) {
      final g = (a.groupName ?? '~').compareTo(b.groupName ?? '~');
      return g != 0
          ? g
          : a.dueDay != b.dueDay
          ? a.dueDay.compareTo(b.dueDay)
          : a.borrowerName.compareTo(b.borrowerName);
    });
    assert(monthEnd > 0);
    return rows;
  }

  static String monthKey(int y, int m) => '$y-${m.toString().padLeft(2, '0')}';

  Future<bool> hasSnapshot(int y, int m) async =>
      (await (_db.select(_db.dueSnapshots)
                ..where((s) => s.month.equals(monthKey(y, m)))
                ..limit(1))
              .get())
          .isNotEmpty;

  /// Freezes the month's sheet. A frozen month is never regenerated.
  Future<int> freezeMonth(int y, int m) async {
    if (await hasSnapshot(y, m))
      throw ValidationException('This month is already frozen');
    final rows = await dueSheet(y, m);
    await _db.transaction(() async {
      final now = DateTime.now();
      for (final r in rows) {
        await _db
            .into(_db.dueSnapshots)
            .insert(
              DueSnapshotsCompanion.insert(
                month: monthKey(y, m),
                loanId: r.loanId,
                borrowerId: r.borrowerId,
                borrowerName: r.borrowerName,
                groupId: Value(r.groupId),
                groupName: Value(r.groupName),
                dueDay: r.dueDay,
                interestDuePaise: r.interestDue,
                principalDuePaise: r.principalDue,
                outstandingPrincipalPaise: r.outstandingPrincipal,
                generatedAt: now,
              ),
            );
      }
      await _audit('due_sheet', y * 100 + m, 'freeze', {'rows': rows.length});
    });
    return rows.length;
  }

  Future<List<DueRow>> snapshotRows(int y, int m) async =>
      (await (_db.select(
            _db.dueSnapshots,
          )..where((s) => s.month.equals(monthKey(y, m)))).get())
          .map(
            (s) => DueRow(
              loanId: s.loanId,
              borrowerId: s.borrowerId,
              borrowerName: s.borrowerName,
              groupId: s.groupId,
              groupName: s.groupName,
              dueDay: s.dueDay,
              interestDue: s.interestDuePaise,
              principalDue: s.principalDuePaise,
              outstandingPrincipal: s.outstandingPrincipalPaise,
            ),
          )
          .toList()
        ..sort((a, b) {
          final g = (a.groupName ?? '~').compareTo(b.groupName ?? '~');
          return g != 0 ? g : a.dueDay.compareTo(b.dueDay);
        });

  // ---- misc ---------------------------------------------------------------

  Stream<List<Loan>> watchLoansOf(int borrowerId) =>
      (_db.select(_db.loans)
            ..where((l) => l.borrowerId.equals(borrowerId))
            ..orderBy([(l) => OrderingTerm.desc(l.id)]))
          .watch();

  Stream<List<Collection>> watchCollectionsOf(int loanId) =>
      (_db.select(_db.collections)
            ..where((c) => c.loanId.equals(loanId))
            ..orderBy([
              (c) => OrderingTerm.desc(c.day),
              (c) => OrderingTerm.desc(c.id),
            ]))
          .watch();

  Future<List<RateTerm>> ratesOf(int loanId) => _rates(loanId);

  Future<Loan> loanById(int id) => _loan(id);

  static String _fmt(int day) {
    final d = dayToDate(day);
    return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
  }
}
