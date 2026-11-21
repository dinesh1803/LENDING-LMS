import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'backup.dart';

/// Generates and keeps the 256-bit database key in the Android Keystore
/// (via EncryptedSharedPreferences in flutter_secure_storage).
///
/// NOTE: this key does not leave the device. Cloud backups are encrypted with
/// a separate user passphrase so they can be restored on a new phone.
class DbKeyStore {
  DbKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _keyName = 'lms_db_key_v1';

  Future<String> getOrCreateHexKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null) return existing;
    final rnd = Random.secure();
    final hex = List.generate(32, (_) => rnd.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    await _storage.write(key: _keyName, value: hex);
    return hex;
  }
}

/// Opens (creating if needed) the encrypted database file.
QueryExecutor encryptedExecutor(File file, String hexKey) {
  return NativeDatabase.createInBackground(
    file,
    setup: (raw) {
      // Raw 256-bit key; must be the first statement on the connection.
      raw.execute("PRAGMA key = \"x'$hexKey'\"");
    },
  );
}

Future<AppDatabase> openAppDatabase() async {
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, 'lms.db'));
  await BackupService.applyPendingRestore(dir, const FlutterSecureStorage());
  final key = await DbKeyStore().getOrCreateHexKey();
  return AppDatabase(encryptedExecutor(file, key));
}
