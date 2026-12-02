import 'package:drift/drift.dart'
    show ComparableExpr, BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, HapticFeedback, TextInputFormatter;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/borrower_avatar.dart';
import '../../app/charts.dart';
import '../../core/finance/day.dart';
import '../../core/finance/money.dart';
import '../../data/lending.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/reports.dart';
import '../reports/reports_page.dart' show shareBytes;
import 'due_charts.dart';

class DueSheetPage extends ConsumerWidget {
  const DueSheetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final (y, m) = ref.watch(dueMonthProvider);
    final rows = ref.watch(dueSheetProvider);
    final frozen = ref.watch(dueFrozenProvider).value ?? false;
    final month = ref.read(dueMonthProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly due sheet'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Printable sheet',
            icon: const Icon(Icons.print_outlined),
            onSelected: (v) async {
              try {
                final rs = ReportService(ref.read(databaseProvider));
                final next = v == 'next';
                final i = y * 12 + (m - 1) + (next ? 1 : 0);
                final ty = i ~/ 12, tm = i % 12 + 1;
                final w = await rs.dueWorksheet(ty, tm);
                final base =
                    'Collection_sheet_$ty-${tm.toString().padLeft(2, '0')}';
                if (v == 'xlsx') {
                  await shareBytes(
                    ReportExport.xlsx(w.toTable()),
                    '$base.xlsx',
                    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                  );
                } else {
                  await shareBytes(
                    await ReportExport.dueWorksheetPdf(w),
                    '$base.pdf',
                    'application/pdf',
                  );
                }
              } catch (e) {
                if (context.mounted) showError(context, e);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'next',
                child: Text(
                  'Next month PDF (${monthNames[m % 12]} ${m == 12 ? y + 1 : y})',
                ),
              ),
              PopupMenuItem(
                value: 'shown',
                child: Text('${monthNames[m - 1]} $y PDF'),
              ),
              PopupMenuItem(
                value: 'xlsx',
                child: Text('${monthNames[m - 1]} $y Excel'),
              ),
            ],
          ),
          IconButton(
            tooltip: frozen ? 'Frozen' : 'Freeze this month',
            icon: Icon(frozen ? Icons.lock : Icons.lock_open_outlined),
            onPressed: frozen
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Freeze this month?'),
                        content: const Text(
                          'A frozen sheet keeps these figures forever, even if payments are collected later.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Freeze'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    try {
                      await ref.read(lendingProvider).freezeMonth(y, m);
                      ref.invalidate(dueSheetProvider);
                      ref.invalidate(dueFrozenProvider);
                    } catch (e) {
                      if (context.mounted) showError(context, e);
                    }
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous month',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => month.shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Semantics(
                liveRegion: true,
                child: AnimatedSwitcher(
                  duration: reduceMotion(context) ? Duration.zero : Tokens.fast,
                  child: Text(
                    '${monthNames[m - 1]} $y${frozen ? '  (frozen)' : ''}',
                    key: ValueKey('$y-$m-$frozen'),
                    style: t.textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => month.shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: rows.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) {
                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'Nothing due',
                    message: 'No pending interest or scheduled principal this month.',
                  );
                }
                return _DueBody(list: list, y: y, m: m, frozen: frozen);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Interest + principal collected (not reversed) in the month, in paise.
final dueCollectedProvider = FutureProvider.autoDispose.family<int, (int, int)>(
  (ref, ym) async {
    ref.watch(balancesProvider);
    final db = ref.watch(databaseProvider);
    final from = dayNum(DateTime.utc(ym.$1, ym.$2, 1));
    final to = dayNum(DateTime.utc(ym.$1, ym.$2 + 1, 1));
    final c = db.collections;
    final rows =
        await (db.select(c)..where(
              (t) =>
                  t.day.isBiggerOrEqualValue(from) &
                  t.day.isSmallerThanValue(to) &
                  t.reversedAt.isNull(),
            ))
            .get();
    return rows.fold<int>(0, (s, r) => s + r.interestPaise + r.principalPaise);
  },
);

class _DueBody extends ConsumerStatefulWidget {
  const _DueBody({
    required this.list,
    required this.y,
    required this.m,
    required this.frozen,
  });
  final List<DueRow> list;
  final int y, m;
  final bool frozen;
  @override
  ConsumerState<_DueBody> createState() => _DueBodyState();
}

class _DueBodyState extends ConsumerState<_DueBody> {
  String _q = '';
  final _qc = TextEditingController();
  String _filter = 'All';
  final _collapsed = <String>{};

  @override
  void dispose() {
    _qc.dispose();
    super.dispose();
  }

  Future<void> _quick(DueRow r) async {
    final res = await showModalBottomSheet<(int, int, String)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _QuickCollect(row: r),
    );
    if (res == null) return;
    try {
      await ref
          .read(lendingProvider)
          .collect(
            loanId: r.loanId,
            date: DateTime.now(),
            interestPaise: res.$1,
            principalPaise: res.$2,
            paymentMode: res.$3,
          );
      ref.invalidate(dueSheetProvider);
      HapticFeedback.mediumImpact();
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '${inr(res.$1 + res.$2)} collected from ${r.borrowerName}',
              ),
            ),
          );
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  /// Due date of [r] in the shown month (short months use the last day).
  DateTime _dueDate(DueRow r) {
    final last = DateTime(widget.y, widget.m + 1, 0).day;
    return DateTime(widget.y, widget.m, r.dueDay > last ? last : r.dueDay);
  }

  /// -1 overdue, 0 today, 1 upcoming (relative to today).
  int _state(DueRow r) {
    final n = DateTime.now();
    return _dueDate(r).compareTo(DateTime(n.year, n.month, n.day)).sign;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final q = _q.trim().toLowerCase();
    final all = widget.list;
    final counts = <String, int>{
      'All': all.length,
      'Overdue': all.where((r) => _state(r) < 0).length,
      'Today': all.where((r) => _state(r) == 0).length,
      'Upcoming': all.where((r) => _state(r) > 0).length,
    };
    final list = all.where((r) {
      if (q.isNotEmpty && !r.borrowerName.toLowerCase().contains(q)) {
        return false;
      }
      return switch (_filter) {
        'Overdue' => _state(r) < 0,
        'Today' => _state(r) == 0,
        'Upcoming' => _state(r) > 0,
        _ => true,
      };
    }).toList()..sort((a, b) => _dueDate(a).compareTo(_dueDate(b)));
    final total = all.fold<int>(0, (s, r) => s + r.totalDue);
    final collected =
        ref.watch(dueCollectedProvider((widget.y, widget.m))).value ?? 0;
    final planned = total + collected; // still due + already received
    final groups = <String, List<DueRow>>{};
    for (final r in list) {
      (groups[r.groupName ?? 'No group'] ??= []).add(r);
    }
    final keys = groups.keys.toList();
    var idx = 0;
    // Aggregates for the charts (always over the whole month, not the filter).
    var overdueAmt = 0;
    final byGroup = <String, (int, int)>{};
    for (final r in all) {
      if (_state(r) < 0) overdueAmt += r.totalDue;
      final k = r.groupName ?? 'No group';
      final o = byGroup[k] ?? (0, 0);
      byGroup[k] = (o.$1 + r.interestDue, o.$2 + r.principalDue);
    }
    final bars = [
      for (final e in byGroup.entries)
        DueGroupBar(e.key, e.value.$1, e.value.$2),
    ]..sort((a, b) => b.total.compareTo(a.total));
    final topBars = bars.take(6).toList();
    final header = <Widget>[
      Padding(
        padding: kPagePadding,
        child: FadeSlideIn(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Still to collect', style: t.textTheme.labelLarge),
                  AnimatedMoney(
                    total,
                    style: t.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${all.length} loans · ${groups.length} groups',
                    style: t.textTheme.bodySmall,
                  ),
                  if (overdueAmt > 0) ...[
                    const SizedBox(height: 10),
                    Pressable(
                      child: ActionChip(
                        avatar: Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: t.colorScheme.error,
                        ),
                        label: Text(
                          'Overdue ${inr(overdueAmt, compact: true)}',
                        ),
                        onPressed: () => setState(() => _filter = 'Overdue'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ProgressBarLabel(
                    value: planned == 0 ? 0 : collected / planned,
                    left: 'Collected ${inr(collected, compact: true)}',
                    right: planned == 0
                        ? ''
                        : '${(collected * 100 / planned).round()}%',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      DueOverview(
        collected: collected,
        pending: total - overdueAmt,
        overdue: overdueAmt,
        groups: topBars,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
          controller: _qc,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search borrower',
            isDense: true,
          ),
          onChanged: (v) => setState(() => _q = v),
        ),
      ),
      SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final f in counts.keys)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text('$f · ${counts[f]}'),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              ...header,
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No match')),
                ),
              for (final g in keys) ...[
                _GroupHeader(
                  name: g,
                  count: groups[g]!.length,
                  total: groups[g]!.fold<int>(0, (s, r) => s + r.totalDue),
                  open: q.isNotEmpty || !_collapsed.contains(g),
                  onTap: () => setState(() {
                    if (!_collapsed.remove(g)) _collapsed.add(g);
                  }),
                ),
                if (q.isNotEmpty || !_collapsed.contains(g))
                  for (final r in groups[g]!)
                    FadeSlideIn(
                      index: idx++,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push('/loans/${r.loanId}'),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                              child: Row(
                                children: [
                                  BorrowerAvatar(
                                    borrowerId: r.borrowerId,
                                    name: r.borrowerName,
                                    radius: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.borrowerName,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Due ${fmtDate(_dueDate(r))}${r.rateBp == null ? '' : ' · ${rateText(r.rateBp!)}/mo'} · interest ${inr(r.interestDue, compact: true)}'
                                          '${r.principalDue > 0 ? ' · principal ${inr(r.principalDue, compact: true)}' : ''}',
                                          style: t.textTheme.bodySmall
                                              ?.copyWith(
                                                color: t
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        if (interestBreakdown(
                                          total: r.interestDue,
                                          carried: r.carriedInterest,
                                          month: ref.watch(dueMonthProvider).$2,
                                        ).isNotEmpty)
                                          Text(
                                            'Interest = ${interestBreakdown(total: r.interestDue, carried: r.carriedInterest, month: ref.watch(dueMonthProvider).$2)}',
                                            style: t.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: t.colorScheme.tertiary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        inr(r.totalDue, compact: true),
                                        style: t.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (_state(r) < 0)
                                        Text(
                                          'Overdue',
                                          style: t.textTheme.labelSmall
                                              ?.copyWith(
                                                color: t.colorScheme.error,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        )
                                      else if (_state(r) == 0)
                                        Text(
                                          'Due today',
                                          style: t.textTheme.labelSmall
                                              ?.copyWith(
                                                color: t.colorScheme.tertiary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      if (!widget.frozen)
                                        SizedBox(
                                          height: 48,
                                          child: TextButton.icon(
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                            ),
                                            onPressed: () => _quick(r),
                                            icon: const Icon(
                                              Icons.payments_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Collect'),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.name,
    required this.count,
    required this.total,
    required this.open,
    required this.onTap,
  });
  final String name;
  final int count, total;
  final bool open;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Material(
        color: t.colorScheme.primaryContainer.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 20,
                  color: t.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$name  ·  $count',
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.titleSmall?.copyWith(
                      color: t.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                Text(
                  inr(total, compact: true),
                  style: t.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: t.colorScheme.onPrimaryContainer,
                  ),
                ),
                AnimatedRotation(
                  turns: open ? 0 : -.25,
                  duration: Tokens.fast,
                  child: Icon(
                    Icons.expand_more,
                    color: t.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final List<TextInputFormatter> _dueMoneyFmt = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,9}(\.\d{0,2})?')),
];

class _QuickCollect extends StatefulWidget {
  const _QuickCollect({required this.row});
  final DueRow row;
  @override
  State<_QuickCollect> createState() => _QuickCollectState();
}

class _QuickCollectState extends State<_QuickCollect> {
  late final _int = TextEditingController(text: _fmt(widget.row.interestDue));
  late final _prin = TextEditingController(text: _fmt(widget.row.principalDue));
  String _mode = 'Cash';
  String? _err;

  static String _fmt(int p) => p == 0
      ? ''
      : (p % 100 == 0 ? '${p ~/ 100}' : (p / 100).toStringAsFixed(2));

  @override
  void dispose() {
    _int.dispose();
    _prin.dispose();
    super.dispose();
  }

  int _live() {
    try {
      return _p(_int.text) + _p(_prin.text);
    } catch (_) {
      return 0;
    }
  }

  int _p(String v) => v.trim().isEmpty ? 0 : rupeesToPaise(v.trim());

  void _submit() {
    try {
      final i = _p(_int.text), pr = _p(_prin.text);
      if (i + pr <= 0) {
        setState(() => _err = 'Enter an amount');
        return;
      }
      Navigator.pop(context, (i, pr, _mode));
    } catch (_) {
      setState(() => _err = 'Enter a valid amount');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = widget.row;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BorrowerAvatar(
                  borrowerId: r.borrowerId,
                  name: r.borrowerName,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.borrowerName, style: t.textTheme.titleMedium),
                      Text(
                        'Due ${inr(r.totalDue)} · received today',
                        style: t.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _int,
                    inputFormatters: _dueMoneyFmt,
                    onChanged: (_) => setState(() => _err = null),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Interest ₹'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _prin,
                    inputFormatters: _dueMoneyFmt,
                    onChanged: (_) => setState(() => _err = null),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Principal ₹'),
                  ),
                ),
              ],
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _err!,
                  style: TextStyle(color: t.colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final m in const ['Cash', 'UPI', 'Bank'])
                  ChoiceChip(
                    label: Text(m),
                    selected: _mode == m,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: Text('Save collection · ${inr(_live())}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
