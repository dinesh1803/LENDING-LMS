import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';

import 'app_database.dart';
import 'backup.dart';

enum BackupHealth { off, failing, stale, ok }

/// Pure so it can be tested: what should the app tell the user about backups?
BackupHealth backupHealth({
  required bool enabled,
  DateTime? last,
  String? error,
  required DateTime now,
}) {
  if (!enabled) return BackupHealth.off;
  if (error != null) return BackupHealth.failing;
  if (last == null || now.difference(last) > const Duration(days: 3))
    return BackupHealth.stale;
  return BackupHealth.ok;
}

/// Free automatic backup: the user picks a folder once (a Google Drive folder
/// works, Drive shows up in Android's folder picker) and the app writes an
/// encrypted backup there. No Google Cloud project or API key is involved.
/// Drive's own app uploads the file.
class AutoBackup {
  AutoBackup({FlutterSecureStorage? storage})
    : _s = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static const _kFolder = 'lms_auto_folder';
  static const _kPass = 'lms_auto_pass';
  static const _kLast = 'lms_auto_last';
  static const _kErr = 'lms_auto_error';
  static const keep = 7;
  static const minGap = Duration(hours: 20);

  Future<String?> folder() => _s.read(key: _kFolder);
  Future<DateTime?> lastSuccess() async {
    final v = await _s.read(key: _kLast);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<String?> lastError() => _s.read(key: _kErr);

  Future<BackupHealth> health() async => backupHealth(
    enabled: await enabled,
    last: await lastSuccess(),
    error: await lastError(),
    now: DateTime.now(),
  );

  Future<bool> get enabled async =>
      await folder() != null && await _s.read(key: _kPass) != null;

  Future<void> enable({
    required String folderUri,
    required String passphrase,
  }) async {
    await _s.write(key: _kFolder, value: folderUri);
    await _s.write(key: _kPass, value: passphrase);
    await _s.delete(key: _kErr);
  }

  Future<void> disable() async {
    for (final k in [_kFolder, _kPass, _kLast, _kErr]) {
      await _s.delete(key: k);
    }
  }

  /// Opens Android's folder picker. Returns null if cancelled.
  static Future<String?> pickFolder() async => (await SafUtil().pickDirectory(
    writePermission: true,
    persistablePermission: true,
  ))?.uri;

  /// Writes a backup if enabled and the last one is older than [minGap]
  /// (or [force]). Never throws: failures are stored and shown in Settings.
  Future<bool> runIfDue(AppDatabase db, {bool force = false}) async {
    try {
      final folder = await this.folder();
      final pass = await _s.read(key: _kPass);
      if (folder == null || pass == null) return false;
      final last = await lastSuccess();
      if (!force && last != null && DateTime.now().difference(last) < minGap)
        return false;

      final file = await BackupService(db).createBackup(pass);
      final d = DateTime.now();
      final name =
          'lms-backup-${d.year}-${_pad(d.month)}-${_pad(d.day)}.lmsbackup';
      try {
        await SafStream().writeFileBytes(
          folder,
          name,
          'application/octet-stream',
          await file.readAsBytes(),
          overwrite: true,
        );
      } finally {
        if (await file.exists()) await file.delete(); // also when the write fails
      }
      await _prune(folder);
      await _s.write(key: _kLast, value: d.toIso8601String());
      await _s.delete(key: _kErr);
      return true;
    } catch (e) {
      await _s.write(
        key: _kErr,
        value: '${DateTime.now().toIso8601String()} $e',
      );
      return false;
    }
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');

  Future<void> _prune(String folder) async {
    final util = SafUtil();
    final files =
        (await util.list(folder))
            .where(
              (f) =>
                  !f.isDir &&
                  f.name.startsWith('lms-backup-') &&
                  f.name.endsWith('.lmsbackup'),
            )
            .toList()
          ..sort(
            (a, b) => b.name.compareTo(a.name),
          ); // date in the name sorts newest first
    for (final f in files.skip(keep)) {
      await util.delete(f.uri, false);
    }
  }
}
