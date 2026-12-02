import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/borrower_avatar.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../data/repositories.dart';

final _picker = ImagePicker();

/// Tappable profile picture with a camera badge.
class BorrowerPhoto extends ConsumerWidget {
  const BorrowerPhoto({super.key, required this.borrowerId, required this.name});
  final int borrowerId;
  final String name;

  Future<void> _pick(BuildContext context, WidgetRef ref, ImageSource s) async {
    try {
      final f = await _picker.pickImage(
        source: s,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 80,
      );
      if (f == null) return;
      await ref
          .read(borrowerFileRepoProvider)
          .setPhoto(borrowerId, await f.readAsBytes());
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final has = ref.watch(borrowerPhotoProvider(borrowerId)).value != null;
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take photo'),
                onTap: () {
                  Navigator.pop(c);
                  _pick(context, ref, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(c);
                  _pick(context, ref, ImageSource.gallery);
                },
              ),
              if (has)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Remove photo'),
                  onTap: () async {
                    Navigator.pop(c);
                    await ref
                        .read(borrowerFileRepoProvider)
                        .removePhoto(borrowerId);
                  },
                ),
            ],
          ),
        ),
      ),
      child: Stack(
        children: [
          BorrowerAvatar(borrowerId: borrowerId, name: name, radius: 48),
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: scheme.primary,
              child: Icon(Icons.photo_camera, size: 16, color: scheme.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

String _mimeOf(String name) {
  final e = name.toLowerCase().split('.').last;
  return switch (e) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'webp' => 'image/webp',
    'pdf' => 'application/pdf',
    _ => 'application/octet-stream',
  };
}

String _size(int b) => b < 1024 * 1024
    ? '${(b / 1024).ceil()} KB'
    : '${(b / 1048576).toStringAsFixed(1)} MB';

/// Documents (ID proof, agreement, ...) kept with a name chosen by the user.
class DocumentsSection extends ConsumerWidget {
  const DocumentsSection({super.key, required this.borrowerId});
  final int borrowerId;

  Future<String?> _askName(BuildContext context, String initial) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Document name'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'e.g. Aadhaar card, Agreement',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, c.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref, bool camera) async {
    final repo = ref.read(borrowerFileRepoProvider);
    try {
      Uint8List? bytes;
      var base = 'Document';
      var mime = 'image/jpeg';
      if (camera) {
        final f = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 80,
        );
        if (f == null) return;
        bytes = await f.readAsBytes();
      } else {
        final r = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        );
        final f = r.isEmpty ? null : r.first;
        final path = f?.path;
        if (f == null || path == null) return;
        final file = File(path);
        try {
          if (await file.length() > BorrowerFileRepository.maxDocBytes) {
            throw ValidationException('File is too large (max 10 MB)');
          }
          bytes = await file.readAsBytes();
        } finally {
          try {
            await file.delete();
          } catch (_) {}
        }
        base = f.name.contains('.')
            ? f.name.substring(0, f.name.lastIndexOf('.'))
            : f.name;
        mime = _mimeOf(f.name);
      }
      if (bytes == null) return;
      if (!context.mounted) return;
      final name = await _askName(context, base);
      if (name == null) return;
      await repo.addDoc(borrowerId, name: name, mime: mime, bytes: bytes);
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  Future<void> _open(BuildContext context, WidgetRef ref, BorrowerDoc d) async {
    final bytes = await ref.read(borrowerFileRepoProvider).docBytes(d.id);
    if (bytes == null || !context.mounted) return;
    if (d.isImage) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(d.name)),
            body: InteractiveViewer(
              maxScale: 6,
              child: Center(child: Image.memory(bytes)),
            ),
          ),
        ),
      );
    } else {
      await _share(d, bytes);
    }
  }

  Future<void> _share(BorrowerDoc d, Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final ext = (d.mime ?? '').contains('pdf')
        ? 'pdf'
        : (d.mime ?? '').contains('png')
        ? 'png'
        : (d.mime ?? '').contains('webp')
        ? 'webp'
        : 'jpg';
    final safe = d.name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
    final f = await File('${dir.path}/$safe.$ext').writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(f.path, mimeType: d.mime)]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final repo = ref.read(borrowerFileRepoProvider);
    final docs = ref.watch(borrowerDocsProvider(borrowerId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Documents', style: t.textTheme.titleMedium)),
            PopupMenuButton<bool>(
              tooltip: 'Add document',
              icon: const Icon(Icons.add_circle_outline),
              onSelected: (cam) => _add(context, ref, cam),
              itemBuilder: (_) => const [
                PopupMenuItem(value: true, child: Text('Scan with camera')),
                PopupMenuItem(value: false, child: Text('Pick PDF or image')),
              ],
            ),
          ],
        ),
        if (docs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No documents yet. Add ID proof, agreements or notes.',
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final d in docs)
          Card(
            child: ListTile(
              leading: Icon(
                d.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
              ),
              title: Text(d.name),
              subtitle: Text(
                '${_size(d.size)} · ${DateFormat('d MMM y').format(d.createdAt)}',
              ),
              onTap: () => _open(context, ref, d),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'rename') {
                    final n = await _askName(context, d.name);
                    if (n != null) {
                      try {
                        await repo.renameDoc(d.id, n);
                      } catch (e) {
                        if (context.mounted) showError(context, e);
                      }
                    }
                  } else if (v == 'share') {
                    final b = await repo.docBytes(d.id);
                    if (b != null) await _share(d, b);
                  } else {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text('Delete "${d.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await repo.deleteDoc(d.id);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'share', child: Text('Share')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
