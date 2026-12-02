import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/app/providers.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';
import 'package:lms_app/main.dart';

/// Drift streams complete on real async I/O, which the fake-async test clock
/// doesn't advance, so alternate real waits with frame pumps.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('add a group and a borrower through the UI', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)], child: const LmsApp()));
    await settle(tester);
    expect(find.textContaining(RegExp('Good (morning|afternoon|evening)')), findsOneWidget);

    await tester.tap(find.text('Groups').last);
    await settle(tester);
    await tester.tap(find.text('Group').last);
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Village 1');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settle(tester);
    await settle(tester);
    expect(find.text('Village 1'), findsOneWidget);

    await tester.tap(find.text('Borrowers').last);
    await settle(tester);
    await tester.tap(find.text('Add'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Ravi Kumar');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Ravi Kumar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10)); // flush Drift stream cleanup timers
    // In-memory DB: not closed here (close() never completes under the fake clock).
  });

  testWidgets('open a loan and collect a payment through the UI', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final svc = LendingService(db);
    final bid = await tester.runAsync(() => BorrowerRepository(db).create(name: 'Sita Devi'));
    await tester.runAsync(() => svc.createLoan(
        borrowerId: bid!,
        startDate: DateTime.now(),
        dueDay: 5,
        rateBp: 200,
        method: InterestMethod.fullCycle,
        repaymentMode: RepaymentMode.flexible,
        principalPaise: 100000_00,
        openingInterestPaise: 500_00,
        isOpeningBalance: true));
    await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)], child: const LmsApp()));
    await settle(tester);
    await tester.tap(find.text('Borrowers').last);
    await settle(tester);
    await tester.tap(find.text('Sita Devi'));
    await settle(tester);
    await tester.tap(find.textContaining('Loan #1'));
    await settle(tester);
    expect(find.textContaining('₹5.00'), findsNothing);
    expect(find.text('₹1,00,000.00'), findsWidgets);
    await tester.tap(find.text('Collect'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '200');
    await tester.tap(find.text('Save collection'));
    await settle(tester);
    expect(find.text('Collection saved'), findsOneWidget);
    expect(find.text('₹300.00'), findsWidgets); // 500 pending - 200 collected

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
