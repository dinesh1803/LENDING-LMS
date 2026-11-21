import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';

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
                onPressed: () => month.shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${monthNames[m - 1]} $y${frozen ? '  (frozen)' : ''}',
                style: t.textTheme.titleMedium,
              ),
              IconButton(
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
                final total = list.fold<int>(0, (s, r) => s + r.totalDue);
                String? last;
                final children = <Widget>[
                  Padding(
                    padding: kPagePadding,
                    child: FadeSlideIn(
                      child: Card(
                        child: ListTile(
                          title: Row(
                            children: [
                              const Text('Total due '),
                              AnimatedMoney(
                                total,
                                style: t.textTheme.titleMedium,
                              ),
                            ],
                          ),
                          subtitle: Text('${list.length} loans'),
                        ),
                      ),
                    ),
                  ),
                ];
                var n = 0;
                for (final r in list) {
                  final idx = n++;
                  final g = r.groupName ?? 'No group';
                  if (g != last) {
                    last = g;
                    children.add(
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          g,
                          style: t.textTheme.titleSmall?.copyWith(
                            color: t.colorScheme.primary,
                          ),
                        ),
                      ),
                    );
                  }
                  children.add(
                    FadeSlideIn(
                      index: idx,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Avatar(name: r.borrowerName, radius: 20),
                            title: Text(
                              r.borrowerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Due ${r.dueDay} · interest ${inr(r.interestDue)}'
                              '${r.principalDue > 0 ? ' · principal ${inr(r.principalDue)}' : ''}',
                            ),
                            trailing: Text(
                              inr(r.totalDue),
                              style: t.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onTap: () => context.push('/loans/${r.loanId}'),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return ListView(children: children);
              },
            ),
          ),
        ],
      ),
    );
  }
}
