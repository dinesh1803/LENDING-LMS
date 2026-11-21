
import 'package:drift/drift.dart';
import 'package:excel/excel.dart' as xl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../app/format.dart';
import '../core/finance/day.dart';
import 'app_database.dart';
import 'lending.dart';
import 'tables.dart';

/// A report as plain text cells, so the same data feeds screen, PDF and Excel.
class ReportTable {
  ReportTable(this.title, this.headers, this.rows, {this.totals, this.subtitle});
  final String title;
  final String? subtitle;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String>? totals;
}

const _typeNames = ['Opening principal', 'Opening interest', 'Interest accrued', 'Interest collected',
    'Principal repaid', 'Interest adjustment', 'Principal adjustment', 'Reversal'];

class ReportService {
  ReportService(this._db);
  final AppDatabase _db;

  /// Active loans with money outstanding, one row per loan.
  Future<ReportTable> outstanding({int? groupId}) async {
    final bal = await LendingService(_db).allBalances();
    final q = _db.select(_db.loans).join([
      innerJoin(_db.borrowers, _db.borrowers.id.equalsExp(_db.loans.borrowerId)),
      leftOuterJoin(_db.borrowerGroups, _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId)),
    ])
      ..where(_db.loans.status.equals(LoanStatus.active.index));
    if (groupId != null) q.where(_db.borrowers.groupId.equals(groupId));
    q.orderBy([OrderingTerm.asc(_db.borrowers.name)]);
    final rows = <List<String>>[];
    var p = 0, i = 0;
    for (final r in await q.get()) {
      final loan = r.readTable(_db.loans);
      final b = bal[loan.id];
      if (b == null || b.total == 0) continue;
      p += b.principal;
      i += b.interest;
      rows.add([
        r.readTable(_db.borrowers).name,
        r.readTableOrNull(_db.borrowerGroups)?.name ?? '-',
        'L-${loan.id}',
        inr(b.principal),
        inr(b.interest),
        inr(b.total),
      ]);
    }
    return ReportTable('Outstanding', ['Borrower', 'Group', 'Loan', 'Principal', 'Interest', 'Total'], rows,
        totals: ['Total', '', '', inr(p), inr(i), inr(p + i)], subtitle: 'As of ${fmtDay(todayNum())}');
  }

  /// Payments received between two dates, inclusive. Reversed ones are excluded.
  Future<ReportTable> collections(DateTime from, DateTime to) async {
    final q = _db.select(_db.collections).join([
      innerJoin(_db.borrowers, _db.borrowers.id.equalsExp(_db.collections.borrowerId)),
    ])
      ..where(_db.collections.day.isBetweenValues(dayNum(from), dayNum(to)) &
          _db.collections.reversedAt.isNull())
      ..orderBy([OrderingTerm.asc(_db.collections.day), OrderingTerm.asc(_db.collections.id)]);
    final rows = <List<String>>[];
    var p = 0, i = 0;
    for (final r in await q.get()) {
      final c = r.readTable(_db.collections);
      p += c.principalPaise;
      i += c.interestPaise;
      rows.add([
        fmtDay(c.day),
        r.readTable(_db.borrowers).name,
        'L-${c.loanId}',
        c.paymentMode,
        inr(c.interestPaise),
        inr(c.principalPaise),
        inr(c.interestPaise + c.principalPaise),
      ]);
    }
    return ReportTable('Collections', ['Date', 'Borrower', 'Loan', 'Mode', 'Interest', 'Principal', 'Total'], rows,
        totals: ['Total', '', '', '', inr(i), inr(p), inr(i + p)],
        subtitle: '${fmtDate(from)} to ${fmtDate(to)}');
  }

  /// Group-wise outstanding.
  Future<ReportTable> byGroup() async {
    final t = await outstanding();
    final sums = <String, List<int>>{};
    final bal = await LendingService(_db).allBalances();
    final q = _db.select(_db.loans).join([
      innerJoin(_db.borrowers, _db.borrowers.id.equalsExp(_db.loans.borrowerId)),
      leftOuterJoin(_db.borrowerGroups, _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId)),
    ])
      ..where(_db.loans.status.equals(LoanStatus.active.index));
    for (final r in await q.get()) {
      final b = bal[r.readTable(_db.loans).id];
      if (b == null) continue;
      final s = sums.putIfAbsent(r.readTableOrNull(_db.borrowerGroups)?.name ?? 'Ungrouped', () => [0, 0, 0]);
      s[0]++;
      s[1] += b.principal;
      s[2] += b.interest;
    }
    final keys = sums.keys.toList()..sort();
    return ReportTable('Group summary', ['Group', 'Loans', 'Principal', 'Interest', 'Total'], [
      for (final k in keys) [k, '${sums[k]![0]}', inr(sums[k]![1]), inr(sums[k]![2]), inr(sums[k]![1] + sums[k]![2])]
    ], totals: t.totals == null ? null : ['Total', '', t.totals![3], t.totals![4], t.totals![5]]);
  }

  /// Every ledger line of one borrower, with a running balance per loan.
  Future<ReportTable> statement(int borrowerId) async {
    final b = await (_db.select(_db.borrowers)..where((x) => x.id.equals(borrowerId))).getSingle();
    final loans = await (_db.select(_db.loans)..where((l) => l.borrowerId.equals(borrowerId))).get();
    final svc = LendingService(_db);
    final rows = <List<String>>[];
    var p = 0, i = 0;
    for (final loan in loans) {
      final entries = await svc.entriesOf(loan.id);
      final reversed = {for (final e in entries) if (e.reversesId != null) e.reversesId!};
      var rp = 0, ri = 0;
      for (final e in entries) {
        final sign = e.type == 7 ? -1 : 1;
        final target = e.type == 7 ? entries.firstWhere((x) => x.id == e.reversesId).type : e.type;
        final amt = sign * e.amountPaise;
        switch (target) {
          case 0 || 4 || 6:
            rp += target == 4 ? -amt : amt;
          case 1 || 2 || 3 || 5:
            ri += target == 3 ? -amt : amt;
        }
        rows.add([
          fmtDay(e.effectiveDay),
          'L-${loan.id}',
          _typeNames[e.type] + (reversed.contains(e.id) ? ' (reversed)' : ''),
          inr(e.amountPaise),
          inr(rp),
          inr(ri),
        ]);
      }
      p += rp;
      i += ri;
    }
    return ReportTable('Statement - ${b.name}', ['Date', 'Loan', 'Entry', 'Amount', 'Principal bal.', 'Interest bal.'], rows,
        totals: ['Outstanding', '', '', '', inr(p), inr(i)], subtitle: 'Total due ${inr(p + i)} as of ${fmtDay(todayNum())}');
  }
}

/// A loan's adjustment types affect balances: principal adjustment and
/// interest adjustment are signed in the ledger already, so they add as-is.
class ReportExport {
  /// The built-in PDF font has no rupee sign.
  static String _p(String s) => s.replaceAll('₹', 'Rs. ');

  static Future<Uint8List> pdf(ReportTable t) async {
    final doc = pw.Document();
    final style = pw.TextStyle(fontSize: 9);
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(_p(t.title), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        if (t.subtitle != null) pw.Text(_p(t.subtitle!), style: style),
        pw.SizedBox(height: 8),
      ]),
      footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight, child: pw.Text('Page ${c.pageNumber}/${c.pagesCount}', style: style)),
      build: (_) => [
        pw.TableHelper.fromTextArray(
          headers: t.headers,
          data: [for (final r in [...t.rows, if (t.totals != null) t.totals!]) [for (final c in r) _p(c)]],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          cellStyle: style,
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          cellAlignments: {
            for (var i = 0; i < t.headers.length; i++)
              i: _numeric(t.headers[i]) ? pw.Alignment.centerRight : pw.Alignment.centerLeft
          },
        ),
      ],
    ));
    return doc.save();
  }

  static bool _numeric(String h) => const {'Principal', 'Interest', 'Total', 'Amount', 'Loans', 'Principal bal.', 'Interest bal.'}.contains(h);

  static List<int> xlsx(ReportTable t) {
    final book = xl.Excel.createExcel();
    final sheet = book[book.getDefaultSheet()!];
    sheet.appendRow([for (final h in t.headers) xl.TextCellValue(h)]);
    for (final r in [...t.rows, if (t.totals != null) t.totals!]) {
      sheet.appendRow([for (final c in r) xl.TextCellValue(c)]);
    }
    return book.encode()!;
  }

  /// Payment receipt for one collection.
  static Future<Uint8List> receipt({
    required int collectionId,
    required String borrower,
    required int day,
    required String mode,
    required int interestPaise,
    required int principalPaise,
    required int balanceAfter,
  }) async {
    final doc = pw.Document();
    pw.Widget line(String a, String b, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(_p(a), style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : null)),
          pw.Text(_p(b), style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : null)),
        ]));
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(28),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('Payment Receipt', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text('No. R-${collectionId.toString().padLeft(5, '0')}'),
        pw.Divider(),
        line('Received from', borrower),
        line('Date', fmtDay(day)),
        line('Mode', mode),
        pw.Divider(),
        line('Towards interest', inr(interestPaise)),
        line('Towards principal', inr(principalPaise)),
        line('Amount received', inr(interestPaise + principalPaise), bold: true),
        pw.Divider(),
        line('Current balance', inr(balanceAfter)),
      ]),
    ));
    return doc.save();
  }
}
