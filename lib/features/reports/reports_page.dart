import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../app/theme.dart';
import '../../data/reports.dart';

Future<void> shareBytes(List<int> bytes, String name, String mime) async {
  final dir = await getTemporaryDirectory();
  final f = await File('${dir.path}/$name').writeAsBytes(bytes);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(f.path, mimeType: mime)]),
  );
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});
  @override
  Widget build(BuildContext context) {
    var k = 0;
    Widget tile(IconData i, String t, String s, String path) => FadeSlideIn(
      index: k++,
      child: Card(
        child: Pressable(
          child: ListTile(
            leading: Icon(i),
            title: Text(t),
            subtitle: Text(s),
            onTap: () => context.push(path),
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: kPagePadding,
        children: [
          const SizedBox(height: 8),
          tile(
            Icons.account_balance_wallet_outlined,
            'Outstanding',
            'Who owes what right now',
            '/reports/outstanding',
          ),
          const SizedBox(height: 8),
          tile(
            Icons.payments_outlined,
            'Collections',
            'Payments received in a date range',
            '/reports/collections',
          ),
          const SizedBox(height: 8),
          tile(
            Icons.trending_up,
            'Interest earned',
            'Monthly profit: due vs received',
            '/reports/profit',
          ),
          const SizedBox(height: 8),
          tile(
            Icons.groups_outlined,
            'Group summary',
            'Outstanding by group',
            '/reports/groups',
          ),
        ],
      ),
    );
  }
}

/// Shows one report. [kind] is outstanding, collections, groups or statement.
class ReportViewPage extends ConsumerStatefulWidget {
  const ReportViewPage({super.key, required this.kind, this.borrowerId});
  final String kind;
  final int? borrowerId;
  @override
  ConsumerState<ReportViewPage> createState() => _ReportViewPageState();
}

class _ReportViewPageState extends ConsumerState<ReportViewPage> {
  late DateTimeRange _range;
  Future<ReportTable>? _future;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _range = DateTimeRange(
      start: DateTime(n.year, n.month, 1),
      end: DateTime(n.year, n.month, n.day),
    );
    _load();
  }

  void _load() {
    final rs = ReportService(ref.read(databaseProvider));
    _future = switch (widget.kind) {
      'collections' => rs.collections(_range.start, _range.end),
      'groups' => rs.byGroup(),
      'profit' => rs.monthlyProfit(),
      'statement' => rs.statement(widget.borrowerId!),
      _ => rs.outstanding(),
    };
  }

  Future<void> _pickRange() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: _range,
    );
    if (r != null)
      setState(() {
        _range = r;
        _load();
      });
  }

  Future<void> _export(ReportTable t, bool pdf) async {
    try {
      final base = t.title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
      if (pdf) {
        await shareBytes(
          await ReportExport.pdf(t),
          '$base.pdf',
          'application/pdf',
        );
      } else {
        await shareBytes(
          ReportExport.xlsx(t),
          '$base.xlsx',
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ReportTable>(
    future: _future,
    builder: (context, snap) {
      final t = snap.data;
      return Scaffold(
        appBar: AppBar(
          title: Text(t?.title ?? 'Report'),
          actions: [
            if (widget.kind == 'collections')
              IconButton(
                tooltip: 'Date range',
                icon: const Icon(Icons.date_range),
                onPressed: _pickRange,
              ),
            if (t != null) ...[
              IconButton(
                tooltip: 'Share PDF',
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () => _export(t, true),
              ),
              IconButton(
                tooltip: 'Share Excel',
                icon: const Icon(Icons.table_chart_outlined),
                onPressed: () => _export(t, false),
              ),
            ],
          ],
        ),
        body: AnimatedSwitcher(
          duration: Tokens.medium,
          child: snap.hasError
              ? Center(child: Text('${snap.error}'))
              : t == null
              ? const Center(
                  key: ValueKey('load'),
                  child: CircularProgressIndicator(),
                )
              : t.rows.isEmpty
              ? const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Nothing to show',
                  message: 'No records match this report.',
                )
              : ListView(
                  children: [
                    if (t.subtitle != null)
                      Padding(
                        padding: kPagePadding.copyWith(top: 8, bottom: 8),
                        child: Text(t.subtitle!),
                      ),
                    FadeSlideIn(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            for (final h in t.headers)
                              DataColumn(label: Text(h)),
                          ],
                          rows: [
                            for (final r in t.rows)
                              DataRow(
                                cells: [for (final c in r) DataCell(Text(c))],
                              ),
                            if (t.totals != null)
                              DataRow(
                                cells: [
                                  for (final c in t.totals!)
                                    DataCell(
                                      Text(
                                        c,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
