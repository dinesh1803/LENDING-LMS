import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../data/importer.dart';

class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});
  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  ImportPreview? _preview;
  ImportResult? _result;
  bool _busy = false;
  bool _rolledBack = false;
  bool _onlyIssues = false;

  ImportService get _svc => ImportService(ref.read(databaseProvider));

  Future<void> _template() async {
    final dir = await getTemporaryDirectory();
    final f = await ImportService.writeTemplate(
      '${dir.path}/lending_import_template.xlsx',
    );
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path)], text: 'Import template'),
    );
  }

  Future<void> _pick() async {
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );
      final path = picked.isEmpty ? null : picked.first.path;
      if (path == null) return;
      final table = ImportService.readXlsx(await File(path).readAsBytes());
      final p = await _svc.preview(table);
      if (mounted)
        setState(() {
          _preview = p;
          _result = null;
          _rolledBack = false;
          _onlyIssues = false;
        });
    } catch (e) {
      if (mounted) showError(context, 'Could not read that file: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _commit() async {
    final p = _preview!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Import now?'),
        content: Text(
          '${p.good.length} borrowers with ${inr(p.totalPrincipal)} principal and '
          '${inr(p.totalInterest)} pending interest will be added. You can undo this import afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      final r = await _svc.commit(p);
      if (mounted)
        setState(() {
          _result = r;
          _preview = null;
        });
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rollback() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Undo this import?'),
        content: const Text(
          'Imported balances are reversed, their loans closed and the borrowers archived. Records stay in the ledger for audit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Undo import'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _svc.rollback(_result!.batchId);
      if (mounted) setState(() => _rolledBack = true);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _preview;
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Import from Excel')),
      body: ListView(
        padding: kPagePadding,
        children: [
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          _steps(p, r),
          const SizedBox(height: 8),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('One row per borrower loan'),
            subtitle: Text(
              'Columns: ${'Name, Mobile, Group, Principal, Pending Interest, Rate %, Due Day, Balance Date'}. '
              'Principal and pending interest are opening balances as of Balance Date.',
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _template,
                icon: const Icon(Icons.download),
                label: const Text('Template'),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _pick,
                icon: const Icon(Icons.upload_file),
                label: const Text('Choose .xlsx'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (r != null) _resultCard(r),
          if (p != null) ..._previewWidgets(p),
        ],
      ),
    );
  }

  Widget _steps(ImportPreview? p, ImportResult? r) {
    final cur = r != null ? 3 : (p != null ? 2 : 0);
    const labels = ['Template', 'Choose file', 'Review', 'Done'];
    final t = Theme.of(context);
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Divider(
                color: i <= cur ? t.colorScheme.primary : t.colorScheme.outlineVariant,
              ),
            ),
          Column(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor:
                    i <= cur ? t.colorScheme.primary : t.colorScheme.surfaceContainerHighest,
                foregroundColor:
                    i <= cur ? t.colorScheme.onPrimary : t.colorScheme.onSurfaceVariant,
                child: i < cur
                    ? const Icon(Icons.check, size: 15)
                    : Text('${i + 1}', style: const TextStyle(fontSize: 12)),
              ),
              const SizedBox(height: 4),
              Text(labels[i], style: t.textTheme.labelSmall),
            ],
          ),
        ],
      ],
    );
  }

  Widget _resultCard(ImportResult r) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _rolledBack ? 'Import undone' : 'Import complete',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Borrowers: ${r.borrowers}\nPrincipal: ${inr(r.principal)}\nPending interest: ${inr(r.interest)}\n'
            'Batch: ${r.batchId}',
          ),
          const SizedBox(height: 4),
          const Text('Check these totals against your notebook.'),
          if (!_rolledBack)
            TextButton(
              onPressed: _rollback,
              child: const Text('Undo this import'),
            ),
        ],
      ),
    ),
  );

  List<Widget> _previewWidgets(ImportPreview p) => [
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${p.good.length} ready · ${p.duplicates} already exist · ${p.errors} with errors',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Principal ${inr(p.totalPrincipal)} · Pending interest ${inr(p.totalInterest)}',
            ),
          ],
        ),
      ),
    ),
    if (p.errors > 0)
      Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            '${p.errors} row${p.errors == 1 ? '' : 's'} have errors and will be skipped. '
            'Fix them in the sheet and choose the file again, or import the rest.',
            style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
          ),
        ),
      ),
    if (p.errors > 0 || p.duplicates > 0)
      SwitchListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: const Text('Show only rows needing attention'),
        value: _onlyIssues,
        onChanged: (v) => setState(() => _onlyIssues = v),
      ),
    FilledButton(
      onPressed: _busy || p.good.isEmpty ? null : _commit,
      child: Text('Import ${p.good.length} rows'),
    ),
    const SizedBox(height: 8),
    for (final row in p.rows.where((r) => !_onlyIssues || !r.ok))
      ListTile(
        dense: true,
        leading: Icon(
          row.error != null
              ? Icons.error_outline
              : row.duplicate
              ? Icons.content_copy
              : Icons.check_circle_outline,
          color: row.error != null ? Theme.of(context).colorScheme.error : null,
        ),
        title: Text('Row ${row.line}: ${row.name}'),
        subtitle: Text(
          row.error ??
              (row.duplicate
                  ? 'Already exists, will be skipped'
                  : '${inr(row.principal)} + ${inr(row.pendingInterest)} interest'),
        ),
      ),
  ];
}
