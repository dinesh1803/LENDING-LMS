import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/app/format.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/reports.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('reports agree with the ledger, incl. reversal and adjustment', () async {
    final g = await GroupRepository(db).create('G1');
    final b = await BorrowerRepository(db).create(name: 'Ravi', groupId: g);
    final svc = LendingService(db);
    final start = DateTime.now().subtract(const Duration(days: 70));
    final loan = await svc.createLoan(borrowerId: b, startDate: start, dueDay: 5, rateBp: 200,
        method: InterestMethod.fullCycle, repaymentMode: RepaymentMode.flexible, principalPaise: 5000000);
    await svc.accrueAll();
    final bal0 = await svc.balanceOf(loan);
    final cid = await svc.collect(loanId: loan, date: DateTime.now(), interestPaise: 100000, principalPaise: 200000);
    final c2 = await svc.collect(loanId: loan, date: DateTime.now(), interestPaise: 0, principalPaise: 100000);
    await svc.reverseCollection(c2, reason: 'wrong');
    expect(cid, isNot(c2));
    final bal = await svc.balanceOf(loan);
    expect(bal.principal, 5000000 - 200000);

    final rs = ReportService(db);
    final st = await rs.statement(b);
    expect(st.totals![4], inr(bal.principal));
    expect(st.totals![5], inr(bal.interest));
    expect(bal0.interest - 100000, bal.interest);

    final out = await rs.outstanding();
    expect(out.rows.single[5], inr(bal.total));
    expect((await rs.byGroup()).rows.single[0], 'G1');

    final col = await rs.collections(DateTime.now().subtract(const Duration(days: 1)), DateTime.now());
    expect(col.rows.length, 1); // reversed one excluded
    expect(col.totals![6], inr(300000));

    expect((await ReportExport.pdf(out)).length, greaterThan(500));
    expect(ReportExport.xlsx(st), isNotEmpty);
    expect((await ReportExport.receipt(collectionId: cid, borrower: 'Ravi', day: 1, mode: 'Cash',
        interestPaise: 1, principalPaise: 2, balanceAfter: 3)).length, greaterThan(500));
  });

  test('PDF embeds fonts for Hindi, Tamil and the rupee sign', () async {
    final t = ReportTable('रवि कुमार / ரவி', ['Borrower', 'Total'], [['रवि कुमार', inr(12345)], ['முருகன்', inr(500)]]);
    final bytes = await ReportExport.pdf(t);
    final raw = String.fromCharCodes(bytes);
    expect(raw, contains('NotoSansDevanagari'));
    expect(raw, contains('NotoSansTamil'));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('monthly profit separates interest due from interest received and nets reversals', () async {
    final b = await BorrowerRepository(db).create(name: 'Ravi');
    final svc = LendingService(db);
    final loan = await svc.createLoan(borrowerId: b, startDate: DateTime.now().subtract(const Duration(days: 100)),
        dueDay: 5, rateBp: 200, method: InterestMethod.fullCycle, repaymentMode: RepaymentMode.flexible, principalPaise: 5000000);
    await svc.accrueAll();
    final c1 = await svc.collect(loanId: loan, date: DateTime.now(), interestPaise: 100000, principalPaise: 0);
    final c2 = await svc.collect(loanId: loan, date: DateTime.now(), interestPaise: 50000, principalPaise: 0);
    await svc.reverseCollection(c2, reason: 'x');
    expect(c1, isNot(c2));
    final t = await ReportService(db).monthlyProfit();
    expect(t.rows.length, 12);
    expect(t.totals![2], inr(100000)); // reversed 50,000 netted out
    // interest due in the report equals everything accrued in the ledger
    final accrued = (await svc.entriesOf(loan)).where((e) => e.type == 2).fold<int>(0, (s, e) => s + e.amountPaise);
    expect(t.totals![1], inr(accrued));
  });
}
