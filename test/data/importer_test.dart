import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/importer.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

const h = ['Name', 'Mobile', 'Group', 'Principal', 'Pending Interest', 'Rate %', 'Due Day', 'Balance Date'];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('parse validates rows and reports line numbers', () {
    final rows = ImportService.parse([
      h,
      ['Ravi', '9876543210', 'G1', '50000', '1200', '2', '5', '01-11-2026'],
      ['', '1', '', '100', '', '2', '5', ''],
      ['Sita', '', '', 'abc', '', '2', '5', ''],
      ['Meena', '', '', '1000', '', '2', '40', ''],
      ['Future', '', '', '1000', '', '2', '5', '01-01-2999'],
      ['', '', '', '', '', '', '', ''],
    ]);
    expect(rows.length, 5);
    expect(rows[0].ok, isTrue);
    expect(rows[0].principal, 5000000);
    expect(rows[0].pendingInterest, 120000);
    expect(rows.skip(1).every((r) => r.error != null), isTrue);
    expect(rows[1].line, 3);
  });

  test('missing header column is one clear error', () {
    final rows = ImportService.parse([['Name', 'Principal'], ['A', '1']]);
    expect(rows.single.error, contains('Rate %'));
  });

  test('commit creates data atomically, flags duplicates, then rolls back', () async {
    await BorrowerRepository(db).create(name: 'Ravi', mobile: '9876543210');
    final svc = ImportService(db);
    final p = await svc.preview([
      h,
      ['Ravi', '9876543210', 'G1', '1000', '', '2', '5', '01-11-2026'],
      ['Sita', '9000000001', 'G1', '50000', '1200', '2', '5', '01-11-2026'],
      ['Sita', '9000000001', 'G1', '50000', '0', '2', '5', '01-11-2026'],
      ['Bad', '', '', 'x', '', '2', '5', ''],
    ]);
    expect(p.duplicates, 2);
    expect(p.errors, 1);
    expect(p.good.length, 1);

    final r = await svc.commit(p);
    expect(r.borrowers, 1);
    expect(r.principal, 5000000);
    expect((await db.select(db.borrowerGroups).get()).length, 1);

    final lending = LendingService(db);
    var bal = await lending.allBalances();
    expect(bal.values.fold<int>(0, (s, b) => s + b.principal), 5000000);
    expect(bal.values.fold<int>(0, (s, b) => s + b.interest), 120000);

    await svc.rollback(r.batchId);
    bal = await lending.allBalances();
    expect(bal.values.fold<int>(0, (s, b) => s + b.total), 0);
    expect((await db.select(db.ledgerEntries).get()).length, 4); // nothing deleted
    final created = await (db.select(db.borrowers)..where((b) => b.name.equals('Sita'))).getSingle();
    expect(created.status, BorrowerStatus.archived);
    expect(() => svc.rollback(r.batchId), throwsA(isA<ValidationException>()));
  });
}
