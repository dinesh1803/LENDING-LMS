import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions, BooleanExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/backup.dart';
import 'package:lms_app/data/db_open.dart';
import 'package:lms_app/data/repositories.dart';

Uint8List _bytes(int n, [int seed = 7]) =>
    Uint8List.fromList(List.generate(n, (i) => (i * seed) % 251));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late BorrowerFileRepository files;
  late int b;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    files = BorrowerFileRepository(db);
    b = await BorrowerRepository(db).create(name: 'Ravi');
  });
  tearDown(() => db.close());

  test('photo: set replaces the old one, remove clears it', () async {
    expect(await files.watchPhoto(b).first, isNull);
    await files.setPhoto(b, _bytes(100, 1));
    await files.setPhoto(b, _bytes(120, 2));
    expect(await files.watchPhoto(b).first, _bytes(120, 2));
    final rows = await (db.select(db.borrowerFiles)
          ..where((f) => f.borrowerId.equals(b) & f.kind.equals(0)))
        .get();
    expect(rows, hasLength(1));
    await files.removePhoto(b);
    expect(await files.watchPhoto(b).first, isNull);
    expect(() => files.setPhoto(b, Uint8List(0)), throwsA(isA<ValidationException>()));
    expect(() => files.setPhoto(b, _bytes(BorrowerFileRepository.maxPhotoBytes + 1)),
        throwsA(isA<ValidationException>()));
  });

  test('documents: add, list without bytes, read, rename, delete', () async {
    final id = await files.addDoc(b, name: ' Aadhaar ', mime: 'image/png', bytes: _bytes(500));
    await files.addDoc(b, name: 'Agreement', mime: 'application/pdf', bytes: _bytes(900));
    final list = await files.watchDocs(b).first;
    expect(list.map((d) => d.name).toSet(), {'Aadhaar', 'Agreement'});
    final a = list.firstWhere((d) => d.id == id);
    expect(a.size, 500);
    expect(a.isImage, isTrue);
    expect(await files.docBytes(id), _bytes(500));
    await files.renameDoc(id, 'Aadhaar front');
    expect((await files.watchDocs(b).first).any((d) => d.name == 'Aadhaar front'), isTrue);
    await files.deleteDoc(id);
    expect(await files.docBytes(id), isNull);
    expect(await files.watchDocs(b).first, hasLength(1));
    // a photo is never listed or served as a document
    await files.setPhoto(b, _bytes(50));
    expect(await files.watchDocs(b).first, hasLength(1));
  });

  test('document validation and limits', () async {
    expect(() => files.addDoc(b, name: '  ', bytes: _bytes(10)), throwsA(isA<ValidationException>()));
    expect(() => files.addDoc(b, name: 'x', bytes: Uint8List(0)), throwsA(isA<ValidationException>()));
    expect(() => files.addDoc(b, name: 'x' * 121, bytes: _bytes(10)), throwsA(isA<ValidationException>()));
    expect(() => files.addDoc(b, name: 'big', bytes: _bytes(BorrowerFileRepository.maxDocBytes + 1)),
        throwsA(isA<ValidationException>()));
    expect(() => files.renameDoc(1, ' '), throwsA(isA<ValidationException>()));
    for (var i = 0; i < BorrowerFileRepository.maxDocsPerBorrower; i++) {
      await files.addDoc(b, name: 'd$i', bytes: _bytes(10));
    }
    expect(() => files.addDoc(b, name: 'over', bytes: _bytes(10)), throwsA(isA<ValidationException>()));
  });

  test('changes are audited', () async {
    await files.setPhoto(b, _bytes(10));
    final id = await files.addDoc(b, name: 'D', bytes: _bytes(10));
    await files.deleteDoc(id);
    await files.removePhoto(b);
    final acts = (await db.select(db.auditLogs).get()).map((l) => l.action);
    expect(acts, containsAll(['photo_set', 'doc_added', 'doc_deleted', 'photo_removed']));
  });

  test('photo and documents survive an encrypted backup round trip, and v2 upgrades to v3', () async {
    const key = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';
    final dir = await Directory.systemTemp.createTemp('lms_files');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/lms.db');
    final enc0 = AppDatabase(encryptedExecutor(file, key));
    final id = await BorrowerRepository(enc0).create(name: 'Photo Person');
    final repo = BorrowerFileRepository(enc0);
    await repo.setPhoto(id, _bytes(3000, 3));
    final doc = await repo.addDoc(id, name: 'ID', mime: 'application/pdf', bytes: _bytes(20000, 5));
    await enc0.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    final backup = await BackupCodec.encrypt('my passphrase', key, await file.readAsBytes(), iters: 1000);
    await enc0.close();

    final dec = await BackupCodec.decrypt('my passphrase', backup, iters: 1000);
    final restored = File('${dir.path}/restored.db')..writeAsBytesSync(dec.db);
    final db2 = AppDatabase(encryptedExecutor(restored, dec.hexKey));
    final r2 = BorrowerFileRepository(db2);
    expect(await r2.watchPhoto(id).first, _bytes(3000, 3));
    expect(await r2.docBytes(doc), _bytes(20000, 5));

    // Simulate an app-v2 database: no borrower_files table, user_version 2.
    await db2.customStatement('DROP TABLE borrower_files');
    await db2.customStatement('PRAGMA user_version = 2');
    await db2.close();
    final db3 = AppDatabase(encryptedExecutor(restored, dec.hexKey));
    final n = await db3.customSelect(
        "SELECT name FROM sqlite_master WHERE name IN ('borrower_files','idx_bfiles_borrower')").get();
    expect(n, hasLength(2));
    expect((await db3.select(db3.borrowers).get()).single.name, 'Photo Person');
    await BorrowerFileRepository(db3).setPhoto(id, _bytes(10));
    await db3.close();
  });
}
