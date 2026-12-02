import 'package:animations/animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/providers.dart';
import '../../app/borrower_avatar.dart';
import '../../app/widgets.dart';
import 'borrower_files.dart';
import '../../data/app_database.dart' show Borrower;

import '../../data/repositories.dart';
import '../../data/tables.dart';

/// Per-borrower aggregate of active loans, derived from loans + balances.
class BorrowerLoanInfo {
  const BorrowerLoanInfo({
    this.principal = 0,
    this.interest = 0,
    this.loans = 0,
    this.dueDay,
  });
  final int principal, interest, loans;
  final int? dueDay; // earliest due day among active loans
  int get outstanding => principal + interest;

  static int _clamp(int y, int m, int d) {
    final last = DateTime(y, m + 1, 0).day;
    return d > last ? last : d;
  }

  /// Interest is pending and this month's due day has already passed.
  bool overdueOn(DateTime now) =>
      interest > 0 && dueDay != null && _clamp(now.year, now.month, dueDay!) < now.day;

  DateTime? nextDue(DateTime now) {
    if (dueDay == null) return null;
    var d = DateTime(now.year, now.month, _clamp(now.year, now.month, dueDay!));
    if (d.isBefore(DateTime(now.year, now.month, now.day))) {
      d = DateTime(now.year, now.month + 1, _clamp(now.year, now.month + 1, dueDay!));
    }
    return d;
  }
}

/// borrowerId -> aggregate of that borrower's active loans.
final borrowerLoanInfoProvider =
    StreamProvider<Map<int, BorrowerLoanInfo>>((ref) async* {
  final db = ref.watch(databaseProvider);
  final bals = ref.watch(balancesProvider).value ?? const {};
  await for (final loans in (db.select(db.loans)
        ..where((l) => l.status.equals(LoanStatus.active.index)))
      .watch()) {
    final m = <int, BorrowerLoanInfo>{};
    for (final l in loans) {
      final o = m[l.borrowerId] ?? const BorrowerLoanInfo();
      final b = bals[l.id];
      m[l.borrowerId] = BorrowerLoanInfo(
        principal: o.principal + (b?.principal ?? 0),
        interest: o.interest + (b?.interest ?? 0),
        loans: o.loans + 1,
        dueDay: o.dueDay == null || l.dueDay < o.dueDay! ? l.dueDay : o.dueDay,
      );
    }
    yield m;
  }
});

class _Summary {
  const _Summary([this.withDues = 0, this.outstanding = 0, this.overdue = 0, this.maxOut = 0]);
  final int withDues, outstanding, overdue, maxOut;
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip(this.s);
  final _Summary s;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget cell(String label, Widget value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          value,
          Text(label,
              style: t.textTheme.labelSmall
                  ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
    final bold = t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: t.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Tokens.radiusSm),
          border: Border.all(color: t.colorScheme.outlineVariant.withValues(alpha: .5)),
        ),
        child: Row(
          children: [
            cell('With dues', CountUpText(s.withDues, style: bold)),
            cell('Outstanding', Text(inr(s.outstanding, compact: true), style: bold)),
            cell(
              'Overdue',
              CountUpText(s.overdue,
                  style: bold?.copyWith(
                      color: s.overdue > 0 ? t.colorScheme.error : null)),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Quick { all, overdue, withDues }

class BorrowerListPage extends ConsumerStatefulWidget {
  const BorrowerListPage({super.key});
  @override
  ConsumerState<BorrowerListPage> createState() => _State();
}

class _State extends ConsumerState<BorrowerListPage> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  _Quick _quick = _Quick.all;
  Map<int, BorrowerLoanInfo>? _sumFor;
  _Summary _sum = const _Summary();
  int _sumDay = -1;

  /// O(n) once per ledger change (or day change), not per rebuild.
  _Summary _summary(Map<int, BorrowerLoanInfo> infos, DateTime now) {
    if (!identical(_sumFor, infos) || _sumDay != now.day) {
      var out = 0, od = 0, mx = 0, withLoans = 0;
      for (final i in infos.values) {
        if (i.outstanding <= 0) continue;
        withLoans++;
        out += i.outstanding;
        if (i.outstanding > mx) mx = i.outstanding;
        if (i.overdueOn(now)) od++;
      }
      _sum = _Summary(withLoans, out, od, mx);
      _sumFor = infos;
      _sumDay = now.day;
    }
    return _sum;
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        final f = ref.read(borrowerFilterProvider);
        final n = ref.read(borrowersProvider).value?.length ?? 0;
        if (n >= f.limit) ref.read(borrowerFilterProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(borrowerFilterProvider);
    final notifier = ref.read(borrowerFilterProvider.notifier);
    final rows = ref.watch(borrowersProvider);
    final groups = ref.watch(activeGroupsProvider).value ?? const [];
    final archived = filter.status == BorrowerStatus.archived;
    final infos = ref.watch(borrowerLoanInfoProvider).value ?? const {};
    final now = DateTime.now();
    final sum = _summary(infos, now);
    List<BorrowerRow> visible(List<BorrowerRow> l) => switch (_quick) {
      _Quick.all => l,
      _Quick.overdue =>
        l.where((r) => infos[r.borrower.id]?.overdueOn(now) ?? false).toList(),
      _Quick.withDues =>
        l.where((r) => (infos[r.borrower.id]?.outstanding ?? 0) > 0).toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(archived ? 'Archived borrowers' : 'Borrowers'),
        actions: [
          IconButton(
            tooltip: archived ? 'Show active' : 'Show archived',
            icon: Icon(archived ? Icons.people : Icons.inventory_2_outlined),
            onPressed: () => notifier.setStatus(
              archived ? BorrowerStatus.active : BorrowerStatus.archived,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => context.push('/borrowers/new'),
        icon: const Icon(Icons.person_add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search name, mobile or B-0001',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          notifier.setQuery('');
                        },
                      ),
              ),
              onChanged: notifier.setQuery,
            ),
          ),
          if (!archived && sum.withDues > 0) _SummaryStrip(sum),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: kPagePadding,
              children: [
                _chip('Overdue', _quick == _Quick.overdue, () => setState(() =>
                    _quick = _quick == _Quick.overdue ? _Quick.all : _Quick.overdue),
                    icon: Icons.warning_amber_rounded),
                _chip('With dues', _quick == _Quick.withDues, () => setState(() =>
                    _quick = _quick == _Quick.withDues ? _Quick.all : _Quick.withDues),
                    icon: Icons.currency_rupee),
                const SizedBox(width: 4),
                _chip(
                  'All',
                  filter.group.kind == 0,
                  () => notifier.setGroup(const GroupFilter.any()),
                ),
                _chip(
                  'Ungrouped',
                  filter.group.kind == 1,
                  () => notifier.setGroup(const GroupFilter.ungrouped()),
                ),
                for (final g in groups)
                  _chip(
                    g.name,
                    filter.group.kind == 2 && filter.group.groupId == g.id,
                    () => notifier.setGroup(GroupFilter.group(g.id)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: rows.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (all) {
                final list = visible(all);
                final more = all.length >= filter.limit;
                if (_quick != _Quick.all && more && list.length < 12) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) notifier.loadMore();
                  });
                }
                if (list.isEmpty && !(_quick != _Quick.all && more)) {
                  final searching = filter.query.isNotEmpty || _quick != _Quick.all;
                  return EmptyState(
                    icon: searching ? Icons.search_off : Icons.people_outline,
                    title: searching ? 'No matches' : 'No borrowers yet',
                    message: searching
                        ? 'Try a different name, mobile or ID, or clear the filters.'
                        : 'Add your first borrower to get started.',
                    action: searching
                        ? OutlinedButton(
                            onPressed: () {
                              _search.clear();
                              notifier.setQuery('');
                              setState(() => _quick = _Quick.all);
                            },
                            child: const Text('Clear filters'),
                          )
                        : FilledButton.icon(
                            onPressed: () => context.push('/borrowers/new'),
                            icon: const Icon(Icons.person_add),
                            label: const Text('Add borrower'),
                          ),
                  );
                }
                return ListView.separated(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length + (more ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => i >= list.length
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : FadeSlideIn(
                          key: ValueKey(list[i].borrower.id),
                          index: i,
                          child: _BorrowerTile(
                            row: list[i],
                            info: infos[list[i].borrower.id],
                            maxOutstanding: sum.maxOut,
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap,
          {IconData? icon}) =>
      Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 16),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _BorrowerTile extends StatelessWidget {
  const _BorrowerTile({required this.row, this.info, this.maxOutstanding = 0});
  final BorrowerRow row;
  final int maxOutstanding;
  final BorrowerLoanInfo? info;

  @override
  Widget build(BuildContext context) {
    final b = row.borrower;
    final t = Theme.of(context);
    final now = DateTime.now();
    final overdue = info?.overdueOn(now) ?? false;
    final out = info?.outstanding ?? 0;
    final next = info?.nextDue(now);
    final accent = overdue ? t.colorScheme.error : t.colorScheme.outlineVariant;
    final tile = OpenContainer(
      transitionDuration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      closedElevation: 0,
      openElevation: 0,
      closedColor: t.colorScheme.surfaceContainerLow,
      openColor: t.colorScheme.surface,
      middleColor: t.colorScheme.surface,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: accent.withValues(alpha: overdue ? .8 : .5),
          width: overdue ? 1.5 : 1,
        ),
      ),
      closedBuilder: (_, open) => ListTile(
        onTap: open,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: BorrowerAvatar(borrowerId: b.id, name: b.name),
        title: Text(
          b.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                row.code,
                if (row.groupName != null) row.groupName!,
                if (b.mobile != null) b.mobile!,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (out > 0 && maxOutstanding > 0)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (out / maxOutstanding).clamp(0.0, 1.0),
                    minHeight: 3,
                    color: overdue ? t.colorScheme.error : null,
                  ),
                ),
              ),
          ],
        ),
        trailing: out == 0 && next == null
            ? const Icon(Icons.chevron_right)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (out > 0)
                    Text(
                      inr(out, compact: true),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  if (next != null)
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: overdue
                            ? t.colorScheme.errorContainer
                            : t.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        overdue ? 'Overdue' : 'Due ${next.day}/${next.month}',
                        style: t.textTheme.labelSmall?.copyWith(
                          color: overdue
                              ? t.colorScheme.onErrorContainer
                              : t.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
      ),
      openBuilder: (_, _) => BorrowerDetailPage(borrowerId: b.id),
    );
    final mobile = b.mobile;
    if (mobile == null || mobile.trim().isEmpty) return tile;
    Widget bg(Color c, IconData i, Alignment a) => Container(
      decoration: BoxDecoration(
        color: c.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: a,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(i, color: c),
    );
    return Dismissible(
      key: ValueKey('swipe-${b.id}'),
      background: bg(t.colorScheme.primary, Icons.call, Alignment.centerLeft),
      secondaryBackground:
          bg(const Color(0xFF25A244), Icons.chat, Alignment.centerRight),
      confirmDismiss: (dir) async {
        final num = mobile.replaceAll(RegExp(r'[^0-9+]'), '');
        if (dir == DismissDirection.startToEnd) {
          await launchUrl(Uri.parse('tel:$num'));
        } else {
          var n = num.replaceAll('+', '');
          if (n.length == 10) n = '91$n';
          final ok = await launchUrl(Uri.parse('https://wa.me/$n'),
              mode: LaunchMode.externalApplication);
          if (!ok && context.mounted) showError(context, 'Could not open WhatsApp');
        }
        return false;
      },
      child: tile,
    );
  }
}

class BorrowerDetailPage extends ConsumerWidget {
  const BorrowerDetailPage({super.key, required this.borrowerId});
  final int borrowerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(borrowerRepoProvider);
    // Re-read when the list stream emits (edits/archives).
    ref.watch(borrowersProvider);
    return FutureBuilder(
      future: repo.byId(borrowerId),
      builder: (context, snap) {
        final b = snap.data;
        if (b == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final archived = b.status == BorrowerStatus.archived;
        final t = Theme.of(context);
        Widget info(IconData i, String label, String? v) => v == null
            ? const SizedBox.shrink()
            : ListTile(leading: Icon(i), title: Text(v), subtitle: Text(label));
        return Scaffold(
          appBar: AppBar(
            title: Text(borrowerCode(b.id)),
            actions: [
              IconButton(
                tooltip: 'Statement',
                icon: const Icon(Icons.receipt_long_outlined),
                onPressed: () => context.push('/reports/statement/${b.id}'),
              ),
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/borrowers/${b.id}/edit'),
              ),
              IconButton(
                tooltip: archived ? 'Restore' : 'Archive',
                icon: Icon(
                  archived ? Icons.unarchive_outlined : Icons.archive_outlined,
                ),
                onPressed: () async {
                  await repo.setStatus(
                    b.id,
                    archived ? BorrowerStatus.active : BorrowerStatus.archived,
                  );
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: kPagePadding,
            children: [
              const SizedBox(height: 12),
              Center(child: BorrowerPhoto(borrowerId: b.id, name: b.name)),
              const SizedBox(height: 12),
              Center(child: Text(b.name, style: t.textTheme.headlineSmall)),
              if (archived)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Chip(label: Text('Archived')),
                  ),
                ),
              const SizedBox(height: 16),
              if (b.mobile != null)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            launchUrl(Uri.parse('tel:${b.mobile}')),
                        icon: const Icon(Icons.call),
                        label: const Text('Call'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _whatsapp(context, ref, b),
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp'),
                      ),
                    ),
                  ],
                ),
              info(Icons.phone_outlined, 'Mobile', b.mobile),
              info(
                Icons.phone_forwarded_outlined,
                'Alternate mobile',
                b.alternateMobile,
              ),
              info(Icons.home_outlined, 'Address', b.address),
              info(Icons.notes_outlined, 'Notes', b.notes),
              const SizedBox(height: 16),
              _LoansSection(borrowerId: b.id, archived: archived),
              const SizedBox(height: 16),
              DocumentsSection(borrowerId: b.id),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _whatsapp(BuildContext context, WidgetRef ref, Borrower b) async {
  final loans = await ref.read(lendingProvider).watchLoansOf(b.id).first;
  final bal = ref.read(balancesProvider).value ?? const {};
  var p = 0, i = 0;
  for (final l in loans) {
    p += bal[l.id]?.principal ?? 0;
    i += bal[l.id]?.interest ?? 0;
  }
  var num = (b.mobile ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (num.length == 10)
    num = '91$num'; // assume India for bare 10-digit numbers
  final text =
      'Hello ${b.name}, this is a reminder from me. Your pending interest is ${inr(i)} and '
      'outstanding principal is ${inr(p)} (total ${inr(p + i)}). Please pay at your earliest. Thank you.';
  final ok = await launchUrl(
    Uri.parse('https://wa.me/$num?text=${Uri.encodeComponent(text)}'),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) showError(context, 'Could not open WhatsApp');
}

class _LoansSection extends ConsumerWidget {
  const _LoansSection({required this.borrowerId, required this.archived});
  final int borrowerId;
  final bool archived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final loans = ref.watch(loansOfProvider(borrowerId)).value ?? const [];
    final bals = ref.watch(balancesProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Loans', style: t.textTheme.titleMedium)),
            if (!archived)
              FilledButton.tonalIcon(
                onPressed: () =>
                    context.push('/borrowers/$borrowerId/loans/new'),
                icon: const Icon(Icons.add),
                label: const Text('New loan'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (loans.isEmpty)
          Text(
            'No loans yet.',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        for (final (i, l) in loans.indexed)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => context.push('/loans/${l.id}'),
                  title: Text(
                    'Loan #${l.id}${l.status == LoanStatus.closed.index ? ' · closed' : ''}',
                  ),
                  subtitle: Text(
                    'Principal ${inr(bals[l.id]?.principal ?? 0)} · interest ${inr(bals[l.id]?.interest ?? 0)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
