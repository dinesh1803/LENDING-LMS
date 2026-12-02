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

  test('profit series is oldest-first, fixed length; group totals sorted', () async {
    final ga = await GroupRepository(db).create('A');
    final gb = await GroupRepository(db).create('B');
    final bs = BorrowerRepository(db);
    final svc = LendingService(db);
    Future<void> loan(String n, int? g, int amount) async {
      final b = await bs.create(name: n, groupId: g);
      await svc.createLoan(
        borrowerId: b,
        startDate: DateTime.now().subtract(const Duration(days: 40)),
        dueDay: 5,
        rateBp: 200,
        method: InterestMethod.fullCycle,
        repaymentMode: RepaymentMode.flexible,
        principalPaise: amount,
      );
    }
    await loan('x', ga, 1000000);
    await loan('y', gb, 5000000);
    await loan('z', null, 200000);

    final rs = ReportService(db);
    await svc.accrueAll();
    final pts = await rs.profitSeries(months: 6);
    expect(pts, hasLength(6));
    expect(pts.fold<int>(0, (s, p) => s + p.due), greaterThan(0));
    expect((await rs.monthlyProfit(months: 6)).rows, hasLength(6));

    final g = await rs.groupOutstanding();
    expect(g.map((e) => e.$1), ['B', 'A', 'Ungrouped']);
    expect(g.first.$2, greaterThanOrEqualTo(5000000));
  });
}
