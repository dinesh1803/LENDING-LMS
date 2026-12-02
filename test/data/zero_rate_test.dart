import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/core/finance/ledger.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/reports.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('0% loan accrues nothing, negative rate refused', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = LendingService(db);
    final b = await BorrowerRepository(db).create(name: 'Zero');
    Future<int> mk(int rate) => svc.createLoan(
          borrowerId: b,
          startDate: DateTime.now().subtract(const Duration(days: 100)),
          dueDay: 5,
          rateBp: rate,
          method: InterestMethod.fullCycle,
          repaymentMode: RepaymentMode.flexible,
          principalPaise: 100000_00,
        );
    final id = await mk(0);
    await svc.accrueAll();
    await svc.accrueAll();
    final bal = await svc.balanceOf(id);
    expect(bal.principal, 100000_00);
    expect(bal.interest, 0);
    expect(
      (await svc.entriesOf(id)).where((e) => e.type == TxType.interestAccrual.index),
      isEmpty,
    );
    expect(() => mk(-1), throwsA(isA<ValidationException>()));
  });

  test('CSV export neutralises formula cells', () {
    final out = ReportExport.csv(ReportTable('t', ['Name', 'Amt'], [
      ['=HYPERLINK("http://x")', '-500.00'],
      ['+cmd', 'ok'],
    ]));
    expect(out, contains("\"'=HYPERLINK"));
    expect(out, contains("'+cmd"));
    expect(out, contains(',-500.00'));
  });
}
