import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/widgets.dart';

/// One aggregated bar: a group's interest and principal still due (paise).
class DueGroupBar {
  const DueGroupBar(this.name, this.interest, this.principal);
  final String name;
  final int interest, principal;
  int get total => interest + principal;
}

/// Month overview: donut (collected / pending / overdue) and per-group bars.
/// Built only from aggregated numbers, never per-row widgets.
class DueOverview extends StatelessWidget {
  const DueOverview({
    super.key,
    required this.collected,
    required this.pending,
    required this.overdue,
    required this.groups,
  });
  final int collected, pending, overdue;
  final List<DueGroupBar> groups; // already sorted, top N

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final still = reduceMotion(context);
    final dur = still ? Duration.zero : const Duration(milliseconds: 700);
    final total = collected + pending + overdue;
    final slices = <(String, int, Color)>[
      ('Collected', collected, cs.primary),
      ('Pending', pending, cs.tertiary),
      ('Overdue', overdue, cs.error),
    ].where((s) => s.$2 > 0).toList();
    final maxBar = groups.fold<int>(0, (m, g) => g.total > m ? g.total : m);
    final intColor = cs.primary, prinColor = cs.secondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        children: [
          FadeSlideIn(
            index: 1,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This month', style: t.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (total == 0)
                      const SizedBox(
                        height: 60,
                        child: Center(child: Text('Nothing to chart')),
                      )
                    else
                      Semantics(
                        label:
                            'Chart: ${slices.map((s) => '${s.$1} ${inr(s.$2, compact: true)}').join(', ')}',
                        child: Row(
                          children: [
                            SizedBox(
                              width: 140,
                              height: 140,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  PieChart(
                                    PieChartData(
                                      sections: [
                                        for (final s in slices)
                                          PieChartSectionData(
                                            value: s.$2.toDouble(),
                                            color: s.$3,
                                            radius: 20,
                                            showTitle: false,
                                          ),
                                      ],
                                      centerSpaceRadius: 50,
                                      sectionsSpace: 2,
                                      startDegreeOffset: -90,
                                      pieTouchData: PieTouchData(
                                        enabled: false,
                                      ),
                                    ),
                                    duration: dur,
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Total',
                                        style: t.textTheme.labelSmall?.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        inr(total, compact: true),
                                        style: t.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                children: [
                                  for (final s in slices)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: s.$3,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.$1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            '${inr(s.$2, compact: true)} · ${(s.$2 * 100 / total).round()}%',
                                            style: t.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (groups.isNotEmpty && maxBar > 0)
            FadeSlideIn(
              index: 2,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Due by group', style: t.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _Dot(intColor),
                          const SizedBox(width: 6),
                          Text('Interest', style: t.textTheme.bodySmall),
                          const SizedBox(width: 14),
                          _Dot(prinColor),
                          const SizedBox(width: 6),
                          Text('Principal', style: t.textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final g in groups)
                        Semantics(
                          label:
                              '${g.name}: interest ${inr(g.interest, compact: true)}, principal ${inr(g.principal, compact: true)}',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        g.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: t.textTheme.bodySmall,
                                      ),
                                    ),
                                    Text(
                                      inr(g.total, compact: true),
                                      style: t.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: g.total / maxBar),
                                  duration: dur,
                                  curve: Curves.easeOutCubic,
                                  builder: (_, f, _) => ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: SizedBox(
                                      height: 10,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: (f * 1000).round().clamp(
                                              0,
                                              1000,
                                            ),
                                            child: Row(
                                              children: [
                                                if (g.interest > 0)
                                                  Expanded(
                                                    flex: g.interest,
                                                    child: ColoredBox(
                                                      color: intColor,
                                                      child:
                                                          const SizedBox.expand(),
                                                    ),
                                                  ),
                                                if (g.principal > 0)
                                                  Expanded(
                                                    flex: g.principal,
                                                    child: ColoredBox(
                                                      color: prinColor,
                                                      child:
                                                          const SizedBox.expand(),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: (1000 - f * 1000)
                                                .round()
                                                .clamp(0, 1000),
                                            child: ColoredBox(
                                              color: cs.surfaceContainerHighest,
                                              child: const SizedBox.expand(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
