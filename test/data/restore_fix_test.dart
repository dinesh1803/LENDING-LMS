import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/money.dart';
import 'package:lms_app/data/backup.dart';
import 'package:lms_app/data/importer.dart';

class _Mem implements FlutterSecureStorage {
  final m = <String, String>{};
  @override
  Future<String?> read({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async => m[key];
  @override
  Future<void> write({required String key, required String? value, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async {
    if (value == null) { m.remove(key); } else { m[key] = value; }
  }
  @override
  Future<void> delete({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async => m.remove(key);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final oldK = 'a' * 64, newK = 'b' * 64;

  test('restore swap keeps WAL in the safety copy and is crash re-entrant', () async {
    final d = await Directory.systemTemp.createTemp('lms_rs');
    addTearDown(() => d.delete(recursive: true));
    File('${d.path}/lms.db').writeAsStringSync('OLD');
    File('${d.path}/lms.db-wal').writeAsStringSync('OLDWAL');
    File('${d.path}/lms.db.restore').writeAsStringSync('NEW');
    final st = _Mem()..m['lms_db_key_v1'] = oldK..m[BackupService.pendingKeyName] = newK;
    expect(await BackupService.applyPendingRestore(d, st), isTrue);
    expect(File('${d.path}/lms.db').readAsStringSync(), 'NEW');
    expect(File('${d.path}/lms.db.before-restore').readAsStringSync(), 'OLD');
    expect(File('${d.path}/lms.db.before-restore-wal').readAsStringSync(), 'OLDWAL');
    expect(st.m['lms_db_key_v1'], newK);
    expect(st.m['lms_db_key_v1.before-restore'], oldK);
    expect(st.m.containsKey(BackupService.pendingKeyName), isFalse);
    expect(await BackupService.applyPendingRestore(d, st), isFalse);

    // second restore, live DB has no WAL: the old safety WAL must not survive
    File('${d.path}/lms.db.restore').writeAsStringSync('NEWER');
    st.m[BackupService.pendingKeyName] = oldK;
    expect(await BackupService.applyPendingRestore(d, st), isTrue);
    expect(File('${d.path}/lms.db.before-restore').readAsStringSync(), 'NEW');
    expect(File('${d.path}/lms.db.before-restore-wal').existsSync(), isFalse);
    File('${d.path}/lms.db').writeAsStringSync('NEW');
    st.m['lms_db_key_v1'] = newK;

    // crash after staged.rename but before the key write: flag set, no staged file
    File('${d.path}/lms.db').writeAsStringSync('NEW2');
    final st2 = _Mem()
      ..m['lms_db_key_v1'] = oldK
      ..m[BackupService.pendingKeyName] = newK
      ..m[BackupService.swappingFlag] = '1';
    expect(await BackupService.applyPendingRestore(d, st2), isTrue);
    expect(st2.m['lms_db_key_v1'], newK);
    expect(File('${d.path}/lms.db').readAsStringSync(), 'NEW2');
  });

  test('crash between the live rename and the staged rename keeps the old WAL', () async {
    final d = await Directory.systemTemp.createTemp('lms_rs2');
    addTearDown(() => d.delete(recursive: true));
    // state after: live.rename(safe) and WAL rename done, staged.rename not yet
    File('${d.path}/lms.db.before-restore').writeAsStringSync('OLD');
    File('${d.path}/lms.db.before-restore-wal').writeAsStringSync('OLDWAL');
    File('${d.path}/lms.db.restore').writeAsStringSync('NEW');
    final st = _Mem()
      ..m['lms_db_key_v1'] = oldK
      ..m[BackupService.pendingKeyName] = newK
      ..m[BackupService.swappingFlag] = '1';
    expect(await BackupService.applyPendingRestore(d, st), isTrue);
    expect(File('${d.path}/lms.db').readAsStringSync(), 'NEW');
    expect(File('${d.path}/lms.db.before-restore-wal').readAsStringSync(), 'OLDWAL');
    expect(st.m['lms_db_key_v1'], newK);
  });

  test('a stale pending key with no staged file and no swap flag changes nothing', () async {
    final d = await Directory.systemTemp.createTemp('lms_rs3');
    addTearDown(() => d.delete(recursive: true));
    File('${d.path}/lms.db').writeAsStringSync('LIVE');
    final st = _Mem()
      ..m['lms_db_key_v1'] = oldK
      ..m[BackupService.pendingKeyName] = newK;
    expect(await BackupService.applyPendingRestore(d, st), isFalse);
    expect(st.m['lms_db_key_v1'], oldK);
    expect(File('${d.path}/lms.db').readAsStringSync(), 'LIVE');
  });

  test('backup with a non-hex key block is rejected', () async {
    final enc = await BackupCodec.encrypt('correct horse', "x'; PRAGMA rekey='1'; --" + 'a' * 40, Uint8List(10), iters: 1000);
    expect(() => BackupCodec.decrypt('correct horse', enc, iters: 1000), throwsA(isA<BackupException>()));
  });

  test('huge amount is refused instead of wrapping negative', () {
    expect(() => rupeesToPaise('99999999999999999'), throwsFormatException);
    expect(rupeesToPaise('99999999999'), 9999999999900);
  });

  test('import: early-morning today is allowed, mobile normalised, bad mobile is a row error', () {
    final t = [
      ['Name', 'Principal', 'Rate %', 'Due Day', 'Mobile'],
      ['A', '1000', '2', '5', '98765 43210'],
      ['B', '1000', '2', '5', 'abc'],
    ];
    // 01:00 local on 2026-11-22 (UTC+5:30 would be 19:30Z on the 21st)
    final r = ImportService.parse(t, today: DateTime(2026, 11, 22, 1));
    expect(r[0].error, isNull);
    expect(r[0].mobile, '9876543210');
    expect(r[1].error, isNotNull);
  });
}
