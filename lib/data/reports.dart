import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:excel/excel.dart' as xl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../app/format.dart';
import '../core/finance/day.dart';
import '../core/finance/due_date.dart';
import 'app_database.dart';
import 'lending.dart';
import 'tables.dart';

/// A report as plain text cells, so the same data feeds screen, PDF and Excel.
class ReportTable {
  ReportTable(
    this.title,
    this.headers,
    this.rows, {
    this.totals,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String>? totals;
}

const _typeNames = [
  'Opening principal',
  'Opening interest',
  'Interest accrued',
  'Interest collected',
  'Principal repaid',
  'Interest adjustment',
  'Principal adjustment',
  'Reversal',
];

/// Next due date of a loan and how many days its interest is overdue.
class DueInfo {
  const DueInfo(this.next, this.daysLate);
  final DateTime next;
  final int daysLate;
  bool get overdue => daysLate > 0;
  String get nextText => fmtDate(next);
  String get statusText => overdue ? 'Overdue ${daysLate}d' : 'On time';
}

/// Next due date from the loan's dueDay. Interest is posted lazily, so a next
/// due date already in the past is itself overdue; once posted, unpaid
/// interest is overdue since the last cycle end.
DueInfo loanDueInfo({
  required int dueDay,
  required int accruedThroughDay,
  required int interestPaise,
  required int today,
}) {
  final next = nextDueAfter(dayToDate(accruedThroughDay), dueDay);
  final nd = dayNum(next);
  if (nd <= today) return DueInfo(next, today - nd);
  if (interestPaise > 0 && accruedThroughDay < today) {
    return DueInfo(next, today - accruedThroughDay);
  }
  return DueInfo(next, 0);
}

/// "6%" / "2.5%" per month from basis points.
String rateText(int bp) {
  final v = bp / 100;
  return '${v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '')}%';
}

/// Short breakdown such as "Nov 3,000 + Dec 3,000" explaining a due interest.
String interestBreakdown({
  required int total,
  required int? carried,
  required int month,
}) {
  if (carried == null || carried <= 0 || carried >= total) return '';
  final current = total - carried;
  final prev = monthNames[(month + 10) % 12].substring(0, 3);
  final cur = monthNames[month - 1].substring(0, 3);
  final label = carried == current ? prev : 'Earlier';
  return '$label ${inr(carried)} + $cur ${inr(current)}';
}

class ReportService {
  ReportService(this._db);
  final AppDatabase _db;

  /// Rate (basis points) in force today for each loan.
  Future<Map<int, int>> _currentRates({DateTime? on}) async {
    final day = dayNum(on ?? DateTime.now());
    final out = <int, int>{};
    final best = <int, int>{};
    for (final r in await (_db.select(_db.loanRates)
          ..orderBy([(r) => OrderingTerm.asc(r.effectiveFromDay)]))
        .get()) {
      if (r.effectiveFromDay <= day && r.effectiveFromDay >= (best[r.loanId] ?? -1 << 31)) {
        best[r.loanId] = r.effectiveFromDay;
        out[r.loanId] = r.rateBp;
      }
    }
    return out;
  }

  /// Active loans with money outstanding, one row per loan.
  Future<ReportTable> outstanding({int? groupId}) async {
    final bal = await LendingService(_db).allBalances();
    final q = _db.select(_db.loans).join([
      innerJoin(
        _db.borrowers,
        _db.borrowers.id.equalsExp(_db.loans.borrowerId),
      ),
      leftOuterJoin(
        _db.borrowerGroups,
        _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId),
      ),
    ])..where(_db.loans.status.equals(LoanStatus.active.index));
    if (groupId != null) q.where(_db.borrowers.groupId.equals(groupId));
    q.orderBy([OrderingTerm.asc(_db.borrowers.name)]);
    final rows = <List<String>>[];
    final rates = await _currentRates();
    var p = 0, i = 0, late = 0;
    final today = todayNum();
    for (final r in await q.get()) {
      final loan = r.readTable(_db.loans);
      final b = bal[loan.id];
      if (b == null || b.total == 0) continue;
      p += b.principal;
      i += b.interest;
      final di = loanDueInfo(
        dueDay: loan.dueDay,
        accruedThroughDay: loan.accruedThroughDay,
        interestPaise: b.interest,
        today: today,
      );
      if (di.overdue) late++;
      rows.add([
        r.readTable(_db.borrowers).name,
        r.readTableOrNull(_db.borrowerGroups)?.name ?? '-',
        'L-${loan.id}',
        inr(b.principal),
        rates[loan.id] == null ? '-' : '${rateText(rates[loan.id]!)}/mo',
        inr(b.interest),
        inr(b.total),
        di.nextText,
        di.statusText,
      ]);
    }
    return ReportTable(
      'Outstanding',
      [
        'Borrower',
        'Group',
        'Loan',
        'Principal',
        'Rate',
        'Interest',
        'Total',
        'Next due',
        'Status',
      ],
      rows,
      totals: ['Total', '', '', inr(p), '', inr(i), inr(p + i), '', late == 0 ? '' : '$late overdue'],
      subtitle: 'As of ${fmtDay(todayNum())}',
    );
  }

  /// Payments received between two dates, inclusive. Reversed ones are excluded.
  Future<ReportTable> collections(DateTime from, DateTime to) async {
    final q =
        _db.select(_db.collections).join([
            innerJoin(
              _db.borrowers,
              _db.borrowers.id.equalsExp(_db.collections.borrowerId),
            ),
          ])
          ..where(
            _db.collections.day.isBetweenValues(dayNum(from), dayNum(to)) &
                _db.collections.reversedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.asc(_db.collections.day),
            OrderingTerm.asc(_db.collections.id),
          ]);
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
    return ReportTable(
      'Collections',
      ['Date', 'Borrower', 'Loan', 'Mode', 'Interest', 'Principal', 'Total'],
      rows,
      totals: ['Total', '', '', '', inr(i), inr(p), inr(i + p)],
      subtitle: '${fmtDate(from)} to ${fmtDate(to)}',
    );
  }

  /// Group-wise outstanding.
  Future<ReportTable> byGroup() async {
    final t = await outstanding();
    final sums = <String, List<int>>{};
    final nextDue = <String, DateTime>{};
    final lateCount = <String, int>{};
    final today = todayNum();
    final bal = await LendingService(_db).allBalances();
    final q = _db.select(_db.loans).join([
      innerJoin(
        _db.borrowers,
        _db.borrowers.id.equalsExp(_db.loans.borrowerId),
      ),
      leftOuterJoin(
        _db.borrowerGroups,
        _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId),
      ),
    ])..where(_db.loans.status.equals(LoanStatus.active.index));
    for (final r in await q.get()) {
      final b = bal[r.readTable(_db.loans).id];
      if (b == null) continue;
      final gname = r.readTableOrNull(_db.borrowerGroups)?.name ?? 'Ungrouped';
      final s = sums.putIfAbsent(gname, () => [0, 0, 0]);
      final loan = r.readTable(_db.loans);
      if (b.total > 0) {
        final di = loanDueInfo(
          dueDay: loan.dueDay,
          accruedThroughDay: loan.accruedThroughDay,
          interestPaise: b.interest,
          today: today,
        );
        final cur = nextDue[gname];
        if (cur == null || di.next.isBefore(cur)) nextDue[gname] = di.next;
        if (di.overdue) lateCount[gname] = (lateCount[gname] ?? 0) + 1;
      }
      s[0]++;
      s[1] += b.principal;
      s[2] += b.interest;
    }
    final keys = sums.keys.toList()..sort();
    return ReportTable(
      'Group summary',
      ['Group', 'Loans', 'Principal', 'Interest', 'Total', 'Next due', 'Overdue'],
      [
        for (final k in keys)
          [
            k,
            '${sums[k]![0]}',
            inr(sums[k]![1]),
            inr(sums[k]![2]),
            inr(sums[k]![1] + sums[k]![2]),
            nextDue[k] == null ? '-' : fmtDate(nextDue[k]!),
            '${lateCount[k] ?? 0}',
          ],
      ],
      subtitle: 'As of ${fmtDay(todayNum())}',
      totals: t.totals == null
          ? null
          : ['Total', '', t.totals![3], t.totals![4], t.totals![5], '', ''],
    );
  }

  /// Every ledger line of one borrower, with a running balance per loan.
  Future<ReportTable> statement(int borrowerId) async {
    final b = await (_db.select(
      _db.borrowers,
    )..where((x) => x.id.equals(borrowerId))).getSingle();
    final loans = await (_db.select(
      _db.loans,
    )..where((l) => l.borrowerId.equals(borrowerId))).get();
    final svc = LendingService(_db);
    final rows = <List<String>>[];
    var p = 0, i = 0;
    final today = todayNum();
    DateTime? nextDue;
    var lateDays = 0;
    final bal = await svc.allBalances();
    for (final loan in loans) {
      final lb = bal[loan.id];
      if (loan.status == LoanStatus.active.index && lb != null && lb.total > 0) {
        final di = loanDueInfo(
          dueDay: loan.dueDay,
          accruedThroughDay: loan.accruedThroughDay,
          interestPaise: lb.interest,
          today: today,
        );
        if (nextDue == null || di.next.isBefore(nextDue)) nextDue = di.next;
        if (di.daysLate > lateDays) lateDays = di.daysLate;
      }
      final entries = await svc.entriesOf(loan.id);
      final reversed = {
        for (final e in entries)
          if (e.reversesId != null) e.reversesId!,
      };
      var rp = 0, ri = 0;
      for (final e in entries) {
        final sign = e.type == 7 ? -1 : 1;
        final target = e.type == 7
            ? entries.firstWhere((x) => x.id == e.reversesId).type
            : e.type;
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
    return ReportTable(
      'Statement - ${b.name}',
      ['Date', 'Loan', 'Entry', 'Amount', 'Principal bal.', 'Interest bal.'],
      rows,
      totals: ['Outstanding', '', '', '', inr(p), inr(i)],
      subtitle: 'Total due ${inr(p + i)} as of ${fmtDay(today)}'
          '${nextDue == null ? '' : '  |  Next due date: ${fmtDate(nextDue)}'}'
          '${lateDays > 0 ? '  |  Overdue $lateDays days' : ''}',
    );
  }
}

extension ProfitReport on ReportService {
  /// Interest earned per month over [months] months ending this month.
  /// Accrued = interest that became due; collected = interest actually received
  /// (cash). Reversed entries are netted out. Principal collected is shown so
  /// the cash received can be reconciled.
  Future<ReportTable> monthlyProfit({int months = 12, DateTime? now}) async {
    final pts = await profitSeries(months: months, now: now);
    final rows = <List<String>>[];
    var ta = 0, tc = 0, tp = 0;
    for (final p in pts) {
      ta += p.due;
      tc += p.received;
      tp += p.principal;
      rows.add([p.label, inr(p.due), inr(p.received), inr(p.principal), inr(p.received + p.principal)]);
    }
    return ReportTable(
      'Interest earned',
      [
        'Month',
        'Interest due',
        'Interest received',
        'Principal received',
        'Total received',
      ],
      rows.reversed.toList(),
      totals: ['Total', inr(ta), inr(tc), inr(tp), inr(tc + tp)],
      subtitle: 'Interest received is your cash profit. Interest due is what was earned on paper.',
    );
  }

  /// Oldest-first monthly figures, in paise, for tables and charts.
  Future<List<MonthPoint>> profitSeries({int months = 12, DateTime? now}) async {
    final n = now ?? DateTime.now();
    final first = DateTime.utc(n.year, n.month - months + 1, 1);
    final all =
        await (_db.select(_db.ledgerEntries)..where(
              (e) =>
                  e.effectiveDay.isBiggerOrEqualValue(dayNum(first)) |
                  e.type.equals(7),
            ))
            .get();
    final byId = {for (final e in all) e.id: e};
    final acc = <String, int>{}, col = <String, int>{}, prin = <String, int>{};
    String key(int day) {
      final d = dayToDate(day);
      return '${d.year}-${d.month.toString().padLeft(2, '0')}';
    }

    for (final e in all) {
      var type = e.type;
      var amt = e.amountPaise;
      var day = e.effectiveDay;
      if (type == 7) {
        final t = byId[e.reversesId];
        if (t == null) continue;
        type = t.type;
        amt = -t.amountPaise;
        day = t.effectiveDay; // net the reversal against the month it was booked in
      }
      if (day < dayNum(first)) continue;
      final k = key(day);
      if (type == 2) acc[k] = (acc[k] ?? 0) + amt;
      if (type == 3) col[k] = (col[k] ?? 0) + amt;
      if (type == 4) prin[k] = (prin[k] ?? 0) + amt;
    }
    final pts = <MonthPoint>[];
    for (var i = 0; i < months; i++) {
      final d = DateTime.utc(first.year, first.month + i, 1);
      final k = '${d.year}-${d.month.toString().padLeft(2, '0')}';
      pts.add(MonthPoint('${monthNames[d.month - 1]} ${d.year}', monthNames[d.month - 1].substring(0, 3),
          acc[k] ?? 0, col[k] ?? 0, prin[k] ?? 0));
    }
    return pts;
  }

  /// Outstanding principal + interest per group (largest first), in paise.
  Future<List<(String, int)>> groupOutstanding() async {
    final bal = await LendingService(_db).allBalances();
    final q = _db.select(_db.loans).join([
      innerJoin(_db.borrowers, _db.borrowers.id.equalsExp(_db.loans.borrowerId)),
      leftOuterJoin(_db.borrowerGroups, _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId)),
    ])..where(_db.loans.status.equals(LoanStatus.active.index));
    final sums = <String, int>{};
    for (final r in await q.get()) {
      final b = bal[r.readTable(_db.loans).id];
      if (b == null || b.total == 0) continue;
      final k = r.readTableOrNull(_db.borrowerGroups)?.name ?? 'Ungrouped';
      sums[k] = (sums[k] ?? 0) + b.total;
    }
    return (sums.entries.map((e) => (e.key, e.value)).toList()
      ..sort((a, b) => b.$2.compareTo(a.$2)));
  }
}

class MonthPoint {
  const MonthPoint(this.label, this.short, this.due, this.received, this.principal);
  final String label, short;
  final int due, received, principal;
}

class WorksheetRow {
  const WorksheetRow({
    required this.name,
    required this.borrowerId,
    required this.totalGiven,
    required this.remaining,
    required this.interest,
    this.dueDate,
    this.rateBp,
    this.carriedInterest,
  });
  final String name;
  final int borrowerId, totalGiven, remaining, interest;
  final DateTime? dueDate;
  final int? rateBp, carriedInterest;

  String get rateLabel => rateBp == null ? '-' : '${rateText(rateBp!)}/mo';

  String breakdown(int month) =>
      interestBreakdown(total: interest, carried: carriedInterest, month: month);
}

/// Printable collection sheet for one month, grouped by borrower group.
class DueWorksheet {
  DueWorksheet(this.year, this.month, this.groups);
  final int year, month;
  final Map<String, List<WorksheetRow>> groups;
  String get title => 'Collection sheet - ${monthNames[month - 1]} $year';

  ReportTable toTable() {
    final rows = <List<String>>[];
    var n = 0, g = 0, r = 0, i = 0;
    groups.forEach((group, list) {
      for (final w in list) {
        rows.add([
          '${++n}',
          '${w.borrowerId}',
          group,
          w.name,
          w.dueDate == null ? '-' : fmtDate(w.dueDate!),
          inr(w.totalGiven),
          inr(w.remaining),
          w.rateLabel,
          inr(w.interest),
          w.breakdown(month),
          '',
          '',
          '',
          '',
        ]);
        g += w.totalGiven;
        r += w.remaining;
        i += w.interest;
      }
    });
    return ReportTable(
      title,
      [
        '#',
        'Borrower ID',
        'Group',
        'Name',
        'Due date',
        'Total given',
        'Remaining principal',
        'Rate',
        'Interest',
        'Interest breakdown',
        'Principal given',
        'Interest given',
        'Paid date',
        'Paid / Not paid',
      ],
      rows,
      totals: ['', '', '', 'Total', '', inr(g), inr(r), '', inr(i), '', '', '', '', ''],
    );
  }
}

extension WorksheetReport on ReportService {
  Future<DueWorksheet> dueWorksheet(int y, int m) async {
    final svc = LendingService(_db);
    final due = await svc.hasSnapshot(y, m)
        ? await svc.snapshotRows(y, m)
        : await svc.dueSheet(y, m);
    // One ledger pass: opening principal (0), principal adjustment (6) and
    // reversals (7), so reversed entries drop out.
    final ents = await (_db.select(
      _db.ledgerEntries,
    )..where((e) => e.type.isIn([0, 6, 7]))).get();
    final reversed = {
      for (final e in ents)
        if (e.reversesId != null) e.reversesId!,
    };
    final given = <int, int>{};
    for (final e in ents) {
      if (e.type == 7 || reversed.contains(e.id)) continue;
      given[e.loanId] = (given[e.loanId] ?? 0) + e.amountPaise;
    }
    final rates = await _currentRates(on: DateTime.utc(y, m, 28));
    final groups = <String, List<WorksheetRow>>{};
    for (final r in due) {
      groups
          .putIfAbsent(r.groupName ?? 'No group', () => [])
          .add(
            WorksheetRow(
              name: r.borrowerName,
              borrowerId: r.borrowerId,
              totalGiven: given[r.loanId] ?? 0,
              remaining: r.outstandingPrincipal,
              interest: r.interestDue,
              dueDate: dueDateFor(y, m, r.dueDay),
              rateBp: rates[r.loanId],
              carriedInterest: r.carriedInterest,
            ),
          );
    }
    return DueWorksheet(y, m, groups);
  }
}

/// A loan's adjustment types affect balances: principal adjustment and
/// interest adjustment are signed in the ledger already, so they add as-is.
class ReportExport {
  /// Noto fonts bundled in the app: Latin and the rupee sign, plus Devanagari and Tamil as fallbacks.
  static Future<pw.ThemeData> _theme() async {
    Future<pw.Font> f(String n) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$n'));
    final dev = await f('NotoSansDevanagari-Regular.ttf');
    final tam = await f('NotoSansTamil-Regular.ttf');
    return pw.ThemeData.withFont(
      base: await f('NotoSans-Regular.ttf'),
      bold: await f('NotoSans-Bold.ttf'),
      fontFallback: [dev, tam],
    );
  }

  static Future<Uint8List> pdf(ReportTable t) async {
    final doc = pw.Document(theme: await _theme());
    final style = pw.TextStyle(fontSize: 9);
    doc.addPage(
      pw.MultiPage(
        pageFormat: t.headers.length > 6
            ? PdfPageFormat.a4.landscape
            : PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              t.title,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            if (t.subtitle != null) pw.Text(t.subtitle!, style: style),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Page ${c.pageNumber}/${c.pagesCount}', style: style),
        ),
        build: (_) => [
          pw.TableHelper.fromTextArray(
            headers: t.headers,
            data: [
              for (final r in [...t.rows, if (t.totals != null) t.totals!])
                [for (final c in r) c],
            ],
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: style,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignments: {
              for (var i = 0; i < t.headers.length; i++)
                i: _numeric(t.headers[i])
                    ? pw.Alignment.centerRight
                    : pw.Alignment.centerLeft,
            },
          ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> dueWorksheetPdf(DueWorksheet w) async {
    final doc = pw.Document(theme: await _theme());
    const fs = 9.0;
    final bold = pw.TextStyle(fontSize: fs, fontWeight: pw.FontWeight.bold);
    final plain = pw.TextStyle(fontSize: fs);
    pw.Widget cell(String t, {bool b = false, bool right = false}) =>
        pw.Container(
          height: 26,
          alignment: right ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          padding: const pw.EdgeInsets.symmetric(horizontal: 3),
          child: pw.Text(t, style: b ? bold : plain),
        );
    pw.Widget box(String label) => pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Container(
          width: 9,
          height: 9,
          decoration: pw.BoxDecoration(border: pw.Border.all(width: .8)),
        ),
        pw.SizedBox(width: 2),
        pw.Text(label, style: pw.TextStyle(fontSize: 8)),
        pw.SizedBox(width: 4),
      ],
    );
    final widths = <int, pw.TableColumnWidth>{
      0: const pw.FixedColumnWidth(22),
      1: const pw.FlexColumnWidth(1.5),
      2: const pw.FlexColumnWidth(2.8),
      3: const pw.FlexColumnWidth(1.9),
      4: const pw.FlexColumnWidth(1.6),
      5: const pw.FlexColumnWidth(1.8),
      6: const pw.FlexColumnWidth(1.4),
      7: const pw.FlexColumnWidth(1.0),
      8: const pw.FlexColumnWidth(2.6),
      9: const pw.FlexColumnWidth(1.4),
      10: const pw.FlexColumnWidth(1.4),
      11: const pw.FlexColumnWidth(1.3),
      12: const pw.FlexColumnWidth(3.0),
    };
    const heads = [
      '#',
      'Borrower ID',
      'Name',
      'Due date',
      'Total given',
      'Remaining principal',
      'Rate',
      'Interest (why this amount)',
      'Principal given',
      'Interest given',
      'Paid date',
      'Paid / Not paid',
    ];
    const numeric = {4, 5, 6, 7, 8};
    var n = 0, tg = 0, tr = 0, ti = 0;
    final body = <pw.Widget>[];
    w.groups.forEach((group, list) {
      body.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8, bottom: 3),
          child: pw.Text(group, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
      );
      var gg = 0, gr = 0, gi = 0;
      final rows = <pw.TableRow>[
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            for (var i = 0; i < heads.length; i++)
              cell(heads[i], b: true, right: numeric.contains(i)),
          ],
        ),
      ];
      for (final r in list) {
        gg += r.totalGiven;
        gr += r.remaining;
        gi += r.interest;
        rows.add(
          pw.TableRow(
            children: [
              cell('${++n}'),
              cell('${r.borrowerId}'),
              cell(r.name),
              cell(r.dueDate == null ? '-' : fmtDate(r.dueDate!)),
              cell(inr(r.totalGiven), right: true),
              cell(inr(r.remaining), right: true),
              cell(r.rateLabel, right: true),
              pw.Container(
                height: 26,
                alignment: pw.Alignment.centerRight,
                padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                child: pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(inr(r.interest), style: bold),
                    if (r.breakdown(w.month).isNotEmpty)
                      pw.Text(
                        r.breakdown(w.month),
                        style: pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700),
                      ),
                  ],
                ),
              ),
              cell(''),
              cell(''),
              cell(''),
              pw.Container(
                height: 26,
                alignment: pw.Alignment.center,
                child: pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [box('Paid'), box('Not paid')],
                ),
              ),
            ],
          ),
        );
      }
      tg += gg;
      tr += gr;
      ti += gi;
      rows.add(
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            cell(''),
            cell(''),
            cell('Group total', b: true),
            cell(''),
            cell(inr(gg), b: true, right: true),
            cell(inr(gr), b: true, right: true),
            cell(''),
            cell(inr(gi), b: true, right: true),
            cell(''),
            cell(''),
            cell(''),
            cell(''),
          ],
        ),
      );
      body.add(
        pw.Table(
          border: pw.TableBorder.all(width: .6),
          columnWidths: widths,
          children: rows,
        ),
      );
    });
    body.add(
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Text(
          'All groups: given ${inr(tg)}  |  remaining principal ${inr(tr)}  |  interest ${inr(ti)}',
          style: bold,
        ),
      ),
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text(w.title, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        ),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Page ${c.pageNumber}/${c.pagesCount}', style: plain),
        ),
        build: (_) => body.isEmpty ? [pw.Text('Nothing due this month.')] : body,
      ),
    );
    return doc.save();
  }

  static bool _numeric(String h) => const {
    'Principal',
    'Interest',
    'Total',
    'Amount',
    'Loans',
    'Principal bal.',
    'Interest bal.',
    'Interest due',
    'Interest received',
    'Overdue',
    'Principal received',
    'Total received',
  }.contains(h);

  /// RFC 4180 style CSV (UTF-8).
  static String csv(ReportTable t) {
    String q(String raw) {
      // Stop spreadsheet apps running a value as a formula (CSV injection).
      // Plain negative numbers such as -500.00 are left alone.
      final c = RegExp(r'^[=+\-@\t\r]').hasMatch(raw) &&
              !RegExp(r'^-[\d.,₹]+$').hasMatch(raw)
          ? "'$raw"
          : raw;
      return c.contains(RegExp(r'[",\n\r]'))
          ? '"${c.replaceAll('"', '""')}"'
          : c;
    }
    return [
      t.headers,
      ...t.rows,
      if (t.totals != null) t.totals!,
    ].map((r) => r.map(q).join(',')).join('\r\n');
  }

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
    final doc = pw.Document(theme: await _theme());
    pw.Widget line(String a, String b, {bool bold = false}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            a,
            style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : null),
          ),
          pw.Text(
            b,
            style: pw.TextStyle(fontWeight: bold ? pw.FontWeight.bold : null),
          ),
        ],
      ),
    );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Payment Receipt',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('No. R-${collectionId.toString().padLeft(5, '0')}'),
            pw.Divider(),
            line('Received from', borrower),
            line('Date', fmtDay(day)),
            line('Mode', mode),
            pw.Divider(),
            line('Towards interest', inr(interestPaise)),
            line('Towards principal', inr(principalPaise)),
            line(
              'Amount received',
              inr(interestPaise + principalPaise),
              bold: true,
            ),
            pw.Divider(),
            line('Current balance', inr(balanceAfter)),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
