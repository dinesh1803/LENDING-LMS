import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late LendingService svc;
  late int loanId;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    svc = LendingService(db);
    final b = await BorrowerRepository(db).create(name: 'Ravi');
    loanId = await svc.createLoan(
      borrowerId: b,
      startDate: DateTime.now().subtract(const Duration(days: 70)),
      dueDay: 5,
      rateBp: 400,
      method: InterestMethod.fullCycle,
      repaymentMode: RepaymentMode.flexible,
      principalPaise: 10000000,
    );
  });
  tearDown(() => db.close());

  Future<int> status() async =>
      (await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle()).status;

  test('foreclose settles principal + interest and closes; reversal reopens', () async {
    await svc.accrueAll();
    final paid = await svc.foreclose(loanId, paymentMode: 'UPI');
    expect(paid, greaterThan(10000000));
    final b = await svc.balanceOf(loanId);
    expect(b.principal + b.interest, 0);
    expect(await status(), LoanStatus.closed.index);
    await expectLater(svc.foreclose(loanId), throwsA(isA<ValidationException>()));
    final c = await db.select(db.collections).getSingle();
    await svc.reverseCollection(c.id, reason: 'mistake');
    expect(await status(), LoanStatus.active.index);
  });

  test('paying everything by hand closes the loan automatically', () async {
    await svc.accrueAll();
    final b = await svc.balanceOf(loanId);
    await svc.collect(
        loanId: loanId, date: DateTime.now(), interestPaise: b.interest, principalPaise: b.principal);
    expect(await status(), LoanStatus.closed.index);
  });

  test('partial payment keeps it open', () async {
    await svc.collect(loanId: loanId, date: DateTime.now(), interestPaise: 0, principalPaise: 100);
    expect(await status(), LoanStatus.active.index);
  });
}
