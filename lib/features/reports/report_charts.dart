import 'package:drift/drift.dart' hide Column, Table;
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/charts.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../core/finance/day.dart';
import '../../data/app_database.dart';
import '../../data/reports.dart';

/// Tiny axis-less bar preview for a report card.
class MiniBars extends StatelessWidget {
  const MiniBars(this.values, {super.key, this.color, this.height = 44});
  final List<int> values; // paise
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Tokens.seed;
    final maxV = values.fold<int>(0, (m, v) => v > m ? v : m);
    if (maxV <= 0) return SizedBox(height: height);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: BarChart(
          BarChartData(
            maxY: maxV.toDouble(),
            minY: 0,
            alignment: BarChartAlignment.spaceBetween,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: const FlTitlesData(show: false),
            barTouchData: BarTouchData(enabled: false),
            barGroups: [
              for (var i = 0; i < values.length; i++)
                BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                    toY: values[i].toDouble(),
                    width: 8,
                    color: i == values.length - 1 ? c : c.withValues(alpha: .45),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                  ),
                ]),
            ],
          ),
          duration: reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 600),
        ),
      ),
    );
  }
}

/// One-line proportional strip (share of total) with palette colours.
class ShareStrip extends StatelessWidget {
  const ShareStrip(this.slices, {super.key, this.height = 8});
  final List<(String, int)> slices;
  final double height;

  @override
  Widget build(BuildContext context) {
    final data = slices.where((s) => s.$2 > 0).toList();
    if (data.isEmpty) return SizedBox(height: height);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Row(children: [
            for (var i = 0; i < data.length; i++)
              Expanded(
                flex: data[i].$2.clamp(1, 1 << 30),
                child: Container(
                  margin: EdgeInsets.only(right: i == data.length - 1 ? 0 : 1),
                  color: chartPalette[i % chartPalette.length],
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Collections received in a range, bucketed by day (<= 45 days) or month.
class CollectionBucket {
  const CollectionBucket(this.label, this.short, this.interest, this.principal);
  final String label, short;
  final int interest, principal;
  int get total => interest + principal;
}

Future<List<CollectionBucket>> collectionBuckets(
  AppDatabase db,
  DateTime from,
  DateTime to,
) async {
  final f = dayNum(from), t = dayNum(to);
  final rows = await (db.select(db.collections)
        ..where((c) => c.day.isBetweenValues(f, t) & c.reversedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.day)]))
      .get();
  final daily = t - f < 45;
  final keys = <int>[];
  final ip = <int, (int, int)>{};
  for (final c in rows) {
    final d = dayToDate(c.day);
    final k = daily ? c.day : d.year * 12 + d.month - 1;
    final o = ip[k];
    if (o == null) keys.add(k);
    ip[k] = ((o?.$1 ?? 0) + c.interestPaise, (o?.$2 ?? 0) + c.principalPaise);
  }
  return [
    for (final k in keys)
      () {
        final d = daily ? dayToDate(k) : DateTime(k ~/ 12, k % 12 + 1);
        final label = daily ? fmtDate(d) : '${_mon[d.month - 1]} ${d.year}';
        final short = daily ? '${d.day}' : _mon[d.month - 1];
        return CollectionBucket(label, short, ip[k]!.$1, ip[k]!.$2);
      }(),
  ];
}

const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Stacked bars (interest + principal) per day or month.
class CollectionsChart extends StatelessWidget {
  const CollectionsChart(this.buckets, {super.key, this.height = 170});
  final List<CollectionBucket> buckets;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final maxV = buckets.fold<int>(0, (m, b) => b.total > m ? b.total : m);
    if (maxV <= 0) {
      return SizedBox(
        height: 60,
        child: Center(child: Text('No collections in this range', style: t.textTheme.bodyMedium)),
      );
    }
    final top = maxV / 100 * 1.15;
    final step = buckets.length <= 8 ? 1 : (buckets.length / 8).ceil();
    final w = (buckets.length * 22.0).clamp(0, 4000).toDouble();
    final chart = SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: top,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: top / 4,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: s.outlineVariant.withValues(alpha: .5), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: top / 4,
                getTitlesWidget: (v, meta) => v == meta.max
                    ? const SizedBox.shrink()
                    : Text(inr((v * 100).round(), compact: true),
                        style: t.textTheme.labelSmall?.copyWith(color: s.onSurfaceVariant)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= buckets.length || i % step != 0) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(buckets[i].short,
                        style: t.textTheme.labelSmall?.copyWith(color: s.onSurfaceVariant)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (g, gi, rod, ri) {
                final b = buckets[g.x];
                return BarTooltipItem(
                  '${b.label}\nInterest ${inr(b.interest)}\nPrincipal ${inr(b.principal)}',
                  TextStyle(color: s.onInverseSurface, fontSize: 12),
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < buckets.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: buckets[i].total / 100,
                  width: 12,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  rodStackItems: [
                    BarChartRodStackItem(0, buckets[i].principal / 100, s.outline.withValues(alpha: .55)),
                    BarChartRodStackItem(
                        buckets[i].principal / 100, buckets[i].total / 100, Tokens.seed),
                  ],
                ),
              ]),
          ],
        ),
        duration: reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 700),
      ),
    );
    return Column(children: [
      LayoutBuilder(
        builder: (_, c) => w + 44 > c.maxWidth
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: w + 44, child: chart),
              )
            : chart,
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _dot(Tokens.seed),
        const SizedBox(width: 6),
        Text('Interest', style: t.textTheme.labelMedium),
        const SizedBox(width: 18),
        _dot(s.outline.withValues(alpha: .55)),
        const SizedBox(width: 6),
        Text('Principal', style: t.textTheme.labelMedium),
      ]),
    ]);
  }

  Widget _dot(Color c) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)));
}

/// Total received across a list of month points, used for the landing preview.
int monthTotal(MonthPoint p) => p.received + p.principal;
