import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/auto_backup.dart';

void main() {
  final now = DateTime(2026, 11, 21);
  test('backup health', () {
    expect(backupHealth(enabled: false, now: now), BackupHealth.off);
    expect(backupHealth(enabled: true, last: now, error: 'x', now: now), BackupHealth.failing);
    expect(backupHealth(enabled: true, now: now), BackupHealth.stale);
    expect(backupHealth(enabled: true, last: now.subtract(const Duration(days: 4)), now: now), BackupHealth.stale);
    expect(backupHealth(enabled: true, last: now.subtract(const Duration(hours: 5)), now: now), BackupHealth.ok);
  });
}
