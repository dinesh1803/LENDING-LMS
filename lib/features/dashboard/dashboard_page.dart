import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/auto_backup.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final borrowers = ref.watch(borrowerCountProvider).value ?? 0;
    final groups = ref.watch(groupSummariesProvider).value?.length ?? 0;
    final bals = ref.watch(balancesProvider).value?.values ?? const [];
    final principal = bals.fold<int>(0, (s, b) => s + b.principal);
    final interest = bals.fold<int>(0, (s, b) => s + b.interest);
    final on = t.colorScheme.onPrimary;
    final dueTotal = (ref.watch(dueSheetProvider).value ?? const []).fold<int>(
      0,
      (s, r) => s + r.totalDue,
    );
    return Scaffold(
      body: CustomScrollView(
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
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Tokens.radius + 4),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [t.colorScheme.primary, t.colorScheme.tertiary],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total outstanding',
                          style: t.textTheme.labelLarge?.copyWith(color: on),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedMoney(
                            principal + interest,
                            style: t.textTheme.displaySmall?.copyWith(
                              color: on,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _HeroFigure('Principal', principal, on),
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: on.withValues(alpha: .3),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _HeroFigure(
                                'Pending interest',
                                interest,
                                on,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        index: 1,
                        icon: Icons.event_available_outlined,
                        label: 'Due this month',
                        money: dueTotal,
                        onTap: () => context.go('/due'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        index: 2,
                        icon: Icons.people_outline,
                        label: 'Active borrowers',
                        value: borrowers,
                        onTap: () => context.go('/borrowers'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Quick actions', style: t.textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Action(
                        index: 3,
                        icon: Icons.person_add_alt_1_outlined,
                        label: 'Add borrower',
                        onTap: () => context.push('/borrowers/new'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Action(
                        index: 4,
                        icon: Icons.folder_copy_outlined,
                        label: groups == 1 ? '1 group' : '$groups groups',
                        onTap: () => context.go('/groups'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Action(
                        index: 5,
                        icon: Icons.bar_chart_rounded,
                        label: 'Reports',
                        onTap: () => context.push('/reports'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroFigure extends StatelessWidget {
  const _HeroFigure(this.label, this.paise, this.color);
  final String label;
  final int paise;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: t.textTheme.labelMedium?.copyWith(
              color: color.withValues(alpha: .8),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedMoney(
              paise,
              compact: true,
              style: t.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.index,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final int index;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return FadeSlideIn(
      index: index,
      child: Pressable(
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 92,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: t.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: t.textTheme.labelLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.index,
    required this.icon,
    required this.label,
    this.value,
    this.money,
    this.onTap,
  });
  final int index;
  final IconData icon;
  final String label;
  final int? value;
  final int? money;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return FadeSlideIn(
      index: index,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: t.colorScheme.primary),
                const SizedBox(height: 10),
                if (value != null)
                  CountUpText(value!, style: t.textTheme.headlineSmall),
                if (money != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedMoney(
                      money!,
                      compact: true,
                      style: t.textTheme.headlineSmall,
                    ),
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
