import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/home_stats.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late LendingService svc;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    svc = LendingService(db);
  });
  tearDown(() => db.close());

  Future<int> loan(String name, int amount) async {
    final b = await BorrowerRepository(db).create(name: name);
    return svc.createLoan(
      borrowerId: b,
      startDate: DateTime.now().subtract(const Duration(days: 70)),
      dueDay: 5,
      rateBp: 400,
      method: InterestMethod.fullCycle,
      repaymentMode: RepaymentMode.flexible,
      principalPaise: amount,
    );
  }

  test('profit, reversal, yearly series, top borrowers', () async {
    final l1 = await loan('Small', 1000000);
    await loan('Big', 9000000);
    await loan('Mid', 4000000);
    await svc.accrueAll();
    final now = DateTime.now();

    var s = await HomeStatsService(db).load(now: now);
    expect(s.activeLoans, 3);
    expect(s.activeBorrowers, 3);
    expect(s.profitThisMonth, 0);
    expect(s.yearMonthly, hasLength(12));
    expect(s.totalDisbursed, 14000000);
    expect(s.topBorrowers.map((e) => e.$1), ['Big', 'Mid', 'Small']);
    final tot = s.topBorrowers.map((e) => e.$2).toList();
    expect(tot, [...tot]..sort((a, b) => b.compareTo(a)));
    expect(s.overdueLoans, greaterThan(0));

    final id = await svc.collect(
      loanId: l1,
      date: now,
      interestPaise: 12345,
      principalPaise: 5000,
    );
    s = await HomeStatsService(db).load(now: now);
    expect(s.profitThisMonth, 12345);
    expect(s.yearMonthly[now.month - 1], 12345);
    expect(s.profitYear, 12345);
    expect(s.principalCollectedThisMonth, 5000);
    expect(s.collectionRate, inInclusiveRange(0.0, 1.0));
    expect(s.collectionRate, greaterThan(0));

    await svc.reverseCollection(id, reason: 'test');
    s = await HomeStatsService(db).load(now: now);
    expect(s.profitThisMonth, 0);
    expect(s.yearMonthly[now.month - 1], 0);
    expect(s.principalCollectedThisMonth, 0);
  });
}
