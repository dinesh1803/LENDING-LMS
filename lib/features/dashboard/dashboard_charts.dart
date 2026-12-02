import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/charts.dart' show chartPalette;
import '../../app/format.dart';
import '../../app/widgets.dart';

Duration _anim(BuildContext c) =>
    reduceMotion(c) ? Duration.zero : const Duration(milliseconds: 700);

/// Gradient-surfaced chart panel with an icon title. Home-only.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
    this.index = 0,
    this.tint,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  final int index;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return FadeSlideIn(
      index: index,
      child: GradientCard(
        tint: tint,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconSectionLabel(icon, title),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  subtitle!,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Radial gauge (270 degree arc) for a 0..1 ratio.
class RadialGauge extends StatelessWidget {
  const RadialGauge({
    super.key,
    required this.value,
    required this.centerLabel,
    this.caption,
  });
  final double value;
  final String centerLabel;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = value.clamp(0.0, 1.0);
    final c = v >= .75
        ? chartPalette[0]
        : (v >= .4 ? chartPalette[1] : chartPalette[3]);
    return Semantics(
      label: '$centerLabel ${caption ?? ''}',
      excludeSemantics: true,
      child: SizedBox(
        height: 190,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                startDegreeOffset: 135,
                sectionsSpace: 0,
                centerSpaceRadius: 62,
                sections: [
                  PieChartSectionData(
                    value: v * 75,
                    color: c,
                    radius: 16,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: (1 - v) * 75,
                    color: t.colorScheme.outlineVariant.withValues(alpha: .5),
                    radius: 16,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: 25,
                    color: Colors.transparent,
                    radius: 16,
                    showTitle: false,
                  ),
                ],
              ),
              duration: _anim(context),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerLabel,
                  style: t.textTheme.headlineMedium?.copyWith(color: c),
                ),
                if (caption != null)
                  Text(
                    caption!,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodySmall?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Line with soft area fill over 12 monthly values (Jan..Dec).
class TrendLine extends StatelessWidget {
  const TrendLine({super.key, required this.values, this.highlight});
  final List<int> values;

  /// 1-based month to mark with a dot.
  final int? highlight;
  static const _m = 'JFMAMJJASOND';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = chartPalette[0];
    if (values.isEmpty || values.every((v) => v == 0)) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No interest received yet this year',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    final maxV = values.reduce((a, b) => a > b ? a : b).toDouble();
    final spots = [
      for (var i = 0; i < values.length; i++)
        FlSpot(i.toDouble(), values[i] / 100),
    ];
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxV / 100 * 1.15,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxV / 100 * 1.15 / 3,
            getDrawingHorizontalLine: (_) => FlLine(
              color: t.colorScheme.outlineVariant.withValues(alpha: .4),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i > 11 || v != i.toDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _m[i],
                      style: t.textTheme.labelSmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                        fontWeight: (i + 1) == highlight
                            ? FontWeight.w800
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    inr(values[s.x.toInt()], compact: true),
                    TextStyle(
                      color: t.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: .25,
              preventCurveOverShooting: true,
              color: c,
              barWidth: 3,
              dotData: FlDotData(
                getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                  radius: (i + 1) == highlight ? 5 : 0,
                  color: c,
                  strokeWidth: 2,
                  strokeColor: t.colorScheme.surface,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.withValues(alpha: .35), c.withValues(alpha: 0)],
                ),
              ),
            ),
          ],
        ),
        duration: _anim(context),
      ),
    );
  }
}

/// Principal vs interest outstanding split donut with legend.
class SplitDonut extends StatelessWidget {
  const SplitDonut({
    super.key,
    required this.principal,
    required this.interest,
  });
  final int principal, interest;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final total = principal + interest;
    final cP = chartPalette[0], cI = chartPalette[1];
    if (total <= 0) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Text(
            'Nothing outstanding',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    Widget row(Color c, String l, int v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l, style: t.textTheme.bodySmall),
                Text(inr(v, compact: true), style: t.textTheme.titleSmall),
              ],
            ),
          ),
          Text(
            '${(v * 100 / total).round()}%',
            style: t.textTheme.labelLarge?.copyWith(color: c),
          ),
        ],
      ),
    );
    return Semantics(
      label:
          'Outstanding: principal ${inr(principal)}, interest ${inr(interest)}',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 42,
                sections: [
                  PieChartSectionData(
                    value: principal.toDouble(),
                    color: cP,
                    radius: 22,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: interest.toDouble(),
                    color: cI,
                    radius: 22,
                    showTitle: false,
                  ),
                ],
              ),
              duration: _anim(context),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                row(cP, 'Principal', principal),
                row(cI, 'Interest', interest),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
