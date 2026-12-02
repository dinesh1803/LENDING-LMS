import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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

  test('due worksheet values and pdf', () async {
    final g = await GroupRepository(db).create('Village 1');
    final b = await BorrowerRepository(db)
        .create(name: 'Ravi', mobile: '9876543210', groupId: g);
    final svc = LendingService(db);
    final now = DateTime.now();
    await svc.createLoan(
      borrowerId: b,
      startDate: now.subtract(const Duration(days: 40)),
      dueDay: 5,
      rateBp: 200,
      method: InterestMethod.fullCycle,
      repaymentMode: RepaymentMode.flexible,
      principalPaise: 5000000,
    );
    final next = DateTime(now.year, now.month + 1, 1);
    final rs = ReportService(db);
    final w = await rs.dueWorksheet(next.year, next.month);
    expect(w.groups.keys, ['Village 1']);
    final r = w.groups['Village 1']!.single;
    expect(r.name, 'Ravi');
    expect(r.borrowerId, isPositive);
    expect(r.totalGiven, 5000000);
    expect(r.remaining, 5000000);
    expect(r.interest, greaterThan(0));
    expect(w.toTable().headers, contains('Remaining principal'));
    final pdf = await ReportExport.dueWorksheetPdf(w);
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
  });
}
