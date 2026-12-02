import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/charts.dart';
import '../../app/providers.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/tables.dart';
import '../borrowers/borrower_list_page.dart' show borrowerLoanInfoProvider;

class _GroupTotals {
  const _GroupTotals(this.outstanding, this.overdue);
  final int outstanding, overdue;
}

/// groupId (null = ungrouped) -> outstanding total and overdue borrower count.
final _groupTotalsProvider =
    StreamProvider.autoDispose<Map<int?, _GroupTotals>>((ref) async* {
  final db = ref.watch(databaseProvider);
  final infos = ref.watch(borrowerLoanInfoProvider).value ?? const {};
  final now = DateTime.now();
  await for (final bs in (db.select(db.borrowers)
        ..where((b) => b.status.equals(BorrowerStatus.active.index)))
      .watch()) {
    final out = <int?, int>{}, od = <int?, int>{};
    for (final b in bs) {
      final i = infos[b.id];
      if (i == null) continue;
      out[b.groupId] = (out[b.groupId] ?? 0) + i.outstanding;
      if (i.overdueOn(now)) od[b.groupId] = (od[b.groupId] ?? 0) + 1;
    }
    yield {for (final k in out.keys) k: _GroupTotals(out[k]!, od[k] ?? 0)};
  }
});

class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    int? id,
    String? current,
  }) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _GroupNameDialog(id: id, current: current),
    );
    if (name == null) return;
    try {
      final repo = ref.read(groupRepoProvider);
      if (id == null) {
        await repo.create(name);
      } else {
        await repo.rename(id, name);
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupSummariesProvider);
    final ungrouped = ref.watch(ungroupedCountProvider).value ?? 0;
    final totals = ref.watch(_groupTotalsProvider).value ?? const {};
    final maxOut = totals.values.fold<int>(0, (m, t) => t.outstanding > m ? t.outstanding : m);
    final t = Theme.of(context);
    Widget stats(int count, _GroupTotals? g) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$count ${count == 1 ? 'borrower' : 'borrowers'}'
            '${g == null ? '' : ' · ${inr(g.outstanding, compact: true)} outstanding'}'),
        if (g != null && maxOut > 0) ...[
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: g.outstanding / maxOut,
              minHeight: 5,
            ),
          ),
        ],
        if (g != null && g.overdue > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${g.overdue} overdue',
                style: TextStyle(color: t.colorScheme.error, fontSize: 12)),
          ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Group'),
      ),
      body: groups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty && ungrouped == 0
            ? EmptyState(
                icon: Icons.folder_copy_outlined,
                title: 'No groups yet',
                message: 'Create groups like Group A or Village 1 to organise collection routes.',
                action: FilledButton.icon(
                  onPressed: () => _edit(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Create a group'),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  if (totals.values.any((g) => g.outstanding > 0))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ChartCard(
                        title: 'Share of outstanding',
                        subtitle: inr(
                          totals.values.fold<int>(0, (s, g) => s + g.outstanding),
                        ),
                        child: DonutChart(slices: [
                          for (final g in list)
                            if (totals[g.group.id] != null)
                              (g.group.name, totals[g.group.id]!.outstanding),
                          if (totals[null] != null) ('Ungrouped', totals[null]!.outstanding),
                        ]..sort((a, b) => b.$2.compareTo(a.$2))),
                      ),
                    ),
                  for (var i = 0; i < list.length; i++)
                    FadeSlideIn(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(Icons.folder_outlined),
                            title: Text(
                              list[i].group.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            isThreeLine: true,
                            subtitle: stats(
                              list[i].borrowerCount,
                              totals[list[i].group.id],
                            ),
                            trailing: IconButton(
                              tooltip: 'Rename group',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(
                                context,
                                ref,
                                id: list[i].group.id,
                                current: list[i].group.name,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (ungrouped > 0)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.folder_off_outlined),
                        title: const Text('Ungrouped'),
                        isThreeLine: true,
                        subtitle: stats(ungrouped, totals[null]),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _GroupNameDialog extends StatefulWidget {
  const _GroupNameDialog({this.id, this.current});
  final int? id;
  final String? current;
  @override
  State<_GroupNameDialog> createState() => _GroupNameDialogState();
}

class _GroupNameDialogState extends State<_GroupNameDialog> {
  late final _c = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.id == null ? 'New group' : 'Rename group'),
    content: TextField(
      controller: _c,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      maxLength: 60,
      onSubmitted: (v) {
        if (v.trim().isNotEmpty) Navigator.pop(context, v);
      },
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(labelText: 'Group name', counterText: ''),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _c.text.trim().isEmpty ? null : () => Navigator.pop(context, _c.text),
        child: const Text('Save'),
      ),
    ],
  );
}
