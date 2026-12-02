import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/importer.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/repositories.dart';
import 'package:lms_app/data/tables.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('zip claiming a huge unpacked size is refused before inflating', () {
    final a = Archive()
      ..addFile(ArchiveFile('x.xml', 50 * 1024 * 1024, Uint8List(50 * 1024 * 1024)));
    final bytes = ZipEncoder().encode(a)!; // compresses to a few KB
    expect(bytes.length, lessThan(5 * 1024 * 1024));
    expect(() => ImportService.readXlsx(bytes), throwsFormatException);
    expect(utf8.encode('x'), isNotEmpty);
  });

  Future<(LendingService, int)> mk(int principal) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = LendingService(db);
    final b = await BorrowerRepository(db).create(name: 'Ravi');
    final id = await svc.createLoan(
      borrowerId: b,
      startDate: DateTime.utc(2026, 1, 5),
      dueDay: 5,
      rateBp: 200,
      method: InterestMethod.fullCycle,
      repaymentMode: RepaymentMode.fixedMonthly,
      monthlyPrincipalPaise: 10000_00,
      principalPaise: principal,
    );
    return (svc, id);
  }

  test('collected instalment is not listed again; past month is exact', () async {
    final (svc, id) = await mk(100000_00);
    await svc.accrueAll(asOf: DateTime.utc(2026, 3, 6));
    var row = (await svc.dueSheet(2026, 3)).firstWhere((r) => r.loanId == id);
    expect(row.principalDue, 10000_00);
    final interest = (await svc.balanceOf(id)).interest;
    await svc.collect(
        loanId: id, date: DateTime.utc(2026, 3, 6), interestPaise: interest, principalPaise: 10000_00);
    var after = (await svc.dueSheet(2026, 3)).where((r) => r.loanId == id);
    expect(after.isEmpty || after.first.principalDue == 0, isTrue);
    // a later repayment (April) must not shrink what March showed as due
    await svc.collect(
        loanId: id, date: DateTime.utc(2026, 4, 6), interestPaise: 0, principalPaise: 80000_00);
    final mar = (await svc.dueSheet(2026, 3)).where((r) => r.loanId == id);
    expect(mar.isEmpty || mar.first.principalDue == 0, isTrue);
  });

  test('partial payment below the instalment keeps the rest due', () async {
    final (svc, id) = await mk(5000_00);
    await svc.accrueAll(asOf: DateTime.utc(2026, 3, 6));
    var row = (await svc.dueSheet(2026, 3)).firstWhere((r) => r.loanId == id);
    expect(row.principalDue, 5000_00);
    await svc.collect(
        loanId: id, date: DateTime.utc(2026, 3, 6), interestPaise: 0, principalPaise: 3000_00);
    row = (await svc.dueSheet(2026, 3)).firstWhere((r) => r.loanId == id);
    expect(row.principalDue, 2000_00);
  });
}
