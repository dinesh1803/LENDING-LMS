import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../core/finance/ledger.dart' show TxType;
import '../../core/finance/money.dart';
import '../../data/app_database.dart';
import '../../data/lending.dart';
import '../../data/reports.dart';
import '../../data/tables.dart';
import '../reports/reports_page.dart';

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
        return Scaffold(
          appBar: AppBar(
            title: Text('Loan #$loanId'),
            actions: [
              if (loan != null)
                PopupMenuButton<String>(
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
                        value: 'close',
                        child: Text('Close loan'),
                      ),
                  ],
                ),
            ],
          ),
          floatingActionButton: active
              ? FloatingActionButton.extended(
                  heroTag: null,
                  onPressed: () => _collect(context, ref, bal),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Collect'),
                )
              : null,
          body: ListView(
            padding: kPagePadding.copyWith(bottom: 96),
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FadeSlideIn(
                      child: _Stat(
                        'Principal',
                        bal.principal,
                        t.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FadeSlideIn(
                      index: 1,
                      child: _Stat(
                        'Pending interest',
                        bal.interest,
                        t.colorScheme.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (loan != null)
                Card(
                  child: ListTile(
                    title: Text(active ? 'Active' : 'Closed'),
                    subtitle: Text(
                      'Started ${fmtDay(loan.startDay)} · due day ${loan.dueDay} · '
                      'interest posted up to ${fmtDay(loan.accruedThroughDay)}',
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Ledger', style: t.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (ledger.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No entries',
                ),
              for (final (i, e) in ledger.indexed)
                FadeSlideIn(
                  index: i,
                  child: _LedgerTile(
                    e,
                    struck:
                        reversed.contains(e.id) ||
                        e.type == TxType.reversal.index,
                  ),
                ),
              if (colls.any((c) => c.reversedAt == null)) ...[
                const SizedBox(height: 16),
                Text('Collections', style: t.textTheme.titleMedium),
                for (final c in colls.where((c) => c.reversedAt == null))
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
      await ref
          .read(lendingProvider)
          .collect(
            loanId: loanId,
            date: res.date,
            interestPaise: res.interest,
            principalPaise: res.principal,
            paymentMode: res.mode,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Collection saved')));
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.textTheme.labelMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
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
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile(this.e, {required this.struck});
  final LedgerEntry e;
  final bool struck;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final type = TxType.values[e.type];
    final isCredit =
        type == TxType.interestCollection || type == TxType.principalRepayment;
    final style = struck
        ? TextStyle(
            decoration: TextDecoration.lineThrough,
            color: t.colorScheme.outline,
          )
        : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        isCredit ? Icons.south_west : Icons.north_east,
        color: struck
            ? t.colorScheme.outline
            : (isCredit ? t.colorScheme.primary : t.colorScheme.tertiary),
      ),
      title: Text(_typeLabels[type]!, style: style),
      subtitle: Text(
        '${fmtDay(e.effectiveDay)}${e.note == null ? '' : ' · ${e.note}'}',
      ),
      trailing: Text(inr(e.amountPaise), style: style),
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
              decoration: const InputDecoration(
                labelText: 'Towards principal (₹)',
              ),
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
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Padding(
                  padding: EdgeInsets.all(12),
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
