import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/db_open.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late BorrowerRepository borrowers;
  late GroupRepository groups;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    borrowers = BorrowerRepository(db);
    groups = GroupRepository(db);
  });
  tearDown(() => db.close());

  test('borrower ids are stable and never reused', () async {
    final a = await borrowers.create(name: 'Ravi');
    final b = await borrowers.create(name: 'Kumar');
    await db.customStatement('DELETE FROM borrowers WHERE id = $b');
    final c = await borrowers.create(name: 'Meena');
    expect(c, greaterThan(b)); // AUTOINCREMENT: id $b is not handed out again
    expect(borrowerCode(a), 'B-0001');
  });

  test('search by name, mobile and borrower id', () async {
    await borrowers.create(name: 'Ravi Kumar', mobile: '9876543210');
    await borrowers.create(name: 'Sita', mobile: '9876543211');
    Future<List<String>> find(String q) async => (await borrowers.watch(query: q).first)
        .map((r) => r.borrower.name)
        .toList();
    expect(await find('ravi'), ['Ravi Kumar']);
    expect(await find('43211'), ['Sita']);
    expect(await find('B-0002'), ['Sita']);
    expect(await find('B2'), ['Sita']); // code without dash
    expect(await find('%'), hasLength(2)); // wildcards are stripped, not special
  });

  test('group filter, ungrouped, counts and reassignment', () async {
    final g = await groups.create('Group A');
    final r = await borrowers.create(name: 'Ravi', groupId: g);
    await borrowers.create(name: 'Kumar');
    expect((await borrowers.watch(group: GroupFilter.group(g)).first).length, 1);
    expect((await borrowers.watch(group: const GroupFilter.ungrouped()).first).single.borrower.name, 'Kumar');
    expect((await groups.watchSummaries().first).single.borrowerCount, 1);
    expect(await groups.watchUngroupedCount().first, 1);
    await borrowers.moveToGroup(r, null);
    expect((await groups.watchSummaries().first).single.borrowerCount, 0);
    expect(await groups.watchUngroupedCount().first, 2);
  });

  test('archive hides borrower from active list but keeps the row', () async {
    final id = await borrowers.create(name: 'Ravi');
    await borrowers.setStatus(id, BorrowerStatus.archived);
    expect(await borrowers.watch().first, isEmpty);
    expect(await borrowers.watch(status: BorrowerStatus.archived).first, hasLength(1));
    expect(await borrowers.byId(id), isNotNull);
  });

  test('validation: name, mobile, duplicate group names', () async {
    expect(() => borrowers.create(name: '  '), throwsA(isA<ValidationException>()));
    expect(() => borrowers.create(name: 'A', mobile: 'abc'), throwsA(isA<ValidationException>()));
    await groups.create('Village 1');
    expect(() => groups.create('village 1'), throwsA(isA<ValidationException>()));
  });

  test('every change writes an audit record', () async {
    final id = await borrowers.create(name: 'Ravi');
    await borrowers.update(id, name: 'Ravi K');
    await borrowers.setStatus(id, BorrowerStatus.archived);
    final logs = await db.select(db.auditLogs).get();
    expect(logs.map((l) => l.action), ['create', 'update', 'archive']);
  });

  test('database file is encrypted at rest', () async {
    final dir = await Directory.systemTemp.createTemp('lms_enc');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/enc.db');
    const key = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';
    final enc = AppDatabase(encryptedExecutor(file, key));
    await BorrowerRepository(enc).create(name: 'SecretBorrowerName');
    await enc.close();

    final bytes = await file.readAsBytes();
    expect(String.fromCharCodes(bytes).contains('SecretBorrowerName'), isFalse);
    expect(String.fromCharCodes(bytes.take(15)), isNot('SQLite format 3'));

    // Reopens with the right key...
    final again = AppDatabase(encryptedExecutor(file, key));
    expect((await BorrowerRepository(again).watch().first).single.borrower.name,
        'SecretBorrowerName');
    await again.close();

    // ...and fails with a wrong key.
    const wrong = 'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';
    final bad = AppDatabase(encryptedExecutor(file, wrong));
    await expectLater(BorrowerRepository(bad).watch().first, throwsA(anything));
    await bad.close().catchError((_) {});
  });
}
