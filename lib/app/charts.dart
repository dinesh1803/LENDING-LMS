import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/reports.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets.dart';

/// Colour-blind-friendly categorical palette that works on light and dark.
const chartPalette = [
  Color(0xFF0B6E4F),
  Color(0xFFE08E0B),
  Color(0xFF3B82C4),
  Color(0xFFC2410C),
  Color(0xFF7C5CBF),
  Color(0xFF14A3A3),
  Color(0xFFB83280),
  Color(0xFF8A8F98),
];

Duration _dur(BuildContext c) =>
    reduceMotion(c) ? Duration.zero : const Duration(milliseconds: 700);

class ChartCard extends StatelessWidget {
  const ChartCard({super.key, required this.title, this.subtitle, required this.child, this.index = 0});
  final String title;
  final String? subtitle;
  final Widget child;
  final int index;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return FadeSlideIn(
      index: index,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.textTheme.titleMedium),
              if (subtitle != null)
                Text(subtitle!,
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class Legend extends StatelessWidget {
  const Legend(this.items, {super.key});
  final List<(Color, String, String)> items; // colour, label, value
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      children: [
        for (final (c, l, v) in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(l, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium)),
              Text(v, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ]),
          ),
      ],
    );
  }
}

/// Donut with a legend. Slices with zero value are skipped.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.slices, this.centerLabel, this.size = 150});
  final List<(String, int)> slices; // label, paise
  final String? centerLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final data = slices.where((s) => s.$2 > 0).toList();
    final total = data.fold<int>(0, (s, e) => s + e.$2);
    if (total == 0) {
      return SizedBox(
        height: 80,
        child: Center(child: Text('Nothing outstanding', style: t.textTheme.bodyMedium)),
      );
    }
    // Keep the 7 biggest, fold the rest into "Other".
    var shown = data;
    if (data.length > 8) {
      final rest = data.skip(7).fold<int>(0, (s, e) => s + e.$2);
      shown = [...data.take(7), ('Other', rest)];
    }
    final legend = <(Color, String, String)>[];
    final sections = <PieChartSectionData>[];
    for (var i = 0; i < shown.length; i++) {
      final c = chartPalette[i % chartPalette.length];
      final pct = shown[i].$2 * 100 / total;
      sections.add(PieChartSectionData(
        value: shown[i].$2.toDouble(),
        color: c,
        radius: 22,
        showTitle: false,
      ));
      legend.add((c, shown[i].$1, '${inr(shown[i].$2, compact: true)} · ${pct.toStringAsFixed(0)}%'));
    }
    return Semantics(
      label: 'Chart: ${legend.map((e) => '${e.$2} ${e.$3}').join(', ')}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Stack(alignment: Alignment.center, children: [
              PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: size / 2 - 22,
                  sectionsSpace: 2,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(enabled: false),
                ),
                duration: _dur(context),
              ),
              if (centerLabel != null)
                Text(centerLabel!, textAlign: TextAlign.center, style: t.textTheme.labelMedium),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(child: Legend(legend)),
        ],
      ),
    );
  }
}

/// Grouped bars: interest due vs interest received, per month.
class MonthlyBars extends StatelessWidget {
  const MonthlyBars(this.points, {super.key, this.height = 190});
  final List<MonthPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    if (points.every((p) => p.due == 0 && p.received == 0)) {
      return SizedBox(
        height: 80,
        child: Center(child: Text('No interest recorded yet', style: t.textTheme.bodyMedium)),
      );
    }
    final maxV = points.fold<int>(0, (m, p) => [m, p.due, p.received].reduce((a, b) => a > b ? a : b));
    final top = maxV <= 0 ? 1.0 : maxV / 100 * 1.15; // rupees
    return Column(children: [
      SizedBox(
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
                    if (i < 0 || i >= points.length) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(points[i].short,
                          style: t.textTheme.labelSmall?.copyWith(color: s.onSurfaceVariant)),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
                  '${points[g.x].label}\n${ri == 0 ? 'Due' : 'Received'} ${inr((rod.toY * 100).round())}',
                  TextStyle(color: s.onInverseSurface, fontSize: 12),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < points.length; i++)
                BarChartGroupData(x: i, barsSpace: 3, barRods: [
                  BarChartRodData(
                    toY: points[i].due / 100,
                    width: 9,
                    color: s.outline.withValues(alpha: .55),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: points[i].received / 100,
                    width: 9,
                    color: Tokens.seed,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ]),
            ],
          ),
          duration: _dur(context),
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _dot(s.outline.withValues(alpha: .55)),
        const SizedBox(width: 6),
        Text('Interest due', style: t.textTheme.labelMedium),
        const SizedBox(width: 18),
        _dot(Tokens.seed),
        const SizedBox(width: 6),
        Text('Interest received', style: t.textTheme.labelMedium),
      ]),
    ]);
  }

  Widget _dot(Color c) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)));
}

/// Animated horizontal progress with a label row.
class ProgressBarLabel extends StatelessWidget {
  const ProgressBarLabel({super.key, required this.value, required this.left, required this.right});
  final double value; // 0..1
  final String left, right;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(children: [
      Row(children: [
        Expanded(child: Text(left, style: t.textTheme.bodyMedium)),
        Text(right, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 8),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: _dur(context),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: v, minHeight: 10),
        ),
      ),
    ]);
  }
}
