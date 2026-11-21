import 'package:go_router/go_router.dart';

import '../features/borrowers/borrower_form_page.dart';
import '../features/borrowers/borrower_list_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/groups/groups_page.dart';
import '../features/shell/shell.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: '/',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => Shell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/borrowers', builder: (_, _) => const BorrowerListPage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/groups', builder: (_, _) => const GroupsPage()),
            ]),
          ],
        ),
        GoRoute(path: '/borrowers/new', builder: (_, _) => const BorrowerFormPage()),
        GoRoute(
          path: '/borrowers/:id/edit',
          builder: (_, s) => BorrowerFormPage(borrowerId: int.parse(s.pathParameters['id']!)),
        ),
      ],
    );
