import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart' show ZipDecoder;
import 'package:drift/drift.dart';
import 'package:excel/excel.dart';

import '../core/finance/day.dart';
import '../core/finance/interest.dart';
import '../core/finance/money.dart';
import 'app_database.dart';
import 'lending.dart';
import 'repositories.dart';
import 'tables.dart';

/// One spreadsheet row, parsed and validated.
class ImportRow {
  ImportRow({
    required this.line,
    required this.name,
    this.mobile,
    this.group,
    this.principal = 0,
    this.pendingInterest = 0,
    this.rateBp = 0,
    this.dueDay = 0,
    this.asOf,
    this.error,
    this.duplicate = false,
  });
  final int line;
  final String name;
  final String? mobile, group;
  final Paise principal, pendingInterest;
  final RateBp rateBp;
  final int dueDay;
  final DateTime? asOf;
  final String? error;
  final bool duplicate;
  bool get ok => error == null && !duplicate;
}

class ImportPreview {
  ImportPreview(this.rows);
  final List<ImportRow> rows;
  List<ImportRow> get good => rows.where((r) => r.ok).toList();
  int get errors => rows.where((r) => r.error != null).length;
  int get duplicates =>
      rows.where((r) => r.duplicate && r.error == null).length;
  Paise get totalPrincipal => good.fold(0, (s, r) => s + r.principal);
  Paise get totalInterest => good.fold(0, (s, r) => s + r.pendingInterest);
}

class ImportResult {
  ImportResult(
    this.batchId,
    this.borrowers,
    this.loans,
    this.principal,
    this.interest,
  );
  final int batchId, borrowers, loans;
  final Paise principal, interest;
}

const importHeaders = [
  'Name',
  'Mobile',
  'Group',
  'Principal',
  'Pending Interest',
  'Rate %',
  'Due Day',
  'Balance Date',
];

class ImportService {
  ImportService(this._db);
  final AppDatabase _db;

  static String _cell(Data? d) =>
      d?.value == null ? '' : d!.value.toString().trim();

  /// Reads the first sheet of an .xlsx into text rows (header row included).
  static const maxFileBytes = 5 * 1024 * 1024;
  static const maxUnzippedBytes = 25 * 1024 * 1024;
  static const maxRows = 20000;

  static List<List<String>> readXlsx(List<int> bytes) {
    if (bytes.length > maxFileBytes) {
      throw const FormatException('File is too large (limit 5 MB)');
    }
    // An .xlsx is a zip. Read only the zip directory (nothing is inflated yet)
    // and refuse the file if its entries claim more than 25 MB once unpacked.
    final entries = ZipDecoder().decodeBytes(bytes, verify: false).files;
    var total = 0;
    for (final f in entries) {
      total += f.size;
      if (total > maxUnzippedBytes) {
        throw const FormatException('File expands too much (limit 25 MB unpacked)');
      }
    }
    final book = Excel.decodeBytes(bytes);
    final sheet = book.tables.values.first;
    // A sanity cap for the preview screen only; the memory guards are above.
    if (sheet.maxRows > maxRows) {
      throw const FormatException('Too many rows (limit 20,000)');
    }
    return [
      for (final r in sheet.rows) [for (final c in r) _cell(c)],
    ];
  }

  /// Pure parsing and validation. Columns are matched by header name, in any order.
  static List<ImportRow> parse(List<List<String>> table, {DateTime? today}) {
    if (table.isEmpty) return [];
    final idx = {
      for (var i = 0; i < table.first.length; i++)
        table.first[i].trim().toLowerCase(): i,
    };
    int? col(String n) => idx[n.toLowerCase()];
    final need = ['Name', 'Principal', 'Rate %', 'Due Day'];
    final missing = need.where((n) => col(n) == null).toList();
    if (missing.isNotEmpty) {
      return [
        ImportRow(
          line: 1,
          name: '(header)',
          error: 'Missing column(s): ${missing.join(', ')}',
        ),
      ];
    }
    String get(List<String> r, String n) {
      final i = col(n);
      return i == null || i >= r.length ? '' : r[i];
    }

    final out = <ImportRow>[];
    final now = today ?? DateTime.now();
    for (var i = 1; i < table.length; i++) {
      final r = table[i];
      if (r.every((c) => c.isEmpty)) continue;
      final name = get(r, 'name').trim();
      String? err;
      Paise principal = 0, interest = 0;
      RateBp rate = 0;
      var due = 0;
      DateTime? asOf;
      try {
        if (name.isEmpty) throw const FormatException('Name is required');
        principal = _money(get(r, 'principal'), 'Principal');
        interest = get(r, 'pending interest').isEmpty
            ? 0
            : _money(get(r, 'pending interest'), 'Pending Interest');
        rate = percentToBp(get(r, 'rate %').replaceAll('%', ''));
        if (rate < 0) throw const FormatException('Rate cannot be negative');
        due = int.tryParse(get(r, 'due day').split('.').first) ?? 0;
        if (due < 1 || due > 31)
          throw const FormatException('Due Day must be 1 to 31');
        if (principal <= 0 && interest <= 0)
          throw const FormatException(
            'Principal or Pending Interest is required',
          );
        final d = get(r, 'balance date');
        asOf = d.isEmpty
            ? DateTime.utc(now.year, now.month, now.day)
            : _date(d);
        if (asOf.isAfter(DateTime.utc(now.year, now.month, now.day)))
          throw const FormatException('Balance Date is in the future');
      } on FormatException catch (e) {
        err = e.message;
      }
      var mobile = get(r, 'mobile').trim().replaceAll(RegExp(r'\.0$'), '');
      final group = get(r, 'group').trim();
      mobile = mobile.replaceAll(RegExp(r'[\s\-+]'), '');
      if (err == null) {
        if (name.length > 100) {
          err = 'Name is too long';
        } else if (group.length > 50) {
          err = 'Group is too long';
        } else if (mobile.isNotEmpty && !RegExp(r'^\d{7,15}$').hasMatch(mobile)) {
          err = 'Mobile must be 7 to 15 digits';
        }
      }
      out.add(
        ImportRow(
          line: i + 1,
          name: name,
          mobile: mobile.isEmpty ? null : mobile,
          group: group.isEmpty ? null : group,
          principal: principal,
          pendingInterest: interest,
          rateBp: rate,
          dueDay: due,
          asOf: asOf,
          error: err,
        ),
      );
    }
    return out;
  }

  static Paise _money(String s, String field) {
    try {
      return rupeesToPaise(s.isEmpty ? '0' : s);
    } on FormatException {
      throw FormatException('$field is not a valid amount');
    }
  }

  static DateTime _date(String s) {
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(s);
    final dmy = RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})$')
        .firstMatch(s);
    final (y, m, d) = iso != null
        ? (int.parse(iso[1]!), int.parse(iso[2]!), int.parse(iso[3]!))
        : dmy != null
        ? (int.parse(dmy[3]!), int.parse(dmy[2]!), int.parse(dmy[1]!))
        : throw const FormatException('Balance Date must be dd-mm-yyyy');
    final dt = DateTime.utc(y, m, d);
    if (dt.month != m)
      throw const FormatException('Balance Date is not a real date');
    return dt;
  }

  /// Marks rows that already exist (same name and mobile) or repeat inside the file.
  Future<ImportPreview> preview(List<List<String>> table) async {
    final rows = parse(table);
    final existing = await _db.select(_db.borrowers).get();
    final seen = {
      for (final b in existing) '${b.name.toLowerCase()}|${b.mobile ?? ''}',
    };
    final out = <ImportRow>[];
    for (final r in rows) {
      final key = '${r.name.toLowerCase()}|${r.mobile ?? ''}';
      final dup = r.error == null && seen.contains(key);
      if (r.error == null) seen.add(key);
      out.add(
        ImportRow(
          line: r.line,
          name: r.name,
          mobile: r.mobile,
          group: r.group,
          principal: r.principal,
          pendingInterest: r.pendingInterest,
          rateBp: r.rateBp,
          dueDay: r.dueDay,
          asOf: r.asOf,
          error: r.error,
          duplicate: dup,
        ),
      );
    }
    return ImportPreview(out);
  }

  /// All-or-nothing: if any row fails the whole batch is rolled back.
  Future<ImportResult> commit(ImportPreview p) async {
    final good = p.good;
    if (good.isEmpty) throw ValidationException('No valid rows to import');
    final batchId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final svc = LendingService(_db);
    final borrowers = BorrowerRepository(_db);
    final groups = GroupRepository(_db);
    return _db.transaction(() async {
      final groupIds = {
        for (final g in await _db.select(_db.borrowerGroups).get())
          g.name.toLowerCase(): g.id,
      };
      final created = <int>[];
      var principal = 0, interest = 0;
      for (final r in good) {
        int? gid;
        if (r.group != null) {
          gid = groupIds[r.group!.toLowerCase()] ??= await groups.create(
            r.group!,
          );
        }
        final bid = await borrowers.create(
          name: r.name,
          mobile: r.mobile,
          groupId: gid,
        );
        created.add(bid);
        await svc.createLoan(
          borrowerId: bid,
          startDate: r.asOf!,
          dueDay: r.dueDay,
          rateBp: r.rateBp,
          method: InterestMethod.fullCycle,
          repaymentMode: RepaymentMode.flexible,
          principalPaise: r.principal,
          openingInterestPaise: r.pendingInterest,
          isOpeningBalance: true,
          batchId: batchId,
        );
        principal += r.principal;
        interest += r.pendingInterest;
      }
      await _db
          .into(_db.auditLogs)
          .insert(
            AuditLogsCompanion.insert(
              entity: 'import',
              entityId: batchId,
              action: 'import',
              detail: Value(
                jsonEncode({
                  'borrowerIds': created,
                  'principal': principal,
                  'interest': interest,
                }),
              ),
              at: DateTime.now(),
            ),
          );
      return ImportResult(
        batchId,
        created.length,
        created.length,
        principal,
        interest,
      );
    });
  }

  /// Undoes a batch without deleting anything: opening entries are reversed,
  /// the loans closed and the borrowers it created archived.
  Future<void> rollback(int batchId) async {
    await _db.transaction(() async {
      final log =
          await (_db.select(_db.auditLogs)..where(
                (a) =>
                    a.entity.equals('import') &
                    a.entityId.equals(batchId) &
                    a.action.equals('import'),
              ))
              .getSingleOrNull();
      if (log == null) throw ValidationException('Import batch not found');
      final done =
          await (_db.select(_db.auditLogs)..where(
                (a) =>
                    a.entity.equals('import') &
                    a.entityId.equals(batchId) &
                    a.action.equals('rollback'),
              ))
              .get();
      if (done.isNotEmpty)
        throw ValidationException('This import was already rolled back');
      final entries = await (_db.select(
        _db.ledgerEntries,
      )..where((e) => e.batchId.equals(batchId))).get();
      final loanIds = entries.map((e) => e.loanId).toSet();
      for (final e in entries) {
        await _db
            .into(_db.ledgerEntries)
            .insert(
              LedgerEntriesCompanion.insert(
                loanId: e.loanId,
                type: 7,
                amountPaise: e.amountPaise,
                effectiveDay: e.effectiveDay,
                reversesId: Value(e.id),
                batchId: Value(batchId),
                note: const Value('Import rolled back'),
                createdAt: DateTime.now(),
              ),
            );
      }
      for (final id in loanIds) {
        await (_db.update(_db.loans)..where((l) => l.id.equals(id))).write(
          LoansCompanion(
            status: Value(LoanStatus.closed.index),
            closedDay: Value(todayNum()),
          ),
        );
      }
      final ids = (jsonDecode(log.detail ?? '{}')['borrowerIds'] as List)
          .cast<int>();
      for (final id in ids) {
        await (_db.update(_db.borrowers)..where((b) => b.id.equals(id))).write(
          BorrowersCompanion(status: Value(BorrowerStatus.archived)),
        );
      }
      await _db
          .into(_db.auditLogs)
          .insert(
            AuditLogsCompanion.insert(
              entity: 'import',
              entityId: batchId,
              action: 'rollback',
              at: DateTime.now(),
            ),
          );
    });
  }

  /// A blank template with the expected headers and one example row.
  static List<int> templateBytes() {
    final book = Excel.createExcel();
    final sheet = book[book.getDefaultSheet()!];
    sheet.appendRow([for (final h in importHeaders) TextCellValue(h)]);
    sheet.appendRow([
      TextCellValue('Ravi Kumar'),
      TextCellValue('9876543210'),
      TextCellValue('Village 1'),
      TextCellValue('50000'),
      TextCellValue('1200'),
      TextCellValue('2'),
      TextCellValue('5'),
      TextCellValue('21-11-2026'),
    ]);
    return book.encode()!;
  }

  static Future<File> writeTemplate(String path) async =>
      File(path).writeAsBytes(templateBytes());
}
