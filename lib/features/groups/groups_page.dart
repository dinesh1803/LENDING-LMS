import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/widgets.dart';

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
            ? const EmptyState(
                icon: Icons.folder_copy_outlined,
                title: 'No groups yet',
                message: 'Create groups like Group A or Village 1 to organise collection routes.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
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
                            subtitle: Text(
                              '${list[i].borrowerCount} borrowers',
                            ),
                            trailing: IconButton(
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
                        subtitle: Text('$ungrouped borrowers'),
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
      decoration: const InputDecoration(labelText: 'Group name'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('Save'),
      ),
    ],
  );
}
