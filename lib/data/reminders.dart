import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/finance/due_date.dart';
import 'app_database.dart';
import 'lending.dart';
import 'tables.dart';

/// How many loans fall due on each of the next [days] days (starting today).
/// Loans with nothing outstanding are not counted.
List<int> dueCounts(
  List<Loan> loans,
  Map<int, LoanBalance> bal,
  DateTime today, {
  int days = 7,
}) {
  final out = List.filled(days, 0);
  for (var i = 0; i < days; i++) {
    final d = DateTime(today.year, today.month, today.day + i);
    for (final l in loans) {
      if ((bal[l.id]?.total ?? 0) <= 0) continue;
      final due = dueDateFor(d.year, d.month, l.dueDay);
      if (due.day == d.day && due.month == d.month) out[i]++;
    }
  }
  return out;
}

class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const hour = 9;

  /// Replaces all pending reminders with the next week's. Safe to call often.
  /// Never throws: notifications are a convenience, not core data.
  static Future<void> reschedule(AppDatabase db) async {
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (await android?.areNotificationsEnabled() == false) {
        await android?.requestNotificationsPermission();
      }
      await _plugin.cancelAll();
      final loans = await (db.select(
        db.loans,
      )..where((l) => l.status.equals(LoanStatus.active.index))).get();
      final bal = await LendingService(db).allBalances();
      final now = DateTime.now();
      final counts = dueCounts(loans, bal, now);
      for (var i = 0; i < counts.length; i++) {
        if (counts[i] == 0) continue;
        final at = DateTime(now.year, now.month, now.day + i, hour);
        if (!at.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: i,
          title: 'Dues today',
          body:
              '${counts[i]} loan${counts[i] == 1 ? '' : 's'} due. Open the Due sheet.',
          scheduledDate: tz.TZDateTime.from(
            at,
            tz.UTC,
          ), // absolute instant, so no timezone lookup needed
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'dues',
              'Due reminders',
              channelDescription: 'Daily reminder of loans falling due',
              importance: Importance.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {}
  }
}
