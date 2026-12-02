import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/charts.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../core/finance/ledger.dart' show TxType;
import '../../data/app_database.dart';
import '../../data/reports.dart' show MonthPoint;

const _mon = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// Chart-ready numbers derived from a loan's ledger. Display only: entries
/// that were reversed, and the reversal rows themselves, are ignored (the same
/// rule the balance uses). All amounts are integer paise, days are epoch days.
class LoanSeries {
  LoanSeries._(this.principalPoints, this.months, this.basePrincipal);

  /// (day, outstanding principal after that day), ascending, one per day.
  final List<(int, int)> principalPoints;
  final List<MonthPoint> months;
  final int basePrincipal;

  factory LoanSeries.from(List<LedgerEntry> ledger) {
    final reversed = {
      for (final e in ledger)
        if (e.type == TxType.reversal.index && e.reversesId != null)
          e.reversesId!,
    };
    final live = [
      for (final e in ledger)
        if (e.type != TxType.reversal.index && !reversed.contains(e.id)) e,
    ]..sort((a, b) => a.effectiveDay.compareTo(b.effectiveDay));

    var base = 0;
    var running = 0;
    final byDay = <int, int>{};
    final charged = <int, int>{}; // month key -> paise
    final received = <int, int>{};
    int key(int day) {
      final d = DateTime.fromMillisecondsSinceEpoch(day * 86400000, isUtc: true);
      return d.year * 12 + d.month - 1;
    }

    for (final e in live) {
      final type = TxType.values[e.type];
      final a = e.amountPaise;
      switch (type) {
        case TxType.openingPrincipal:
          base += a;
          running += a;
          byDay[e.effectiveDay] = running;
        case TxType.principalRepayment:
          running -= a;
          byDay[e.effectiveDay] = running;
        case TxType.principalAdjustment:
          running += a;
          byDay[e.effectiveDay] = running;
        case TxType.interestAccrual:
        case TxType.openingInterest:
          charged[key(e.effectiveDay)] = (charged[key(e.effectiveDay)] ?? 0) + a;
        case TxType.interestCollection:
          received[key(e.effectiveDay)] =
              (received[key(e.effectiveDay)] ?? 0) + a;
        case TxType.interestAdjustment:
        case TxType.reversal:
          break;
      }
    }
    final days = byDay.keys.toList()..sort();
    final keys = {...charged.keys, ...received.keys}.toList()..sort();
    // Last 12 months with activity keeps bars readable on a phone.
    final shown = keys.length > 12 ? keys.sublist(keys.length - 12) : keys;
    return LoanSeries._(
      [for (final d in days) (d, byDay[d]!)],
      [
        for (final k in shown)
          MonthPoint(
            '${_mon[k % 12]} ${k ~/ 12}',
            _mon[k % 12],
            charged[k] ?? 0,
            received[k] ?? 0,
            0,
          ),
      ],
      base,
    );
  }

  bool get hasPrincipalTrend => principalPoints.isNotEmpty && basePrincipal > 0;
  bool get hasMonths => months.any((m) => m.due != 0 || m.received != 0);
}

/// Step line of outstanding principal over time.
class PrincipalTrendChart extends StatelessWidget {
  const PrincipalTrendChart(this.series, {super.key, this.height = 170});
  final LoanSeries series;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final pts = [...series.principalPoints];
    final today = DateTime.now();
    final todayDay =
        DateTime.utc(today.year, today.month, today.day)
            .millisecondsSinceEpoch ~/
        86400000;
    // Carry the last balance to today so the line shows the current state.
    if (pts.isNotEmpty && pts.last.$2 > 0 && pts.last.$1 < todayDay) {
      pts.add((todayDay, pts.last.$2));
    }
    if (pts.length == 1) pts.add((pts.first.$1 + 1, pts.first.$2));
    final x0 = pts.first.$1;
    final x1 = pts.last.$1;
    final span = (x1 - x0).clamp(1, 1 << 30).toDouble();
    final maxV = pts.fold<int>(0, (m, p) => p.$2 > m ? p.$2 : m);
    final top = maxV <= 0 ? 1.0 : maxV / 100 * 1.15;
    final labelStyle = t.textTheme.labelSmall?.copyWith(
      color: s.onSurfaceVariant,
    );
    String dayLabel(double v) {
      final d = DateTime.fromMillisecondsSinceEpoch(
        (x0 + v.round()) * 86400000,
        isUtc: true,
      );
      return "${_mon[d.month - 1]} '${(d.year % 100).toString().padLeft(2, '0')}";
    }

    final bar = LineChartBarData(
      spots: [for (final p in pts) FlSpot((p.$1 - x0).toDouble(), p.$2 / 100)],
      isStepLineChart: true,
      barWidth: 3,
      gradient: LinearGradient(colors: [s.tertiary, s.primary]),
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            s.primary.withValues(alpha: .30),
            s.primary.withValues(alpha: 0),
          ],
        ),
      ),
    );
    return Semantics(
      label:
          'Outstanding principal over time, now ${inr(pts.last.$2)}, started at ${inr(series.basePrincipal)}',
      child: SizedBox(
        height: height,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: span,
            minY: 0,
            maxY: top,
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: top / 4,
              getDrawingHorizontalLine: (_) => FlLine(
                color: s.outlineVariant.withValues(alpha: .5),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  interval: top / 4,
                  getTitlesWidget: (v, meta) => v == meta.max
                      ? const SizedBox.shrink()
                      : Text(
                          inr((v * 100).round(), compact: true),
                          maxLines: 1,
                          style: labelStyle,
                        ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: span / 3,
                  getTitlesWidget: (v, meta) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(dayLabel(v), style: labelStyle),
                  ),
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => s.inverseSurface,
                getTooltipItems: (spots) => [
                  for (final sp in spots)
                    LineTooltipItem(
                      '${dayLabel(sp.x)}\n${inr((sp.y * 100).round())}',
                      TextStyle(
                        color: s.onInverseSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            lineBarsData: [bar],
          ),
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 700),
        ),
      ),
    );
  }
}

/// Ring showing the share of the original principal already repaid.
class RepaidRing extends StatelessWidget {
  const RepaidRing({super.key, required this.fraction, this.size = 96});
  final double fraction;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final f = fraction.clamp(0.0, 1.0);
    return Semantics(
      label: 'Principal repaid ${(f * 100).round()} percent',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: f),
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: v,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  backgroundColor: s.outlineVariant.withValues(alpha: .5),
                  color: s.primary,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(v * 100).round()}%',
                    style: t.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'repaid',
                    style: t.textTheme.labelSmall?.copyWith(
                      color: s.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The two analysis cards shown under the hero summary.
class LoanChartsSection extends StatelessWidget {
  const LoanChartsSection(this.series, {super.key});
  final LoanSeries series;

  @override
  Widget build(BuildContext context) {
    if (!series.hasPrincipalTrend && !series.hasMonths) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (series.hasPrincipalTrend)
          ChartCard(
            title: 'Principal over time',
            subtitle: 'Outstanding principal after each repayment',
            index: 1,
            child: PrincipalTrendChart(series),
          ),
        if (series.hasPrincipalTrend && series.hasMonths)
          const SizedBox(height: 12),
        if (series.hasMonths)
          ChartCard(
            title: 'Interest by month',
            subtitle: 'Charged vs received',
            index: 2,
            child: MonthlyBars(series.months, height: 150),
          ),
      ],
    );
  }
}
