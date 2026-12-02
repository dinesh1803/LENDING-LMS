import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../data/reports.dart';
import '../reports/reports_page.dart' show shareBytes;

/// Home-page generator for the printable monthly collection sheet.
class DueSheetCard extends ConsumerStatefulWidget {
  const DueSheetCard({super.key});

  @override
  ConsumerState<DueSheetCard> createState() => _DueSheetCardState();
}

class _DueSheetCardState extends ConsumerState<DueSheetCard> {
  bool _next = true;
  bool _busy = false;

  (int, int) get _ym {
    final n = DateTime.now();
    final i = n.year * 12 + (n.month - 1) + (_next ? 1 : 0);
    return (i ~/ 12, i % 12 + 1);
  }

  Future<void> _go(bool excel) async {
    setState(() => _busy = true);
    try {
      final (y, m) = _ym;
      final w = await ReportService(ref.read(databaseProvider)).dueWorksheet(y, m);
      final base = 'Collection_sheet_$y-${m.toString().padLeft(2, '0')}';
      if (excel) {
        await shareBytes(
          ReportExport.xlsx(w.toTable()),
          '$base.xlsx',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      } else {
        await shareBytes(
          await ReportExport.dueWorksheetPdf(w),
          '$base.pdf',
          'application/pdf',
        );
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final (y, m) = _ym;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.description_outlined, color: t.colorScheme.primary),
              const SizedBox(width: 8),
              Text('Monthly due sheet', style: t.textTheme.titleMedium),
            ]),
            const SizedBox(height: 4),
            Text(
              'Printable collection sheet for ${monthNames[m - 1]} $y',
              style: t.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('This month')),
                ButtonSegment(value: true, label: Text('Next month')),
              ],
              selected: {_next},
              onSelectionChanged: (s) => setState(() => _next = s.first),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _go(false),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('PDF'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _go(true),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: const Text('Excel'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
