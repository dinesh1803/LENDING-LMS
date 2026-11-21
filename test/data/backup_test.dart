import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/backup.dart';
import 'package:lms_app/data/db_open.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const key = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

  test('envelope round-trips, rejects wrong passphrase and tampering', () async {
    final data = Uint8List.fromList(List.generate(5000, (i) => i % 251));
    final enc = await BackupCodec.encrypt('correct horse', key, data, iters: 1000);
    final dec = await BackupCodec.decrypt('correct horse', enc, iters: 1000);
    expect(dec.hexKey, key);
    expect(dec.db, data);
    expect(() => BackupCodec.decrypt('wrong pass 1', enc, iters: 1000), throwsA(isA<BackupException>()));
    final bad = Uint8List.fromList(enc)..[100] ^= 1;
    expect(() => BackupCodec.decrypt('correct horse', bad, iters: 1000), throwsA(isA<BackupException>()));
    expect(() => BackupCodec.decrypt('correct horse', Uint8List(10)), throwsA(isA<BackupException>()));
    expect(() => BackupCodec.encrypt('short', key, data), throwsA(isA<BackupException>()));
  });

  test('real database backup restores with identical balances', () async {
    final dir = await Directory.systemTemp.createTemp('lms_bk');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/lms.db');
    final db = AppDatabase(encryptedExecutor(file, key));
    final svc = LendingService(db);
    final b = await BorrowerRepository(db).create(name: 'Backup Person');
    final loan = await svc.createLoan(
        borrowerId: b,
        startDate: DateTime.utc(2026, 1, 5),
        dueDay: 5,
        rateBp: 200,
        method: InterestMethod.fullCycle,
        repaymentMode: RepaymentMode.flexible,
        principalPaise: 123456_00,
        openingInterestPaise: 789_00);
    await svc.accrueAll();
    final before = await svc.balanceOf(loan);

    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final enc = await BackupCodec.encrypt('my passphrase', key, await file.readAsBytes(), iters: 1000);
    await db.close();

    // "New phone": different directory, only the backup file and passphrase.
    final dec = await BackupCodec.decrypt('my passphrase', enc, iters: 1000);
    final restored = File('${dir.path}/restored.db')..writeAsBytesSync(dec.db);
    final db2 = AppDatabase(encryptedExecutor(restored, dec.hexKey));
    final after = await LendingService(db2).balanceOf(loan);
    expect(after.principal, before.principal);
    expect(after.interest, before.interest);
    expect((await BorrowerRepository(db2).byId(b))!.name, 'Backup Person');
    await db2.close();
  });
}
