import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'db_open.dart';

class BackupException implements Exception {
  BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Passphrase-encrypted backup envelope.
///
/// Layout: "LMSB1" | salt(16) | nonce(12) | AES-256-GCM(ciphertext + 16-byte tag)
/// Plaintext: 64 ASCII hex chars (the database key) + the database file bytes.
/// The database file is already encrypted with that key; wrapping the key in
/// the envelope lets a backup be restored on a new phone with only the
/// passphrase. A wrong passphrase or any tampering fails authentication.
class BackupCodec {
  static const _magic = [0x4C, 0x4D, 0x53, 0x42, 0x31]; // LMSB1
  static const iterations = 200000;
  static final _aes = AesGcm.with256bits();
  static final hexKeyPattern = RegExp(r'^[0-9a-f]{64}$');

  static Future<SecretKey> _derive(String pass, List<int> salt, int iters) =>
      Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iters,
        bits: 256,
      ).deriveKey(secretKey: SecretKey(utf8.encode(pass)), nonce: salt);

  static Future<Uint8List> encrypt(
    String passphrase,
    String hexKey,
    Uint8List db, {
    int iters = iterations,
  }) async {
    if (passphrase.length < 8)
      throw BackupException('Passphrase must be at least 8 characters');
    final salt = (() {
      final r = Random.secure();
      return List<int>.generate(16, (_) => r.nextInt(256));
    })();
    final nonce = _aes.newNonce();
    final key = await _derive(passphrase, salt, iters);
    final plain = Uint8List.fromList([...ascii.encode(hexKey), ...db]);
    final box = await _aes.encrypt(
      plain,
      secretKey: key,
      nonce: nonce,
      aad: _magic,
    );
    return Uint8List.fromList([
      ..._magic,
      ...salt,
      ...nonce,
      ...box.cipherText,
      ...box.mac.bytes,
    ]);
  }

  static Future<({String hexKey, Uint8List db})> decrypt(
    String passphrase,
    Uint8List data, {
    int iters = iterations,
  }) async {
    if (data.length < 5 + 16 + 12 + 16 + 64 ||
        !_eq(data.sublist(0, 5), _magic)) {
      throw BackupException('This is not an LMS backup file');
    }
    final salt = data.sublist(5, 21);
    final nonce = data.sublist(21, 33);
    final cipher = data.sublist(33, data.length - 16);
    final mac = data.sublist(data.length - 16);
    final key = await _derive(passphrase, salt, iters);
    try {
      final plain = await _aes.decrypt(
        SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
        secretKey: key,
        aad: _magic,
      );
      final hexKey = String.fromCharCodes(plain.sublist(0, 64));
      if (!hexKeyPattern.hasMatch(hexKey)) {
        throw BackupException('The backup is damaged (bad key block)');
      }
      return (hexKey: hexKey, db: Uint8List.fromList(plain.sublist(64)));
    } on SecretBoxAuthenticationError {
      throw BackupException('Wrong passphrase, or the file is damaged');
    }
  }

  static bool _eq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class BackupService {
  BackupService(this._db, {FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final AppDatabase _db;
  final FlutterSecureStorage _storage;
  static const pendingKeyName = 'lms_pending_restore_key';

  /// Writes an encrypted backup into the app's cache folder and returns it.
  Future<File> createBackup(
    String passphrase, {
    File? dbFile,
    String? hexKey,
  }) async {
    // Fold the WAL into the main file so the copy is complete and consistent.
    await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final src =
        dbFile ??
        File(p.join((await getApplicationSupportDirectory()).path, 'lms.db'));
    final key = hexKey ?? await DbKeyStore().getOrCreateHexKey();
    final bytes = await encryptFromFile(passphrase, key, src);
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp(r'[:.]'), '-')
        .substring(0, 19);
    final out = File(p.join(dir.path, 'lms-backup-$stamp.lmsbackup'));
    await out.writeAsBytes(bytes, flush: true);
    return out;
  }

  static Future<Uint8List> encryptFromFile(
    String pass,
    String hexKey,
    File src,
  ) async => BackupCodec.encrypt(pass, hexKey, await src.readAsBytes());

  /// Decrypts, verifies the database opens and has the expected tables, then
  /// stages it. The swap happens on the next app start ([applyPendingRestore]),
  /// because the live database cannot be replaced while it is open.
  static const swappingFlag = 'lms_restore_swapping';

  Future<int> stageRestore(String passphrase, File backup) async {
    final r = await BackupCodec.decrypt(passphrase, await backup.readAsBytes());
    final dir = await getApplicationSupportDirectory();
    final staged = File(p.join(dir.path, 'lms.db.restore'));
    // Nothing from an earlier attempt may outlive the file it belonged to.
    await _storage.delete(key: pendingKeyName);
    await _storage.delete(key: swappingFlag);
    await staged.writeAsBytes(r.db, flush: true);
    try {
      final check = AppDatabase(encryptedExecutor(staged, r.hexKey));
      final n = await check
          .customSelect('SELECT COUNT(*) AS c FROM borrowers')
          .getSingle();
      final count = n.read<int>('c');
      await check.close();
      await _storage.write(key: pendingKeyName, value: r.hexKey);
      return count;
    } catch (_) {
      if (await staged.exists()) await staged.delete();
      throw BackupException(
        'The backup decrypted but its database is not readable',
      );
    }
  }

  /// Call before opening the database. Keeps the previous database and its
  /// WAL/SHM as `lms.db.before-restore*`. Re-runnable after a crash at any step.
  static Future<bool> applyPendingRestore(
    Directory dir,
    FlutterSecureStorage storage, {
    String keyName = 'lms_db_key_v1',
  }) async {
    final pendingKey = await storage.read(key: pendingKeyName);
    if (pendingKey == null || !BackupCodec.hexKeyPattern.hasMatch(pendingKey)) {
      return false;
    }
    final staged = File(p.join(dir.path, 'lms.db.restore'));
    final swapping = await storage.read(key: swappingFlag) != null;
    final hasStaged = await staged.exists();
    if (!hasStaged && !swapping) return false; // stale key: never touch the live key
    final live = File(p.join(dir.path, 'lms.db'));
    final safe = p.join(dir.path, 'lms.db.before-restore');
    if (hasStaged) {
      await storage.write(key: swappingFlag, value: '1');
      if (await live.exists()) {
        // First pass only: the live DB is still in place, so any safety-copy WAL/SHM
        // belongs to an OLDER restore and goes. On a re-run after a crash the live
        // DB is already moved, this block is skipped, and the moved WAL is kept.
        for (final ext in ['-wal', '-shm']) {
          final f = File('$safe$ext');
          if (await f.exists()) await f.delete();
        }
        final oldKey = await storage.read(key: keyName);
        if (oldKey != null) {
          await storage.write(key: '$keyName.before-restore', value: oldKey);
        }
        await live.rename(safe);
      }
      // Runs on every pass: moves whatever WAL/SHM the old DB still has.
      for (final ext in ['-wal', '-shm']) {
        final f = File('${live.path}$ext');
        if (await f.exists()) await f.rename('$safe$ext');
      }
      await staged.rename(live.path);
    }
    // Reached without a staged file only after a crash past the rename.
    await storage.write(key: keyName, value: pendingKey);
    await storage.delete(key: pendingKeyName);
    await storage.delete(key: swappingFlag);
    return true;
  }
}
