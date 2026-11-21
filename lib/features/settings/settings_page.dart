import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../data/auto_backup.dart';
import '../../data/backup.dart';
import '../security/pin_store.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _pin = PinStore();
  bool _pinSet = false, _busy = false;

  @override
  void initState() {
    super.initState();
    _pin.isSet.then((v) => mounted ? setState(() => _pinSet = v) : null);
  }

  Future<String?> _ask(String title, String label, {bool confirm = false}) =>
      showDialog<String>(
        context: context,
        builder: (_) =>
            _SecretDialog(title: title, label: label, confirm: confirm),
      );

  Future<void> _backup() async {
    final pass = await _ask(
      'Backup passphrase',
      'Passphrase (min 8 characters)',
      confirm: true,
    );
    if (pass == null) return;
    setState(() => _busy = true);
    try {
      final f = await BackupService(ref.read(databaseProvider))
          .createBackup(pass);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(f.path)], text: 'Lending backup'),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _autoSetup() async {
    final auto = AutoBackup();
    final isOn = await auto.enabled;
    if (!mounted) return;
    if (isOn) {
      final off = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Turn off automatic backup?'),
          content: const Text(
            'Without it, losing or resetting this phone loses all your records.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep on'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Turn off'),
            ),
          ],
        ),
      );
      if (off == true) {
        await auto.disable();
        ref.invalidate(backupHealthProvider);
        if (mounted) setState(() {});
      }
      return;
    }
    final pass = await _ask(
      'Backup passphrase',
      'Passphrase (min 8 characters)',
      confirm: true,
    );
    if (pass == null) return;
    final folder = await AutoBackup.pickFolder();
    if (folder == null) return;
    await auto.enable(folderUri: folder, passphrase: pass);
    setState(() => _busy = true);
    final ok = await auto.runIfDue(ref.read(databaseProvider), force: true);
    final err = ok ? null : (await auto.lastError()) ?? 'Backup failed';
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(backupHealthProvider);
    if (err != null) showError(context, err);
  }

  Future<String> _autoStatus() async {
    final a = AutoBackup();
    if (!await a.enabled)
      return 'Off. Pick a Google Drive folder and backups go there by themselves';
    final err = await a.lastError();
    final last = await a.lastSuccess();
    if (err != null) return 'Last attempt failed: $err';
    return last == null
        ? 'On, waiting for first backup'
        : 'On. Last backup ${last.toLocal().toString().substring(0, 16)}';
  }

  Future<void> _restore() async {
    final pick = await FilePicker.pickFiles();
    final path = pick.isEmpty ? null : pick.first.path;
    if (path == null || !mounted) return;
    final pass = await _ask(
      'Backup passphrase',
      'Passphrase used for this backup',
    );
    if (pass == null) return;
    setState(() => _busy = true);
    try {
      final n = await BackupService(ref.read(databaseProvider))
          .stageRestore(pass, File(path));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Backup verified'),
          content: Text(
            'It contains $n borrowers. Close the app completely and open it again to finish. '
            'Your current data is kept as a safety copy.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePin(bool on) async {
    if (on) {
      final p = await _ask('Set PIN', '4 to 8 digits', confirm: true);
      if (p == null) return;
      try {
        await _pin.set(p);
      } catch (e) {
        if (mounted) showError(context, e);
        return;
      }
    } else {
      await _pin.clear();
    }
    if (mounted) setState(() => _pinSet = on);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: kPagePadding,
      children: [
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 8),
        const ListTile(
          leading: Icon(Icons.warning_amber_rounded),
          title: Text('Your data lives only on this phone'),
          subtitle: Text(
            'Uninstalling the app or clearing its data erases everything. Make a backup regularly and keep the file outside the phone (Drive, WhatsApp to yourself, email).',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.cloud_upload_outlined),
          title: const Text('Create encrypted backup'),
          subtitle: const Text('Share it to Google Drive or anywhere'),
          onTap: _busy ? null : _backup,
        ),
        FutureBuilder<String>(
          future: _autoStatus(),
          builder: (_, snap) => ListTile(
            leading: const Icon(Icons.cloud_sync_outlined),
            title: const Text('Automatic backup to Drive folder'),
            subtitle: Text(snap.data ?? '...'),
            trailing: snap.data?.startsWith('Off') == false
                ? const Text('Turn off')
                : null,
            onTap: _busy ? null : _autoSetup,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.restore),
          title: const Text('Restore from backup'),
          subtitle: const Text('Needs the backup file and its passphrase'),
          onTap: _busy ? null : _restore,
        ),
        ListTile(
          leading: const Icon(Icons.table_view_outlined),
          title: const Text('Import from Excel'),
          subtitle: const Text('Bring in your notebook balances in one go'),
          onTap: () => context.push('/import'),
        ),
        const Divider(),
        SwitchListTile(
          secondary: const Icon(Icons.lock_outline),
          title: const Text('PIN lock'),
          subtitle: const Text(
            'Asks after 30 seconds away. Forgot it? Use fingerprint or the phone\'s screen lock.',
          ),
          value: _pinSet,
          onChanged: _togglePin,
        ),
      ],
    ),
  );
}

class _SecretDialog extends StatefulWidget {
  const _SecretDialog({
    required this.title,
    required this.label,
    required this.confirm,
  });
  final String title, label;
  final bool confirm;
  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<_SecretDialog> {
  final _a = TextEditingController(), _b = TextEditingController();
  String? _err;
  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _a,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(labelText: widget.label),
        ),
        if (widget.confirm) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _b,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Repeat'),
          ),
        ],
        if (widget.confirm && widget.title.contains('assphrase'))
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'If you lose this passphrase the backup cannot be opened by anyone.',
              style: TextStyle(fontSize: 12),
            ),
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
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_a.text.isEmpty) return setState(() => _err = 'Required');
          if (widget.confirm && _a.text != _b.text)
            return setState(() => _err = 'Entries do not match');
          Navigator.pop(context, _a.text);
        },
        child: const Text('OK'),
      ),
    ],
  );
}
