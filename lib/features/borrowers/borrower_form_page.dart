import 'package:flutter/services.dart';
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
  final _formKey = GlobalKey<FormState>();
  int? _groupId;
  bool _dirty = false;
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
          _dirty = false;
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

  static final _digits = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ \-]')),
    LengthLimitingTextInputFormatter(15),
  ];

  String? _phone(String? v) {
    final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (d.isEmpty) return null;
    return d.length < 10 ? 'Enter at least 10 digits' : null;
  }

  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes on this form.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep editing')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Discard')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _dirty = false;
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
        setState(() {
          _saving = false;
          _dirty = true;
        });
        showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(activeGroupsProvider).value ?? const [];
    final gap = const SizedBox(height: 14);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmDiscard()) {
          setState(() => _dirty = false);
          nav.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.borrowerId == null ? 'New borrower' : 'Edit borrower',
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              onPressed: _saving || _loading ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(_saving ? 'Saving…' : 'Save'),
            ),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onChanged: () => _dirty = true,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    TextFormField(
                      controller: _name,
                      autofocus: widget.borrowerId == null,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      maxLength: 120,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'[\n\t]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Name *',
                        counterText: '',
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Name is required'
                          : null,
                    ),
                    gap,
                    TextFormField(
                      controller: _mobile,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: _digits,
                      decoration: const InputDecoration(
                        labelText: 'Mobile',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: _phone,
                    ),
                    gap,
                    TextFormField(
                      controller: _alt,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: _digits,
                      decoration: const InputDecoration(
                        labelText: 'Alternate mobile',
                        prefixIcon: Icon(Icons.phone_forwarded_outlined),
                      ),
                      validator: _phone,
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
                      onChanged: (v) => setState(() {
                        _groupId = v;
                        _dirty = true;
                      }),
                    ),
                    gap,
                    TextFormField(
                      controller: _address,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.streetAddress,
                      decoration: const InputDecoration(labelText: 'Address'),
                    ),
                    gap,
                    TextFormField(
                      controller: _notes,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }
}
