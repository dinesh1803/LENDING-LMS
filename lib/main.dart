import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/temp_files.dart';
import 'data/auto_backup.dart';
import 'data/db_open.dart';
import 'data/lending.dart';
import 'data/reminders.dart';
import 'features/security/app_lock.dart';
import 'features/security/pin_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  // Post any interest cycles that fell due while the app was closed.
  try {
    await LendingService(db).accrueAll();
  } catch (e) {
    debugPrint('accrual failed: $e');
  }
  sweepSensitiveTemp(coldStart: true); // fire and forget; nothing waits on a picked file yet
  Reminders.reschedule(db);
  AutoBackup().runIfDue(db); // fire and forget, errors are recorded
  AppLifecycleListener(
    onPause: () {
      AutoBackup().runIfDue(db);
      Reminders.reschedule(db);
    },
    onResume: () => sweepSensitiveTemp(), // a backgrounded app is rarely restarted; picker cache untouched
  );
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const LmsApp(),
    ),
  );
}

class LmsApp extends StatefulWidget {
  const LmsApp({super.key});
  @override
  State<LmsApp> createState() => _LmsAppState();
}

class _LmsAppState extends State<LmsApp> {
  final _router = buildRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Lending',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    routerConfig: _router,
    builder: (context, child) => AppLockGate(store: PinStore(), child: child!),
  );
}
