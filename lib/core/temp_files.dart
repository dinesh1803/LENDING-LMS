import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Encrypted backups: long enough for a queued / offline upload to read them.
const backupKeep = Duration(hours: 24);
/// Plaintext reports and receipts: shortest that still lets a share finish.
const reportKeep = Duration(minutes: 30);

/// Deletes shared reports, receipts, backups and picker copies left in the
/// cache. Run at start-up and every time the app comes back to the front:
/// deleting right after share() could pull the file from under the receiving
/// app, so only files older than their retention go.
/// [coldStart] is true only from main(): then nothing can be waiting on a
/// picked file, so the picker cache is cleared too. On resume the picker's own
/// folder is left alone, because a Restore or Import may still be waiting on it.
Future<void> sweepSensitiveTemp({bool coldStart = false}) async {
  try {
    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    final pickerDir = p.join(dir.path, 'file_picker');
    // The cache root plus share_plus/, where the copy given to other apps lives.
    final roots = [dir, Directory(p.join(dir.path, 'share_plus'))];
    for (final root in roots) {
      if (!await root.exists()) continue;
      await for (final e in root.list(recursive: true)) {
        if (e is! File) continue;
        if (!coldStart && p.isWithin(pickerDir, e.path)) continue;
        final n = p.basename(e.path).toLowerCase();
        final Duration keep;
        if (n.endsWith('.lmsbackup')) {
          keep = backupKeep;
        } else if (const ['.pdf', '.xlsx', '.jpg', '.jpeg', '.png', '.webp'].any(n.endsWith)) {
          keep = reportKeep;
        } else {
          continue;
        }
        if ((await e.stat()).modified.isBefore(now.subtract(keep))) {
          await e.delete();
        }
      }
    }
    if (coldStart) await FilePicker.clearTemporaryFiles();
  } catch (_) {}
}
