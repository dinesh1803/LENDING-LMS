import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/widgets.dart';

class BorrowerFormPage extends ConsumerStatefulWidget {
  const BorrowerFormPage({super.key, this.borrowerId});
  final int? borrowerId;
  @override
  ConsumerState<BorrowerFormPage> createState() => _FormState();
}

class _FormState extends ConsumerState<BorrowerFormPage> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _alt = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  int? _groupId;
  bool _loading = false, _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.borrowerId;
    if (id != null) {
      _loading = true;
      ref.read(borrowerRepoProvider).byId(id).then((b) {
        if (!mounted || b == null) return;
        setState(() {
          _name.text = b.name;
          _mobile.text = b.mobile ?? '';
          _alt.text = b.alternateMobile ?? '';
          _address.text = b.address ?? '';
          _notes.text = b.notes ?? '';
          _groupId = b.groupId;
          _loading = false;
        });
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _mobile, _alt, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = ref.read(borrowerRepoProvider);
    try {
      if (widget.borrowerId == null) {
        await repo.create(
          name: _name.text,
          mobile: _mobile.text,
          alternateMobile: _alt.text,
          address: _address.text,
          notes: _notes.text,
          groupId: _groupId,
        );
      } else {
        await repo.update(
          widget.borrowerId!,
          name: _name.text,
          mobile: _mobile.text,
          alternateMobile: _alt.text,
          address: _address.text,
          notes: _notes.text,
          groupId: _groupId,
        );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(activeGroupsProvider).value ?? const [];
    final gap = const SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.borrowerId == null ? 'New borrower' : 'Edit borrower',
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name *'),
                ),
                gap,
                TextField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile'),
                ),
                gap,
                TextField(
                  controller: _alt,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Alternate mobile',
                  ),
                ),
                gap,
                DropdownButtonFormField<int?>(
                  initialValue: groups.any((g) => g.id == _groupId)
                      ? _groupId
                      : null,
                  decoration: const InputDecoration(labelText: 'Group'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('No group'),
                    ),
                    for (final g in groups)
                      DropdownMenuItem(value: g.id, child: Text(g.name)),
                  ],
                  onChanged: (v) => setState(() => _groupId = v),
                ),
                gap,
                TextField(
                  controller: _address,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                gap,
                TextField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(_saving ? 'Saving…' : 'Save'),
                ),
              ],
            ),
    );
  }
}
