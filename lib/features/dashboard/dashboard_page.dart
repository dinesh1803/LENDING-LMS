import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/charts.dart';
import '../../app/home_widgets.dart';
import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/auto_backup.dart';
import 'dashboard_charts.dart';
import 'due_sheet_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bcAsync = ref.watch(borrowerCountProvider);
    final borrowers = bcAsync.value ?? 0;
    final bals = ref.watch(balancesProvider).value?.values ?? const [];
    final principal = bals.fold<int>(0, (s, b) => s + b.principal);
    final interest = bals.fold<int>(0, (s, b) => s + b.interest);
    final series = ref.watch(profitSeriesProvider).value ?? const [];
    final groupsOut = ref.watch(groupOutstandingProvider).value ?? const [];
    final hsAsync = ref.watch(homeStatsProvider);
    final hs = hsAsync.value;
    final loading = hs == null && !hsAsync.hasError;
    final dueAsync = ref.watch(dueSheetProvider);
    final thisMonth = series.isEmpty ? null : series.last;
    final dueTotal = (dueAsync.value ?? const []).fold<int>(
      0,
      (s, r) => s + r.totalDue,
    );
    final isNew = bcAsync.hasValue && borrowers == 0;
    const gap = SizedBox(height: 16);
    final top = hs?.topBorrowers ?? const <(String, int)>[];
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeStatsProvider);
          ref.invalidate(profitSeriesProvider);
          ref.invalidate(groupOutstandingProvider);
          ref.invalidate(dueSheetProvider);
          ref.invalidate(backupHealthProvider);
          try {
            await ref.read(homeStatsProvider.future);
          } catch (_) {}
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar.large(
              title: const Text('Lending'),
              actions: [
                IconButton(
                  tooltip: 'Reports',
                  icon: const Icon(Icons.bar_chart_rounded),
                  onPressed: () => context.push('/reports'),
                ),
                IconButton(
                  tooltip: 'Settings and backup',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push('/settings'),
                ),
              ],
            ),
            SliverPadding(
              padding: kPagePadding,
              sliver: SliverList.list(
                children: [
                  const _BackupBanner(),
                  HeroPanel(
                    greeting: _greeting(),
                    dateText: fmtDate(DateTime.now()),
                    outstanding: principal + interest,
                    principal: principal,
                    interest: interest,
                    profitThisMonth: hs?.profitThisMonth ?? 0,
                    profitYear: hs?.profitYear ?? 0,
                    loading: loading,
                  ),
                  gap,
                  if (isNew) ...[
                    OnboardingCard(
                      onAddBorrower: () => context.push('/borrowers/new'),
                      onImport: () => context.push('/import'),
                    ),
                    gap,
                  ],
                  QuickActionsRow(
                    actions: [
                      QuickAction(
                        icon: Icons.person_add_alt_1_outlined,
                        label: 'Add borrower',
                        onTap: () => context.push('/borrowers/new'),
                      ),
                      QuickAction(
                        icon: Icons.event_available_outlined,
                        label: 'Collect',
                        semanticLabel: 'Collect dues',
                        onTap: () => context.go('/due'),
                      ),
                      QuickAction(
                        icon: Icons.add_card_outlined,
                        label: 'New loan',
                        semanticLabel: 'New loan, choose a borrower',
                        onTap: () => context.go('/borrowers'),
                      ),
                      QuickAction(
                        icon: Icons.folder_copy_outlined,
                        label: 'Groups',
                        onTap: () => context.go('/groups'),
                      ),
                      QuickAction(
                        icon: Icons.bar_chart_rounded,
                        label: 'Reports',
                        onTap: () => context.push('/reports'),
                      ),
                    ],
                  ),
                  gap,
                  const DueSheetCard(),
                  if (top.isNotEmpty) ...[
                    gap,
                    SectionHeader(
                      'Top borrowers',
                      action: 'See all',
                      onAction: () => context.go('/borrowers'),
                    ),
                    const SizedBox(height: 8),
                    ChartCard(
                      index: 2,
                      title: 'Largest outstanding',
                      child: RankList(items: top),
                    ),
                  ],
                  gap,
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                    children: [
                      KpiTile(
                        index: 3,
                        label: 'Profit this month',
                        paise: hs?.profitThisMonth ?? 0,
                        loading: loading,
                        icon: Icons.trending_up_rounded,
                        color: chartPalette[0],
                        deltaPercent: _delta(
                          hs?.profitThisMonth,
                          hs?.profitLastMonth,
                        ),
                        caption:
                            'Last month ${inr(hs?.profitLastMonth ?? 0, compact: true)}',
                        spark: hs?.yearMonthly,
                        onTap: () => context.push('/reports'),
                      ),
                      KpiTile(
                        index: 4,
                        label: 'Profit this year',
                        paise: hs?.profitYear ?? 0,
                        loading: loading,
                        icon: Icons.savings_outlined,
                        color: chartPalette[1],
                        deltaPercent: _delta(
                          hs?.profitYear,
                          hs?.profitLastYear,
                        ),
                        caption:
                            'Last year ${inr(hs?.profitLastYear ?? 0, compact: true)}',
                        onTap: () => context.push('/reports'),
                      ),
                      KpiTile(
                        index: 5,
                        label: 'Due this month',
                        paise: dueTotal,
                        loading: dueAsync.isLoading && !dueAsync.hasValue,
                        icon: Icons.event_available_outlined,
                        color: chartPalette[2],
                        caption: 'Tap to collect',
                        onTap: () => context.go('/due'),
                      ),
                      KpiTile(
                        index: 6,
                        label: 'Lent this month',
                        paise: hs?.disbursedThisMonth ?? 0,
                        loading: loading,
                        icon: Icons.account_balance_wallet_outlined,
                        color: chartPalette[4],
                        caption:
                            'Total lent ${inr(hs?.totalDisbursed ?? 0, compact: true)}',
                        onTap: () => context.go('/borrowers'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          index: 7,
                          icon: Icons.people_outline,
                          label: 'Active borrowers',
                          value: loading
                              ? null
                              : (hs?.activeBorrowers ?? borrowers),
                          onTap: () => context.go('/borrowers'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          index: 8,
                          icon: Icons.warning_amber_rounded,
                          label: 'Overdue loans',
                          value: loading ? null : (hs?.overdueLoans ?? 0),
                          alert: (hs?.overdueLoans ?? 0) > 0,
                          onTap: () => context.go('/due'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader('Insights'),
                  const SizedBox(height: 8),
                  Panel(
                    index: 9,
                    icon: Icons.speed_rounded,
                    title: 'Collection efficiency',
                    subtitle: 'Interest received this month vs still pending',
                    tint: chartPalette[2],
                    child: RadialGauge(
                      value: hs?.collectionRate ?? 0,
                      centerLabel:
                          '${((hs?.collectionRate ?? 0) * 100).round()}%',
                      caption: 'collected',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Panel(
                    index: 10,
                    icon: Icons.show_chart_rounded,
                    title: 'Profit trend',
                    subtitle:
                        'Interest received by month, ${DateTime.now().year}',
                    child: TrendLine(
                      values: hs?.yearMonthly ?? const [],
                      highlight: DateTime.now().month,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Panel(
                    index: 11,
                    icon: Icons.donut_large_rounded,
                    title: 'Where the money is',
                    subtitle: 'Principal vs interest still to collect',
                    tint: chartPalette[1],
                    child: SplitDonut(principal: principal, interest: interest),
                  ),
                  const SizedBox(height: 12),
                  ChartCard(
                    index: 12,
                    title: 'Interest by month (bars)',
                    subtitle: 'Your cash profit, ${DateTime.now().year}',
                    child: YearProfitChart(
                      monthly: hs?.yearMonthly ?? const [],
                      highlightMonth: DateTime.now().month,
                    ),
                  ),
                  if (thisMonth != null && thisMonth.due > 0) ...[
                    const SizedBox(height: 12),
                    ChartCard(
                      index: 12,
                      title: '${thisMonth.label} collection',
                      child: ProgressBarLabel(
                        value: thisMonth.received / thisMonth.due,
                        left:
                            'Received ${inr(thisMonth.received, compact: true)}',
                        right: 'of ${inr(thisMonth.due, compact: true)}',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ChartCard(
                    index: 12,
                    title: 'Interest, last 6 months',
                    subtitle: 'Earned on paper vs cash received',
                    child: MonthlyBars(series),
                  ),
                  if (groupsOut.length > 1) ...[
                    const SizedBox(height: 12),
                    ChartCard(
                      index: 13,
                      title: 'Outstanding by group',
                      child: DonutChart(
                        centerLabel: '${groupsOut.length}\ngroups',
                        slices: groupsOut,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double? _delta(int? now, int? before) {
  if (now == null || before == null || before <= 0) return null;
  return (now - before) * 100 / before;
}

String _greeting() {
  final h = DateTime.now().hour;
  return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.index,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.alert = false,
  });
  final bool alert;
  final int index;
  final IconData icon;
  final String label;
  final int? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return FadeSlideIn(
      index: index,
      child: Semantics(
        button: onTap != null,
        label: value == null ? '$label, loading' : '$label $value',
        excludeSemantics: true,
        child: GradientCard(
          tint: alert ? t.colorScheme.error : null,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: alert ? t.colorScheme.error : t.colorScheme.primary,
              ),
              const SizedBox(height: 10),
              if (value != null)
                CountUpText(
                  value!,
                  style: t.textTheme.headlineSmall?.copyWith(
                    color: alert ? t.colorScheme.error : null,
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: SkeletonBox(width: 40, height: 24),
                ),
              Text(
                label,
                style: t.textTheme.bodyMedium?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _nagShown = false;

/// Shown until backups work. Also asks once per app launch.
class _BackupBanner extends ConsumerStatefulWidget {
  const _BackupBanner();
  @override
  ConsumerState<_BackupBanner> createState() => _BackupBannerState();
}

class _BackupBannerState extends ConsumerState<_BackupBanner> {
  @override
  Widget build(BuildContext context) {
    final h = ref.watch(backupHealthProvider).value;
    if (h == null || h == BackupHealth.ok) return const SizedBox.shrink();
    if (h == BackupHealth.off && !_nagShown) {
      _nagShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final go = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            icon: const Icon(Icons.cloud_off_outlined),
            title: const Text('Turn on backup now'),
            content: const Text(
              'Your records live only on this phone. If it is lost, reset or the app is uninstalled, everything is gone. '
              'Pick a Google Drive folder and the app will back up there by itself.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Later'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Set up'),
              ),
            ],
          ),
        );
        if (go == true && context.mounted) {
          await context.push('/settings');
          ref.invalidate(backupHealthProvider);
        }
      });
    }
    final t = Theme.of(context);
    final msg = switch (h) {
      BackupHealth.off => 'Backup is off. Your data exists only on this phone.',
      BackupHealth.failing => 'Last backup failed. Tap to fix.',
      _ => 'No backup for over 3 days. Open the app on Wi-Fi or tap to check.',
    };
    return FadeSlideIn(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: t.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(Tokens.radius),
          child: ListTile(
            leading: Icon(
              Icons.warning_amber_rounded,
              color: t.colorScheme.onErrorContainer,
            ),
            title: Text(
              msg,
              style: TextStyle(color: t.colorScheme.onErrorContainer),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('/settings');
              ref.invalidate(backupHealthProvider);
            },
          ),
        ),
      ),
    );
  }
}
