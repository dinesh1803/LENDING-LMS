// Renders key screens to PNGs under /tmp/shots (visual review aid; not a unit test).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/app/providers.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';
import 'package:lms_app/main.dart';

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> shot(WidgetTester t, String name) async {
  final b = t.binding.rootElement!.renderObject!;
  Object? r = b;
  RenderRepaintBoundary? rb;
  void walk(RenderObject o) {
    if (o is RenderRepaintBoundary && o.size.height > 600) rb = o;
    o.visitChildren(walk);
  }

  walk(b);
  await t.runAsync(() async {
    final img = await rb!.toImage(pixelRatio: 1.5);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    await Directory('/tmp/shots').create(recursive: true);
    await File('/tmp/shots/$name.png').writeAsBytes(d!.buffer.asUint8List());
  });
  r;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  testWidgets('shots', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    for (final f in ['NotoSans-Regular', 'NotoSans-Bold']) {
      final l = FontLoader('Roboto')
        ..addFont(
          Future.value(
            ByteData.view(File('assets/fonts/$f.ttf').readAsBytesSync().buffer),
          ),
        );
      await tester.runAsync(l.load);
    }
    final db = AppDatabase(NativeDatabase.memory());
    final svc = LendingService(db);
    final g = await tester.runAsync(
      () => GroupRepository(db).create('Market Street'),
    );
    int? first;
    for (final (i, n) in [
      'Ravi Kumar',
      'Sita Devi',
      'Meena Iyer',
      'Arun Patel',
      'Lakshmi N',
    ].indexed) {
      final bid = await tester.runAsync(
        () =>
            BorrowerRepository(db)
                .create(name: n, mobile: '98765432${10 + i}', groupId: g),
      );
      first ??= bid;
      await tester.runAsync(
        () => svc.createLoan(
          borrowerId: bid!,
          startDate: DateTime.now().subtract(Duration(days: 70 + i * 9)),
          dueDay: 5 + i,
          rateBp: 200,
          method: InterestMethod.fullCycle,
          repaymentMode: RepaymentMode.flexible,
          principalPaise: (50000 + i * 25000) * 100,
          openingInterestPaise: 500_00 * i,
          isOpeningBalance: true,
        ),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const LmsApp(),
      ),
    );
    await settle(tester);
    await shot(tester, '1_dashboard');
    await tester.tap(find.text('Borrowers').last);
    await settle(tester);
    await shot(tester, '2_borrowers');
    await tester.tap(find.text('Due').last);
    await settle(tester);
    await shot(tester, '3_due');
    await tester.tap(find.text('Groups').last);
    await settle(tester);
    await shot(tester, '4_groups');
    await tester.tap(find.text('Borrowers').last);
    await settle(tester);
    await tester.tap(find.text('Ravi Kumar'));
    await settle(tester);
    await shot(tester, '5_borrower');
    await tester.tap(find.textContaining('Loan #'));
    await settle(tester);
    await settle(tester);
    await shot(tester, '6_loan');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
