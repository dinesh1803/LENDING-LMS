import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'charts.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets.dart';

Duration _anim(BuildContext c) =>
    reduceMotion(c) ? Duration.zero : const Duration(milliseconds: 800);

/// Colourful KPI card: tinted gradient, icon badge, money value, optional
/// delta chip, caption and sparkline.
class KpiTile extends StatelessWidget {
  const KpiTile({
    super.key,
    required this.label,
    required this.paise,
    required this.icon,
    required this.color,
    this.deltaPercent,
    this.caption,
    this.spark,
    this.index = 0,
    this.onTap,
    this.loading = false,
  });
  final String label;
  final int paise;
  final IconData icon;
  final Color color;
  final double? deltaPercent;
  final String? caption;
  final List<int>? spark;
  final int index;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final dark = t.brightness == Brightness.dark;
    final badgeFg =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black87;
    final sp = spark;
    final deco = BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.radius),
            border: Border.all(color: color.withValues(alpha: .25)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                    color.withValues(alpha: dark ? .28 : .16), s.surface),
                Color.alphaBlend(
                    color.withValues(alpha: dark ? .08 : .04), s.surface),
              ],
            ),
          );
    final body = Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(icon, size: 18, color: badgeFg),
                ),
                const Spacer(),
                if (deltaPercent != null) _DeltaChip(deltaPercent!),
              ]),
              const SizedBox(height: 12),
              if (loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: SkeletonBox(width: 90, height: 24),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedMoney(
                    paise,
                    compact: true,
                    style: t.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: s.onSurface,
                    ),
                  ),
                ),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.labelLarge
                      ?.copyWith(color: s.onSurfaceVariant)),
              if (caption != null)
                Text(caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: s.onSurfaceVariant)),
              if (!loading && sp != null && sp.length >= 2) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 28,
                  child: _Spark(values: sp, color: color),
                ),
              ],
            ],
          ),
    );
    final tile = Ink(
      decoration: deco,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radius),
        onTap: onTap,
        child: body,
      ),
    );
    final text = loading
        ? '$label, loading'
        : '$label ${inr(paise)}${caption == null ? '' : ', $caption'}';
    return FadeSlideIn(
      index: index,
      child: Semantics(
        container: true,
        button: onTap != null,
        label: text,
        excludeSemantics: true,
        onTap: onTap,
        child: Pressable(
          child: Material(
            type: MaterialType.transparency,
            child: tile,
          ),
        ),
      ),
    );
  }
}

/// Pulsing grey placeholder shown while figures load.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox(
      {super.key, this.width, this.height = 16, this.radius = 8, this.color});
  final Color? color;
  final double? width;
  final double height, radius;
  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  @override
  void initState() {
    super.initState();
    _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.color ?? Theme.of(context).colorScheme.onSurface;
    final still = reduceMotion(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: base.withValues(alpha: still ? .10 : .06 + .08 * _c.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

/// One entry of [QuickActionsRow].
class QuickAction {
  const QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;
}

/// Compact row of icon buttons with captions (min 48dp tap targets).
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key, required this.actions});
  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Row(children: [
      for (var i = 0; i < actions.length; i++)
        Expanded(
          child: FadeSlideIn(
            index: i + 1,
            child: Semantics(
              button: true,
              label: actions[i].semanticLabel ?? actions[i].label,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(Tokens.radiusSm),
                onTap: actions[i].onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 76),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: s.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(Tokens.radiusSm + 2),
                          ),
                          child: Icon(actions[i].icon,
                              color: s.onPrimaryContainer),
                        ),
                        const SizedBox(height: 6),
                        Text(actions[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: t.textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// First-run card shown when there are no borrowers yet.
class OnboardingCard extends StatelessWidget {
  const OnboardingCard({
    super.key,
    required this.onAddBorrower,
    required this.onImport,
  });
  final VoidCallback onAddBorrower, onImport;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return FadeSlideIn(
      index: 1,
      child: Card(
        color: s.secondaryContainer.withValues(alpha: .5),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.waving_hand_outlined, color: s.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Welcome! Let\'s set up your ledger',
                      style: t.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                'Add the people you lend to, then record loans and collect dues. '
                'Already keep a notebook? Bring your balances in one go.',
                style: t.textTheme.bodyMedium
                    ?.copyWith(color: s.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: onAddBorrower,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: const Text('Add your first borrower'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onImport,
                  icon: const Icon(Icons.table_view_outlined),
                  label: const Text('Import from notebook'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip(this.pct);
  final double pct;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final dark = t.brightness == Brightness.dark;
    final up = pct >= 0;
    final base = up ? const Color(0xFF2E9E5B) : const Color(0xFFD6453D);
    final fg = dark
        ? Color.alphaBlend(Colors.white.withValues(alpha: .45), base)
        : Color.alphaBlend(Colors.black.withValues(alpha: .35), base);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: base.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 12, color: fg),
        const SizedBox(width: 2),
        Text('${pct.abs().toStringAsFixed(0)}%',
            style: t.textTheme.labelSmall
                ?.copyWith(color: fg, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class _Spark extends StatelessWidget {
  const _Spark({required this.values, required this.color});
  final List<int> values;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final mx = values.reduce((a, b) => a > b ? a : b);
    final mn = values.reduce((a, b) => a < b ? a : b);
    final pad = mx == mn ? 1.0 : (mx - mn) * .1;
    return LineChart(
      LineChartData(
        minY: mn - pad,
        maxY: mx + pad,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i].toDouble()),
            ],
            isCurved: true,
            color: color,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withValues(alpha: .25), color.withValues(alpha: 0)],
              ),
            ),
          ),
        ],
      ),
      duration: _anim(context),
    );
  }
}

/// Section title with a small accent bar and an optional text button.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(children: [
      Container(
        width: 4,
        height: 20,
        decoration: BoxDecoration(
          color: t.colorScheme.primary,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      ),
      if (action != null)
        TextButton(onPressed: onAction, child: Text(action!)),
    ]);
  }
}

/// Smooth 12-month profit line with gradient area and highlighted month.
class YearProfitChart extends StatelessWidget {
  const YearProfitChart({
    super.key,
    required this.monthly,
    required this.highlightMonth,
    this.height = 200,
  });
  final List<int> monthly; // 12 values, paise, Jan..Dec
  final int highlightMonth; // 1..12
  final double height;

  static const _initials = [
    'J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'
  ];
  static const _names = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final vals = [
      for (var i = 0; i < 12; i++) i < monthly.length ? monthly[i] : 0
    ];
    if (vals.every((v) => v == 0)) {
      return SizedBox(
        height: height,
        child: Center(
            child: Text('No profit recorded yet', style: t.textTheme.bodyMedium)),
      );
    }
    final color = s.primary;
    final mx = vals.reduce((a, b) => a > b ? a : b);
    final mn = vals.reduce((a, b) => a < b ? a : b);
    final hi = (mx > 0 ? mx : 0) / 100.0;
    final lo = (mn < 0 ? mn : 0) / 100.0;
    final span = (hi - lo) <= 0 ? 1.0 : hi - lo;
    final maxY = hi + span * .12;
    final minY = lo == 0 ? 0.0 : lo - span * .12;
    final interval = (maxY - minY) / 4;
    final hl = highlightMonth - 1;
    final lineBar = LineChartBarData(
      spots: [for (var i = 0; i < 12; i++) FlSpot(i.toDouble(), vals[i] / 100)],
      isCurved: true,
      preventCurveOverShooting: true,
      barWidth: 3,
      gradient: LinearGradient(colors: [s.tertiary, s.primary]),
      dotData: FlDotData(
        getDotPainter: (spot, _, _, _) {
          final cur = spot.x.toInt() == hl;
          return FlDotCirclePainter(
            radius: cur ? 6 : 3,
            color: cur ? s.tertiary : color,
            strokeWidth: cur ? 3 : 1.5,
            strokeColor: s.surface,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .35), color.withValues(alpha: 0)],
        ),
      ),
    );
    final labelStyle =
        t.textTheme.labelSmall?.copyWith(color: s.onSurfaceVariant);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 11,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (_) => FlLine(
                color: s.outlineVariant.withValues(alpha: .5), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 46,
                interval: interval,
                getTitlesWidget: (v, meta) => v == meta.max
                    ? const SizedBox.shrink()
                    : Text(inr((v * 100).round(), compact: true),
                        maxLines: 1, style: labelStyle),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i > 11 || v != i.toDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_initials[i],
                        style: labelStyle?.copyWith(
                          color: i == hl ? s.primary : null,
                          fontWeight: i == hl ? FontWeight.w800 : null,
                        )),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => s.inverseSurface,
              getTooltipItems: (spots) => [
                for (final sp in spots)
                  LineTooltipItem(
                    '${_names[sp.x.toInt().clamp(0, 11)]}\n${inr((sp.y * 100).round(), compact: true)}',
                    TextStyle(
                        color: s.onInverseSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
          lineBarsData: [lineBar],
        ),
        duration: _anim(context),
      ),
    );
  }
}

/// Gradient header card with the headline outstanding figure.
class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.greeting,
    required this.dateText,
    required this.outstanding,
    required this.principal,
    required this.interest,
    required this.profitThisMonth,
    required this.profitYear,
    this.loading = false,
  });
  final bool loading;
  final String greeting, dateText;
  final int outstanding, principal, interest, profitThisMonth, profitYear;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    final on = s.onPrimary;
    final total = principal + interest;
    final pFrac = total <= 0 ? 0.0 : (principal / total).clamp(0.0, 1.0);
    return FadeSlideIn(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Tokens.radius + 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [s.primary, Color.lerp(s.primary, s.tertiary, .85)!],
            ),
          ),
          child: Stack(children: [
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on.withValues(alpha: .10),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -60,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on.withValues(alpha: .07),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.titleLarge
                          ?.copyWith(color: on, fontWeight: FontWeight.w700)),
                  Text(dateText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.bodyMedium
                          ?.copyWith(color: on.withValues(alpha: .8))),
                  const SizedBox(height: 18),
                  Text('Total outstanding',
                      style: t.textTheme.labelLarge
                          ?.copyWith(color: on.withValues(alpha: .8))),
                  if (loading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: SkeletonBox(width: 180, height: 36, radius: 10, color: on),
                    )
                  else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AnimatedMoney(
                      outstanding,
                      compact: true,
                      style: t.textTheme.displaySmall?.copyWith(
                          color: on, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: pFrac),
                    duration: _anim(context),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 8,
                        child: LayoutBuilder(
                          builder: (_, c) => Stack(children: [
                            Container(color: on.withValues(alpha: .3)),
                            Container(width: c.maxWidth * v, color: on),
                          ]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(
                      child: _legend(t, on, on,
                          'Principal ${inr(principal, compact: true)}'),
                    ),
                    Expanded(
                      child: _legend(t, on, on.withValues(alpha: .3),
                          'Interest ${inr(interest, compact: true)}'),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: on.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(Tokens.radiusSm),
                    ),
                    child: Row(children: [
                      Expanded(
                          child: _pill(t, on, 'This month profit', profitThisMonth)),
                      Container(
                          width: 1,
                          height: 34,
                          color: on.withValues(alpha: .3)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _pill(t, on, 'This year profit', profitYear)),
                    ]),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _legend(ThemeData t, Color on, Color dot, String text) => Row(
        children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.labelMedium
                    ?.copyWith(color: on.withValues(alpha: .9))),
          ),
        ],
      );

  Widget _pill(ThemeData t, Color on, String label, int paise) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.labelSmall
                  ?.copyWith(color: on.withValues(alpha: .85))),
          if (loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: SkeletonBox(width: 70, height: 18, color: on),
            )
          else
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedMoney(paise,
                compact: true,
                style: t.textTheme.titleMedium
                    ?.copyWith(color: on, fontWeight: FontWeight.w800)),
          ),
        ],
      );
}

/// Ranked list with palette-coloured badges and proportional bars.
class RankList extends StatelessWidget {
  const RankList({super.key, required this.items});
  final List<(String, int)> items;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    if (items.isEmpty) {
      return SizedBox(
        height: 60,
        child: Center(child: Text('Nothing to rank yet', style: t.textTheme.bodyMedium)),
      );
    }
    final mx = items.fold<int>(0, (m, e) => e.$2 > m ? e.$2 : m);
    return Column(children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Builder(builder: (_) {
              final c = chartPalette[i % chartPalette.length];
              final fg =
                  ThemeData.estimateBrightnessForColor(c) == Brightness.dark
                      ? Colors.white
                      : Colors.black87;
              return Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                child: Text('${i + 1}',
                    style: t.textTheme.labelMedium
                        ?.copyWith(color: fg, fontWeight: FontWeight.w800)),
              );
            }),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(items[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 8),
                    Text(inr(items[i].$2, compact: true),
                        maxLines: 1,
                        style: t.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 5),
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                        begin: 0,
                        end: mx <= 0 ? 0.0 : (items[i].$2 / mx).clamp(0.0, 1.0)),
                    duration: _anim(context),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 5,
                        backgroundColor: s.surfaceContainerHighest,
                        color: chartPalette[i % chartPalette.length],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
    ]);
  }
}
