import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

class Shell extends ConsumerWidget {
  const Shell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overdue = ref.watch(homeStatsProvider).value?.overdueLoans ?? 0;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Borrowers',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: overdue > 0,
              label: Text(overdue > 99 ? '99+' : '$overdue'),
              child: const Icon(Icons.event_note_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: overdue > 0,
              label: Text(overdue > 99 ? '99+' : '$overdue'),
              child: const Icon(Icons.event_note),
            ),
            label: 'Due',
            tooltip: overdue > 0 ? 'Due, $overdue overdue' : 'Due',
          ),
          const NavigationDestination(
            icon: Icon(Icons.folder_copy_outlined),
            selectedIcon: Icon(Icons.folder_copy),
            label: 'Groups',
          ),
        ],
      ),
    );
  }
}
