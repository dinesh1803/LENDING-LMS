import 'package:animations/animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../data/app_database.dart' show Borrower;
import '../../data/repositories.dart';
import '../../data/tables.dart';

class BorrowerListPage extends ConsumerStatefulWidget {
  const BorrowerListPage({super.key});
  @override
  ConsumerState<BorrowerListPage> createState() => _State();
}

class _State extends ConsumerState<BorrowerListPage> {
  final _scroll = ScrollController();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(borrowerFilterProvider);
    final notifier = ref.read(borrowerFilterProvider.notifier);
    final rows = ref.watch(borrowersProvider);
    final groups = ref.watch(activeGroupsProvider).value ?? const [];
    final archived = filter.status == BorrowerStatus.archived;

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
              decoration: const InputDecoration(
                hintText: 'Search name, mobile or B-0001',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: notifier.setQuery,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: kPagePadding,
              children: [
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
              data: (list) => list.isEmpty
                  ? EmptyState(
                      icon: Icons.people_outline,
                      title: filter.query.isEmpty
                          ? 'No borrowers yet'
                          : 'No matches',
                      message: filter.query.isEmpty
                          ? 'Add your first borrower to get started.'
                          : 'Try a different name, mobile or ID.',
                    )
                  : ListView.separated(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => FadeSlideIn(
                        key: ValueKey(list[i].borrower.id),
                        index: i,
                        child: _BorrowerTile(row: list[i]),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _BorrowerTile extends StatelessWidget {
  const _BorrowerTile({required this.row});
  final BorrowerRow row;

  @override
  Widget build(BuildContext context) {
    final b = row.borrower;
    final t = Theme.of(context);
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 320),
      closedElevation: 0,
      openElevation: 0,
      closedColor: t.colorScheme.surfaceContainerLow,
      openColor: t.colorScheme.surface,
      middleColor: t.colorScheme.surface,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: t.colorScheme.outlineVariant.withValues(alpha: .5),
        ),
      ),
      closedBuilder: (_, open) => ListTile(
        onTap: open,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Avatar(name: b.name),
        title: Text(
          b.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            row.code,
            if (row.groupName != null) row.groupName!,
            if (b.mobile != null) b.mobile!,
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
      openBuilder: (_, _) => BorrowerDetailPage(borrowerId: b.id),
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
              Center(child: Avatar(name: b.name, radius: 44)),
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
                        label: const Text('WhatsApp reminder'),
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
