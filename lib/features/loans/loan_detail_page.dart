import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, HapticFeedback, TextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/finance/ledger.dart' show TxType;
import '../../core/finance/money.dart';
import '../../data/app_database.dart';
import '../../data/lending.dart';
import '../../data/reports.dart';
import '../../data/tables.dart';
import '../reports/reports_page.dart';
import 'loan_charts.dart';

const _typeLabels = {
  TxType.openingPrincipal: 'Principal',
  TxType.openingInterest: 'Opening interest',
  TxType.interestAccrual: 'Interest charged',
  TxType.interestCollection: 'Interest received',
  TxType.principalRepayment: 'Principal received',
  TxType.interestAdjustment: 'Interest adjustment',
  TxType.principalAdjustment: 'Principal adjustment',
  TxType.reversal: 'Reversal',
};

class LoanDetailPage extends ConsumerWidget {
  const LoanDetailPage({super.key, required this.loanId});
  final int loanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final svc = ref.watch(lendingProvider);
    final t = Theme.of(context);
    final bal =
        ref.watch(balancesProvider).value?[loanId] ?? const LoanBalance(0, 0);
    final ledger = ref.watch(ledgerOfProvider(loanId)).value ?? const [];
    final colls = ref.watch(collectionsOfProvider(loanId)).value ?? const [];
    final reversed = {
      for (final e in ledger)
        if (e.reversesId != null) e.reversesId!,
    };
    return FutureBuilder<Loan>(
      // Re-read the loan row whenever the ledger changes (status, accrual).
      key: ValueKey(ledger.length),
      future: svc.loanById(loanId),
      builder: (context, snap) {
        final loan = snap.data;
        final active = loan?.status == LoanStatus.active.index;
        final scheme = t.colorScheme;
        final dueCount = active &&
                loan?.monthlyPrincipalPaise != null &&
                loan!.monthlyPrincipalPaise! > 0
            ? (bal.principal / loan.monthlyPrincipalPaise!).ceil()
            : null;
        final basePrincipal = ledger
            .where((e) =>
                e.type == TxType.openingPrincipal.index &&
                !reversed.contains(e.id))
            .fold<int>(0, (s, e) => s + e.amountPaise);
        final repaidFrac = basePrincipal > 0
            ? (1 - bal.principal / basePrincipal).clamp(0.0, 1.0)
            : null;
        final liveColls = colls.where((c) => c.reversedAt == null).toList();
    final series = LoanSeries.from(ledger);
        return Scaffold(
          appBar: AppBar(
            title: Text('Loan #$loanId'),
            actions: [
              if (loan != null)
                PopupMenuButton<String>(
                  tooltip: 'More actions',
                  onSelected: (v) => _menu(context, ref, v, loan),
                  itemBuilder: (_) => [
                    if (active)
                      const PopupMenuItem(
                        value: 'rate',
                        child: Text('Change interest rate'),
                      ),
                    if (active)
                      const PopupMenuItem(
                        value: 'adjust',
                        child: Text('Adjust balance'),
                      ),
                    if (active)
                      const PopupMenuItem(
                        value: 'foreclose',
                        child: Text('Foreclose (pay off & close)'),
                      ),
                    if (active)
                      const PopupMenuItem(
                        value: 'close',
                        child: Text('Close loan'),
                      ),
                  ],
                ),
            ],
          ),
          bottomNavigationBar: active
              ? SafeArea(
                  child: Material(
                    elevation: 8,
                    color: scheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: () => _collect(context, ref, bal),
                              icon: const Icon(Icons.payments_outlined),
                              label: const Text('Collect'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: loan == null
                                  ? null
                                  : () => _menu(context, ref, 'foreclose', loan),
                              icon: const Icon(Icons.lock_clock_outlined),
                              label: const Text('Foreclose'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : null,
          body: ListView(
            padding: kPagePadding.copyWith(bottom: 24),
            children: [
              const SizedBox(height: 8),
              FadeSlideIn(
                child: _Hero(
                  loan: loan,
                  active: active,
                  bal: bal,
                  dueCount: dueCount,
                  repaidFrac: repaidFrac,
                  basePrincipal: basePrincipal,
                  nextDue: loan != null && active ? _nextDue(loan.dueDay) : null,
                ),
              ),
              const SizedBox(height: 12),
              LoanChartsSection(series),
              const SizedBox(height: 20),
              _SectionTitle(Icons.receipt_long_outlined, 'Ledger'),
              const SizedBox(height: 4),
              if (ledger.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No entries',
                ),
              for (final (i, e) in ledger.indexed) ...[
                if (i == 0 || _monthKey(ledger[i - 1]) != _monthKey(e))
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 2),
                    child: Semantics(
                      header: true,
                      child: Text(
                        _monthKey(e),
                        style: t.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                FadeSlideIn(
                  index: i,
                  child: _LedgerTile(
                    e,
                    struck:
                        reversed.contains(e.id) ||
                        e.type == TxType.reversal.index,
                  ),
                ),
              ],
              if (liveColls.isNotEmpty) ...[
                const SizedBox(height: 20),
                _SectionTitle(Icons.payments_outlined, 'Collections'),
                const SizedBox(height: 4),
                for (final c in liveColls)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${inr(c.interestPaise + c.principalPaise)} · ${c.paymentMode}',
                    ),
                    subtitle: Text(
                      '${fmtDay(c.day)} · interest ${inr(c.interestPaise)} · principal ${inr(c.principalPaise)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Share receipt',
                          icon: const Icon(Icons.receipt_outlined),
                          onPressed: () => _receipt(context, ref, c, bal.total),
                        ),
                        IconButton(
                          tooltip: 'Reverse',
                          icon: const Icon(Icons.undo),
                          onPressed: () => _reverse(context, ref, c),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  static String _monthKey(LedgerEntry e) {
    final d = DateTime.fromMillisecondsSinceEpoch(
      e.effectiveDay * 86400000,
      isUtc: true,
    );
    return '${monthNames[d.month - 1]} ${d.year}';
  }

  static DateTime _nextDue(int dueDay) {
    final n = DateTime.now();
    DateTime at(int y, int m) {
      final last = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, dueDay > last ? last : dueDay);
    }

    final today = DateTime(n.year, n.month, n.day);
    var d = at(n.year, n.month);
    if (d.isBefore(today)) d = at(n.year, n.month + 1);
    return d;
  }

  Future<void> _menu(
    BuildContext context,
    WidgetRef ref,
    String v,
    Loan loan,
  ) async {
    final svc = ref.read(lendingProvider);
    try {
      switch (v) {
        case 'close':
          await svc.closeLoan(loan.id);
        case 'foreclose':
          await _foreclose(context, ref, loan);
        case 'rate':
          final r = await _prompt(
            context,
            'New rate (% per month)',
            'Applies from today',
          );
          if (r != null)
            await svc.changeRate(loan.id, DateTime.now(), percentToBp(r));
        case 'adjust':
          await _adjust(context, ref);
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _foreclose(BuildContext context, WidgetRef ref, Loan loan) async {
    final svc = ref.read(lendingProvider);
    await svc.accrueAll(); // bring interest up to date before quoting
    final b = await svc.balanceOf(loan.id);
    if (!context.mounted) return;
    var mode = 'Cash';
    final ok = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          icon: const Icon(Icons.lock_clock_outlined),
          title: const Text('Foreclose loan'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Principal  ${inr(b.principal)}'),
            Text('Pending interest  ${inr(b.interest)}'),
            const Divider(height: 20),
            Text('Total to settle  ${inr(b.principal + b.interest)}',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final m in const ['Cash', 'UPI', 'Bank'])
                ChoiceChip(label: Text(m), selected: mode == m, onSelected: (_) => set(() => mode = m)),
            ]),
            const SizedBox(height: 10),
            const Text('Records one collection for the full amount and closes the loan. A reversal reopens it.',
                style: TextStyle(fontSize: 12)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, mode), child: const Text('Settle & close')),
          ],
        ),
      ),
    );
    if (ok == null) return;
    final paid = await svc.foreclose(loan.id, paymentMode: ok);
    HapticFeedback.mediumImpact();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loan closed · ${inr(paid)} settled')));
    }
  }

  Future<String?> _prompt(BuildContext context, String label, String hint) =>
      showDialog<String>(
        context: context,
        builder: (_) => _PromptDialog(label: label, hint: hint),
      );

  Future<void> _adjust(BuildContext context, WidgetRef ref) async {
    final res = await showDialog<_AdjustResult>(
      context: context,
      builder: (_) => const _AdjustDialog(),
    );
    if (res == null) return;
    try {
      await ref
          .read(lendingProvider)
          .adjust(
            loanId: loanId,
            isInterest: res.interest,
            signedPaise: res.paise,
            reason: res.reason,
          );
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _receipt(
    BuildContext context,
    WidgetRef ref,
    Collection c,
    Paise balance,
  ) async {
    try {
      final db = ref.read(databaseProvider);
      final loan = await (db.select(
        db.loans,
      )..where((l) => l.id.equals(c.loanId))).getSingle();
      final b = await (db.select(
        db.borrowers,
      )..where((x) => x.id.equals(loan.borrowerId))).getSingle();
      final bytes = await ReportExport.receipt(
        collectionId: c.id,
        borrower: b.name,
        day: c.day,
        mode: c.paymentMode,
        interestPaise: c.interestPaise,
        principalPaise: c.principalPaise,
        balanceAfter: balance,
      );
      await shareBytes(bytes, 'receipt_${c.id}.pdf', 'application/pdf');
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _reverse(
    BuildContext context,
    WidgetRef ref,
    Collection c,
  ) async {
    final reason = await _prompt(
      context,
      'Reason for reversal',
      'Required for the audit trail',
    );
    if (reason == null) return;
    try {
      await ref.read(lendingProvider).reverseCollection(c.id, reason: reason);
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _collect(
    BuildContext context,
    WidgetRef ref,
    LoanBalance bal,
  ) async {
    final res = await showModalBottomSheet<_CollectResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CollectSheet(bal: bal),
    );
    if (res == null) return;
    try {
      final svc = ref.read(lendingProvider);
      final id = await svc.collect(
        loanId: loanId,
        date: res.date,
        interestPaise: res.interest,
        principalPaise: res.principal,
        paymentMode: res.mode,
      );
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        final m = ScaffoldMessenger.of(context);
        m.hideCurrentSnackBar();
        m.showSnackBar(
          SnackBar(
            content: const Text('Collection saved'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                try {
                  // Posts reversal rows; nothing is deleted (audit trail kept).
                  await svc.reverseCollection(
                    id,
                    reason: 'Undone right after saving',
                  );
                } catch (e) {
                  if (context.mounted) showError(context, e);
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.icon, this.title);
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      header: true,
      child: Row(
        children: [
          Icon(icon, size: 20, color: t.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary card: status, total outstanding, repaid ring, split and key dates.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.loan,
    required this.active,
    required this.bal,
    required this.dueCount,
    required this.repaidFrac,
    required this.basePrincipal,
    required this.nextDue,
  });
  final Loan? loan;
  final bool active;
  final LoanBalance bal;
  final int? dueCount;
  final double? repaidFrac;
  final int basePrincipal;
  final DateTime? nextDue;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final on = s.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Tokens.radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            s.primaryContainer,
            Color.alphaBlend(
              s.tertiaryContainer.withValues(alpha: .55),
              s.primaryContainer,
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (loan != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: on.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active
                            ? Icons.check_circle_outline
                            : Icons.lock_outline,
                        size: 16,
                        color: on,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        active ? 'Active' : 'Closed',
                        style: t.textTheme.labelLarge?.copyWith(color: on),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (dueCount != null)
                Text(
                  '$dueCount dues left',
                  style: t.textTheme.labelLarge?.copyWith(color: on),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  label: 'Total outstanding ${inr(bal.total)}',
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total outstanding',
                        style: t.textTheme.labelMedium?.copyWith(
                          color: on.withValues(alpha: .75),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: AnimatedMoney(
                          bal.total,
                          style: t.textTheme.headlineMedium?.copyWith(
                            color: on,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (repaidFrac != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'of ${inr(basePrincipal, compact: true)} lent',
                          style: t.textTheme.bodySmall?.copyWith(
                            color: on.withValues(alpha: .75),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (repaidFrac != null) ...[
                const SizedBox(width: 12),
                RepaidRing(fraction: repaidFrac!),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Stat('Principal', bal.principal, on)),
              const SizedBox(width: 12),
              Expanded(child: _Stat('Pending interest', bal.interest, on)),
            ],
          ),
          if (loan != null) ...[
            Divider(height: 28, color: on.withValues(alpha: .18)),
            if (nextDue != null)
              _InfoRow(Icons.event_outlined, 'Next due', fmtDate(nextDue!), on),
            _InfoRow(
              Icons.play_arrow_outlined,
              'Started',
              '${fmtDay(loan!.startDay)} · due day ${loan!.dueDay}',
              on,
            ),
            _InfoRow(
              Icons.update,
              'Interest posted up to',
              fmtDay(loan!.accruedThroughDay),
              on,
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.color);
  final String label;
  final int value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      label: '$label ${inr(value)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: t.textTheme.labelMedium?.copyWith(
              color: color.withValues(alpha: .75),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedMoney(
              value,
              style: t.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value, this.color);
  final IconData icon;
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color.withValues(alpha: .75)),
          const SizedBox(width: 8),
          Text(label, style: t.textTheme.bodyMedium?.copyWith(color: color)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: t.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile(this.e, {required this.struck});
  final LedgerEntry e;
  final bool struck;

  static (IconData, Color Function(ColorScheme)) _look(TxType t) => switch (t) {
    TxType.openingPrincipal => (Icons.account_balance_outlined, (c) => c.primary),
    TxType.openingInterest => (Icons.percent, (c) => c.tertiary),
    TxType.interestAccrual => (Icons.trending_up, (c) => c.tertiary),
    TxType.interestCollection => (Icons.south_west, (c) => Colors.green.shade600),
    TxType.principalRepayment => (Icons.south_west, (c) => Colors.green.shade700),
    TxType.interestAdjustment => (Icons.tune, (c) => c.secondary),
    TxType.principalAdjustment => (Icons.tune, (c) => c.secondary),
    TxType.reversal => (Icons.undo, (c) => c.error),
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final type = TxType.values[e.type];
    final (icon, colorOf) = _look(type);
    final color = struck ? t.colorScheme.outline : colorOf(t.colorScheme);
    final style = struck
        ? TextStyle(
            decoration: TextDecoration.lineThrough,
            color: t.colorScheme.outline,
          )
        : null;
    final sub =
        '${fmtDay(e.effectiveDay)}${e.note == null ? '' : ' · ${e.note}'}';
    return Semantics(
      label:
          '${_typeLabels[type]}, ${inr(e.amountPaise)}, $sub${struck ? ', reversed' : ''}',
      excludeSemantics: true,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: CircleAvatar(
          radius: 16,
          backgroundColor: color.withValues(alpha: .14),
          child: Icon(icon, size: 18, color: color),
        ),
        title: Text(_typeLabels[type]!, style: style),
        subtitle: Text(sub, style: struck ? style : null),
        trailing: Text(
          inr(e.amountPaise),
          style: (style ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w700,
            color: struck ? t.colorScheme.outline : null,
          ),
        ),
      ),
    );
  }
}

class _CollectResult {
  _CollectResult(this.date, this.interest, this.principal, this.mode);
  final DateTime date;
  final Paise interest, principal;
  final String mode;
}

class _CollectSheet extends StatefulWidget {
  const _CollectSheet({required this.bal});
  final LoanBalance bal;
  @override
  State<_CollectSheet> createState() => _CollectSheetState();
}

final List<TextInputFormatter> _moneyFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,9}(\.\d{0,2})?')),
];

class _CollectSheetState extends State<_CollectSheet> {
  late final _i = TextEditingController(
    text: widget.bal.interest > 0
        ? (widget.bal.interest / 100).toStringAsFixed(2)
        : '',
  );
  final _p = TextEditingController();
  DateTime _date = DateTime.now();
  String _mode = 'Cash';
  String? _err;

  @override
  void dispose() {
    _i.dispose();
    _p.dispose();
    super.dispose();
  }

  static String _fmtAmt(int p) =>
      p % 100 == 0 ? '${p ~/ 100}' : (p / 100).toStringAsFixed(2);

  int _amt(TextEditingController c) {
    try {
      return c.text.trim().isEmpty ? 0 : rupeesToPaise(c.text);
    } on FormatException {
      return 0;
    }
  }

  void _submit() {
    try {
      final i = _i.text.trim().isEmpty ? 0 : rupeesToPaise(_i.text);
      final p = _p.text.trim().isEmpty ? 0 : rupeesToPaise(_p.text);
      if (i + p == 0) {
        setState(() => _err = 'Enter an amount');
        return;
      }
      if (i > widget.bal.interest) {
        setState(
          () => _err =
              'Interest is more than pending (${inr(widget.bal.interest)})',
        );
        return;
      }
      if (p > widget.bal.principal) {
        setState(
          () => _err =
              'Principal is more than outstanding (${inr(widget.bal.principal)})',
        );
        return;
      }
      Navigator.pop(context, _CollectResult(_date, i, p, _mode));
    } on FormatException {
      setState(() => _err = 'Enter valid amounts');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Collect payment', style: t.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Pending interest ${inr(widget.bal.interest)} · principal ${inr(widget.bal.principal)}',
              style: t.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _i,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: _moneyFormatters,
              onChanged: (_) => setState(() => _err = null),
              decoration: const InputDecoration(
                labelText: 'Towards interest (₹)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _p,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: _moneyFormatters,
              onChanged: (_) => setState(() => _err = null),
              decoration: const InputDecoration(
                labelText: 'Towards principal (₹)',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (widget.bal.interest > 0)
                  ActionChip(
                    label: const Text('Full interest'),
                    onPressed: () => setState(
                      () => _i.text = _fmtAmt(widget.bal.interest),
                    ),
                  ),
                if (widget.bal.principal > 0)
                  ActionChip(
                    label: const Text('Full principal'),
                    onPressed: () => setState(
                      () => _p.text = _fmtAmt(widget.bal.principal),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(fmtDate(_date)),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (d != null) setState(() => _date = d);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _mode,
                  items: const [
                    DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                    DropdownMenuItem(value: 'Bank', child: Text('Bank')),
                  ],
                  onChanged: (v) => setState(() => _mode = v!),
                ),
              ],
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _err!,
                  style: TextStyle(color: t.colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: t.colorScheme.primaryContainer.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Receiving ${inr(_amt(_i) + _amt(_p))} · left after: interest '
                '${inr((widget.bal.interest - _amt(_i)).clamp(0, 1 << 60))}, principal '
                '${inr((widget.bal.principal - _amt(_p)).clamp(0, 1 << 60))}',
                style: t.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Save collection'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({required this.label, required this.hint});
  final String label, hint;
  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.label),
    content: TextField(
      controller: _c,
      autofocus: true,
      decoration: InputDecoration(helperText: widget.hint),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          _c.text.trim().isEmpty ? null : _c.text.trim(),
        ),
        child: const Text('OK'),
      ),
    ],
  );
}

class _AdjustResult {
  _AdjustResult(this.interest, this.paise, this.reason);
  final bool interest;
  final Paise paise;
  final String reason;
}

class _AdjustDialog extends StatefulWidget {
  const _AdjustDialog();
  @override
  State<_AdjustDialog> createState() => _AdjustDialogState();
}

class _AdjustDialogState extends State<_AdjustDialog> {
  final _amt = TextEditingController();
  final _reason = TextEditingController();
  bool _interest = true;
  bool _decrease = true;
  String? _err;
  @override
  void dispose() {
    _amt.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adjust balance'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Interest')),
              ButtonSegment(value: false, label: Text('Principal')),
            ],
            selected: {_interest},
            onSelectionChanged: (s) => setState(() => _interest = s.first),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Reduce')),
              ButtonSegment(value: false, label: Text('Increase')),
            ],
            selected: {_decrease},
            onSelectionChanged: (s) => setState(() => _decrease = s.first),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amt,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _moneyFormatters,
            decoration: const InputDecoration(labelText: 'Amount (₹)'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reason,
            decoration: const InputDecoration(labelText: 'Reason (required)'),
          ),
          if (_err != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _err!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          try {
            final p = rupeesToPaise(_amt.text);
            if (p == 0 || _reason.text.trim().isEmpty) {
              setState(() => _err = 'Enter an amount and a reason');
              return;
            }
            Navigator.pop(
              context,
              _AdjustResult(_interest, _decrease ? -p : p, _reason.text.trim()),
            );
          } on FormatException {
            setState(() => _err = 'Enter a valid amount');
          }
        },
        child: const Text('Apply'),
      ),
    ],
  );
}
