import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/app/format.dart';
import 'package:lms_app/core/finance/day.dart';
import 'package:lms_app/core/finance/due_date.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/reports.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> seed() async {
    final g = await GroupRepository(db).create('Village 1');
    final b = await BorrowerRepository(db)
        .create(name: 'Ravi', mobile: '9876543210', groupId: g);
    await LendingService(db).createLoan(
      borrowerId: b,
      startDate: DateTime.now(),
      dueDay: 5,
      rateBp: 200,
      method: InterestMethod.fullCycle,
      repaymentMode: RepaymentMode.flexible,
      principalPaise: 5000000,
    );
    return b;
  }

  test('outstanding rows carry next due date and status', () async {
    await seed();
    final t = await ReportService(db).outstanding();
    final i = t.headers.indexOf('Next due');
    expect(i, greaterThan(-1));
    expect(t.headers, contains('Status'));
    final n = DateTime.now();
    final expected = fmtDate(nextDueAfter(DateTime.utc(n.year, n.month, n.day), 5));
    expect(t.rows.single[i], expected);
    expect(t.rows.single.length, t.headers.length);
    expect(t.totals!.length, t.headers.length);
    final pdf = await ReportExport.pdf(t);
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    expect(ReportExport.csv(t), contains(expected));
  });

  test('group summary and statement show next due date', () async {
    final b = await seed();
    final rs = ReportService(db);
    final g = await rs.byGroup();
    expect(g.headers, contains('Next due'));
    expect(g.rows.single.length, g.headers.length);
    expect(g.totals!.length, g.headers.length);
    final st = await rs.statement(b);
    expect(st.subtitle, contains('Next due date:'));
  });

  test('loanDueInfo flags overdue days', () {
    final today = DateTime.utc(2026, 11, 22);
    final late = loanDueInfo(
      dueDay: 5,
      accruedThroughDay: dayNum(DateTime.utc(2026, 11, 5)),
      interestPaise: 100,
      today: dayNum(today),
    );
    expect(late.overdue, isTrue);
    expect(late.daysLate, 17);
    final ok = loanDueInfo(
      dueDay: 25,
      accruedThroughDay: dayNum(DateTime.utc(2026, 10, 25)),
      interestPaise: 0,
      today: dayNum(today),
    );
    expect(ok.overdue, isFalse);
    expect(fmtDate(ok.next), '25 Nov 2026');
  });

  test('rate and interest breakdown appear in outstanding and worksheet', () async {
    await seed();
    final out = await ReportService(db).outstanding();
    expect(out.rows.single[out.headers.indexOf('Rate')], '2%/mo');
    final n = DateTime.now();
    final w = await ReportService(db).dueWorksheet(n.year, n.month);
    final t = w.toTable();
    expect(t.headers, containsAll(['Rate', 'Interest breakdown']));
    expect(t.rows.length, t.rows.length);
    expect(interestBreakdown(total: 600000, carried: 300000, month: 12), 'Nov ₹3,000.00 + Dec ₹3,000.00');
    expect(interestBreakdown(total: 300000, carried: 0, month: 12), '');
    expect(rateText(250), '2.5%');
  });
}
