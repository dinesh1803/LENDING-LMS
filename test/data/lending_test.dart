import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late LendingService svc;
  late int borrower;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    svc = LendingService(db);
    borrower = await BorrowerRepository(db).create(name: 'Ravi');
  });
  tearDown(() => db.close());

  Future<int> loan({int principal = 100000_00, int openingInterest = 0, DateTime? start}) =>
      svc.createLoan(
        borrowerId: borrower,
        startDate: start ?? DateTime.utc(2026, 1, 5),
        dueDay: 5,
        rateBp: 200, // 2% per cycle
        method: InterestMethod.fullCycle,
        repaymentMode: RepaymentMode.flexible,
        principalPaise: principal,
        openingInterestPaise: openingInterest,
      );

  test('opening principal and pending interest are separate entries', () async {
    final id = await loan(principal: 50000_00, openingInterest: 1200_00);
    final b = await svc.balanceOf(id);
    expect(b.principal, 50000_00);
    expect(b.interest, 1200_00);
    final types = (await svc.entriesOf(id)).map((e) => e.type).toList();
    expect(types, [0, 1]);
  });

  test('accrual is idempotent and SQL balance equals ledger balance', () async {
    final id = await loan();
    final asOf = DateTime.utc(2026, 4, 10);
    final first = await svc.accrueAll(asOf: asOf);
    expect(first, greaterThan(0));
    expect(await svc.accrueAll(asOf: asOf), 0);
    final accr = (await svc.entriesOf(id)).where((e) => e.type == 2).toList();
    expect(accr.map((e) => e.periodEndDay).toSet().length, accr.length);
    final sql = (await svc.allBalances())[id]!;
    final dom = await svc.balanceOf(id);
    expect(sql.principal, dom.principal);
    expect(sql.interest, dom.interest);
  });

  test('interest never compounds: pending interest does not earn interest', () async {
    final id = await loan(principal: 100000_00, openingInterest: 5000_00);
    await svc.accrueAll(asOf: DateTime.utc(2026, 2, 6));
    final accr = (await svc.entriesOf(id)).where((e) => e.type == 2).toList();
    expect(accr.single.amountPaise, 2000_00); // 2% of principal only
  });

  test('partial collection, allocation rules, and reversal', () async {
    final id = await loan();
    await svc.accrueAll(); // collect() always accrues up to today first
    final before = await svc.balanceOf(id);
    final cid = await svc.collect(
        loanId: id, date: DateTime.utc(2026, 2, 6), interestPaise: 1000_00, principalPaise: 5000_00);
    final mid = await svc.balanceOf(id);
    expect(mid.interest, before.interest - 1000_00);
    expect(mid.principal, before.principal - 5000_00);
    // cannot over-collect interest
    expect(
        () => svc.collect(
            loanId: id, date: DateTime.utc(2026, 2, 6), interestPaise: 99999999_00, principalPaise: 0),
        throwsA(isA<ValidationException>()));
    await svc.reverseCollection(cid, reason: 'wrong entry');
    final after = await svc.balanceOf(id);
    expect(after.principal, before.principal);
    expect(after.interest, before.interest);
    expect(() => svc.reverseCollection(cid, reason: 'again'), throwsA(isA<ValidationException>()));
    expect(() => svc.reverseCollection(cid, reason: ' '), throwsA(isA<ValidationException>()));
    // nothing was deleted: original + reversal rows still present
    expect((await svc.entriesOf(id)).where((e) => e.type == 7), hasLength(2));
    final sql = (await svc.allBalances())[id]!;
    expect(sql.principal, after.principal);
    expect(sql.interest, after.interest);
  });

  test('close requires zero balances; reversal reopens', () async {
    final id = await loan(principal: 1000_00);
    expect(() => svc.closeLoan(id), throwsA(isA<ValidationException>()));
    await svc.accrueAll();
    final today = DateTime.now();
    final cid = await svc.collect(
        loanId: id, date: today, interestPaise: (await svc.balanceOf(id)).interest, principalPaise: 1000_00);
    await svc.closeLoan(id);
    expect((await svc.loanById(id)).status, LoanStatus.closed.index);
    await svc.reverseCollection(cid, reason: 'mistake');
    expect((await svc.loanById(id)).status, LoanStatus.active.index);
  });

  test('rate change keeps history and refuses retroactive edits', () async {
    final id = await loan();
    await svc.accrueAll(asOf: DateTime.utc(2026, 3, 6));
    expect(() => svc.changeRate(id, DateTime.utc(2026, 1, 10), 300), throwsA(isA<ValidationException>()));
    await svc.changeRate(id, DateTime.utc(2026, 4, 1), 300);
    expect(await svc.ratesOf(id), hasLength(2));
  });

  test('adjustments need a reason and cannot go negative', () async {
    final id = await loan(principal: 1000_00);
    expect(() => svc.adjust(loanId: id, isInterest: true, signedPaise: 10, reason: ''),
        throwsA(isA<ValidationException>()));
    expect(() => svc.adjust(loanId: id, isInterest: false, signedPaise: -2000_00, reason: 'x'),
        throwsA(isA<ValidationException>()));
    await svc.adjust(loanId: id, isInterest: false, signedPaise: -100_00, reason: 'correction');
    expect((await svc.balanceOf(id)).principal, 900_00);
  });

  test('due sheet lists loans and a frozen month is stable', () async {
    final id = await loan();
    final rows = await svc.dueSheet(2026, 3);
    expect(rows.single.loanId, id);
    expect(rows.single.interestDue, greaterThan(0));
    expect(await svc.freezeMonth(2026, 3), 1);
    await svc.collect(
        loanId: id, date: DateTime.utc(2026, 3, 6), interestPaise: 1000_00, principalPaise: 0);
    final snap = await svc.snapshotRows(2026, 3);
    expect(snap.single.interestDue, rows.single.interestDue); // unchanged by later payment
    expect(() => svc.freezeMonth(2026, 3), throwsA(isA<ValidationException>()));
  });

  test('DB rejects ledger update/delete, duplicate accrual period, double reversal', () async {
    final id = await loan();
    await svc.accrueAll(asOf: DateTime.utc(2026, 2, 6));
    final e = (await svc.entriesOf(id)).firstWhere((x) => x.type == 2);
    expect(() => db.customStatement('UPDATE ledger_entries SET amount_paise = 1 WHERE id = ${e.id}'),
        throwsA(anything));
    expect(() => db.customStatement('DELETE FROM ledger_entries WHERE id = ${e.id}'), throwsA(anything));
    expect(
        () => db.customStatement(
            'INSERT INTO ledger_entries (loan_id,type,amount_paise,effective_day,period_end_day,created_at) '
            'VALUES ($id,2,5,${e.effectiveDay},${e.periodEndDay},0)'),
        throwsA(anything));
  });

  test('schema v1 database upgrades to the latest schema without losing data', () async {
    final dir = await Directory.systemTemp.createTemp('lms_mig');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/m.db');
    final a = AppDatabase(NativeDatabase(file));
    final bid = await BorrowerRepository(a).create(name: 'Old Borrower');
    for (final t in ['loans', 'loan_rates', 'ledger_entries', 'collections', 'due_snapshots', 'app_settings', 'borrower_files']) {
      await a.customStatement('DROP TABLE IF EXISTS $t');
    }
    await a.customStatement('PRAGMA user_version = 1');
    await a.close();

    final b = AppDatabase(NativeDatabase(file));
    final s = LendingService(b);
    expect((await BorrowerRepository(b).byId(bid))!.name, 'Old Borrower');
    final lid = await s.createLoan(
        borrowerId: bid,
        startDate: DateTime.utc(2026, 1, 5),
        dueDay: 5,
        rateBp: 200,
        method: InterestMethod.fullCycle,
        repaymentMode: RepaymentMode.flexible,
        principalPaise: 1000_00);
    final e = (await s.entriesOf(lid)).first;
    expect(() => b.customStatement('DELETE FROM ledger_entries WHERE id = ${e.id}'), throwsA(anything));
    await b.close();
  });
}
