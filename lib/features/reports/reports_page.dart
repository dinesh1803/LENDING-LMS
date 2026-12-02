import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/charts.dart';
import '../../app/format.dart';
import 'report_charts.dart';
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

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final series = ref.watch(profitSeriesProvider).value ?? const <MonthPoint>[];
    final groups = ref.watch(groupOutstandingProvider).value ?? const <(String, int)>[];
    final totalOut = groups.fold<int>(0, (s, e) => s + e.$2);
    var k = 0;
    Widget tile(IconData i, String title, String s, String path, {Widget? preview, String? stat}) =>
        FadeSlideIn(
          index: k++,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Pressable(
                child: InkWell(
                  onTap: () => context.push(path),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(i, color: t.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: t.textTheme.titleMedium),
                                Text(s,
                                    style: t.textTheme.bodySmall?.copyWith(
                                        color: t.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          if (stat != null)
                            Text(stat,
                                style: t.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right),
                        ]),
                        if (preview != null) ...[
                          const SizedBox(height: 12),
                          preview,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    final last6 = series.length > 6 ? series.sublist(series.length - 6) : series;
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
            stat: totalOut > 0 ? inr(totalOut, compact: true) : null,
            preview: ShareStrip(groups),
          ),
          tile(
            Icons.payments_outlined,
            'Collections',
            'Payments received in a date range',
            '/reports/collections',
            stat: last6.isEmpty ? null : inr(monthTotal(last6.last), compact: true),
            preview: MiniBars([for (final p in last6) monthTotal(p)], color: t.colorScheme.tertiary),
          ),
          tile(
            Icons.trending_up,
            'Interest earned',
            'Monthly profit: due vs received',
            '/reports/profit',
            stat: last6.isEmpty ? null : inr(last6.last.received, compact: true),
            preview: MiniBars([for (final p in last6) p.received]),
          ),
          tile(
            Icons.groups_outlined,
            'Group summary',
            'Outstanding by group',
            '/reports/groups',
            stat: groups.isEmpty ? null : '${groups.length} groups',
            preview: ShareStrip(groups),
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
  Future<List<CollectionBucket>>? _buckets;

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
    if (widget.kind == 'collections') {
      _buckets = collectionBuckets(ref.read(databaseProvider), _range.start, _range.end);
    }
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

  void _preset(DateTime start, DateTime end, String id) => setState(() {
    _range = DateTimeRange(start: start, end: end);
    _preset_ = id;
    _load();
  });

  String _preset_ = 'month';

  Widget _rangeChips() {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    Widget chip(String id, String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _preset_ == id,
        onSelected: (_) => onTap(),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: kPagePadding.copyWith(top: 8, bottom: 0),
      child: Row(
        children: [
          chip('month', 'This month', () => _preset(DateTime(n.year, n.month, 1), today, 'month')),
          chip('last', 'Last month', () => _preset(DateTime(n.year, n.month - 1, 1), DateTime(n.year, n.month, 0), 'last')),
          chip('30', 'Last 30 days', () => _preset(today.subtract(const Duration(days: 29)), today, '30')),
          chip('fy', 'This year', () => _preset(DateTime(n.year, 1, 1), today, 'fy')),
          chip('custom', 'Custom', () async {
            await _pickRange();
            if (mounted) setState(() => _preset_ = 'custom');
          }),
        ],
      ),
    );
  }

  Widget _exportBar(ReportTable t) => Padding(
    padding: kPagePadding.copyWith(top: 8, bottom: 0),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        FilledButton.tonalIcon(
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('PDF'),
          onPressed: () => _export(t, 'pdf'),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.table_chart_outlined),
          label: const Text('Excel'),
          onPressed: () => _export(t, 'xlsx'),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.description_outlined),
          label: const Text('CSV'),
          onPressed: () => _export(t, 'csv'),
        ),
      ],
    ),
  );

  Future<void> _export(ReportTable t, String format) async {
    try {
      final base = t.title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
      switch (format) {
        case 'pdf':
          await shareBytes(await ReportExport.pdf(t), '$base.pdf', 'application/pdf');
        case 'csv':
          await shareBytes(
            [0xEF, 0xBB, 0xBF, ...utf8.encode(ReportExport.csv(t))],
            '$base.csv',
            'text/csv',
          );
        default:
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

  /// Phone layout: one card per row instead of a wide scrolling table.
  Widget _cards(ReportTable t) => Padding(
    padding: kPagePadding.copyWith(top: 8),
    child: Column(
      children: [
        for (final r in [...t.rows, if (t.totals != null) t.totals!])
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.first,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  for (var i = 1; i < r.length; i++)
                    if (r[i].isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.headers[i]),
                            Flexible(
                              child: Text(
                                r[i],
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: r[i].startsWith('Overdue')
                                      ? Theme.of(context).colorScheme.error
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _table(ReportTable t) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      columnSpacing: 16,
      columns: [for (final h in t.headers) DataColumn(label: Text(h))],
      rows: [
        for (final r in t.rows)
          DataRow(cells: [for (final c in r) DataCell(Text(c))]),
        if (t.totals != null)
          DataRow(
            cells: [
              for (final c in t.totals!)
                DataCell(Text(c, style: const TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<ReportTable>(
    future: _future,
    builder: (context, snap) {
      final t = snap.data;
      final narrow = MediaQuery.sizeOf(context).width < 600;
      return Scaffold(
        appBar: AppBar(title: Text(t?.title ?? 'Report')),
        body: AnimatedSwitcher(
          duration: Tokens.medium,
          child: snap.hasError
              ? Center(child: Text('${snap.error}'))
              : t == null
              ? const Center(
                  key: ValueKey('load'),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Preparing report...'),
                    ],
                  ),
                )
              : ListView(
                  children: [
                    if (widget.kind == 'collections') _rangeChips(),
                    if (t.rows.isNotEmpty) _exportBar(t),
                    if (t.subtitle != null)
                      Padding(
                        padding: kPagePadding.copyWith(top: 8, bottom: 8),
                        child: Text(t.subtitle!),
                      ),
                    if (t.rows.isEmpty)
                      const EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Nothing to show',
                        message: 'No records match this report.',
                      ),
                    if (t.rows.isNotEmpty && widget.kind == 'collections')
                      Padding(
                        padding: kPagePadding.copyWith(bottom: 12),
                        child: FutureBuilder<List<CollectionBucket>>(
                          future: _buckets,
                          builder: (_, s) => ChartCard(
                            title: 'Collected',
                            subtitle: (s.data?.length ?? 0) > 0 && _range.duration.inDays >= 45
                                ? 'By month'
                                : 'By day',
                            child: CollectionsChart(s.data ?? const []),
                          ),
                        ),
                      ),
                    if (t.rows.isNotEmpty &&
                        (widget.kind == 'profit' || widget.kind == 'groups'))
                      Padding(
                        padding: kPagePadding.copyWith(bottom: 12),
                        child: widget.kind == 'profit'
                            ? FutureBuilder<List<MonthPoint>>(
                                future: ReportService(ref.read(databaseProvider)).profitSeries(),
                                builder: (_, s) => ChartCard(
                                  title: 'Last 12 months',
                                  child: MonthlyBars(s.data ?? const []),
                                ),
                              )
                            : FutureBuilder<List<(String, int)>>(
                                future: ReportService(ref.read(databaseProvider)).groupOutstanding(),
                                builder: (_, s) => ChartCard(
                                  title: 'Outstanding by group',
                                  child: DonutChart(slices: s.data ?? const []),
                                ),
                              ),
                      ),
                    if (t.rows.isNotEmpty)
                      FadeSlideIn(child: narrow ? _cards(t) : _table(t)),
                  ],
                ),
        ),
      );
    },
  );
}
