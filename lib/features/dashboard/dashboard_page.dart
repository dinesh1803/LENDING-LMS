import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';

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
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar.large(title: const Text('Lending'), actions: [
          IconButton(tooltip: 'Reports', icon: const Icon(Icons.bar_chart_rounded), onPressed: () => context.push('/reports')),
          IconButton(tooltip: 'Settings and backup', icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/settings')),
        ]),
        SliverPadding(
          padding: kPagePadding,
          sliver: SliverList.list(children: [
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
                      Text('Active borrowers',
                          style: t.textTheme.labelLarge
                              ?.copyWith(color: t.colorScheme.onPrimary)),
                      const SizedBox(height: 6),
                      CountUpText(borrowers,
                          style: t.textTheme.displayMedium?.copyWith(
                              color: t.colorScheme.onPrimary,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                          'Outstanding principal ${inr(principal, compact: true)}\nPending interest ${inr(interest, compact: true)}',
                          style: t.textTheme.bodySmall?.copyWith(
                              color: t.colorScheme.onPrimary
                                  .withValues(alpha: .85))),
                    ]),
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                  child: _StatCard(
                      index: 1,
                      icon: Icons.folder_copy_outlined,
                      label: 'Groups',
                      value: groups,
                      onTap: () => context.go('/groups'))),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      index: 3,
                      icon: Icons.event_note_outlined,
                      label: 'Due sheet',
                      onTap: () => context.go('/due'))),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      index: 2,
                      icon: Icons.person_add_alt_1_outlined,
                      label: 'Add borrower',
                      onTap: () => context.push('/borrowers/new'))),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.index,
      required this.icon,
      required this.label,
      this.value,
      this.onTap});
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
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: t.colorScheme.primary),
              const SizedBox(height: 10),
              if (value != null)
                CountUpText(value!, style: t.textTheme.headlineSmall),
              Text(label, style: t.textTheme.bodyMedium),
            ]),
          ),
        ),
      ),
    );
  }
}
