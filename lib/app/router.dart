import 'package:go_router/go_router.dart';

import '../features/borrowers/borrower_form_page.dart';
import '../features/borrowers/borrower_list_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/due/due_sheet_page.dart';
import '../features/groups/groups_page.dart';
import '../features/import/import_page.dart';
import '../features/loans/loan_detail_page.dart';
import '../features/loans/loan_form_page.dart';
import '../features/reports/reports_page.dart';
import '../features/settings/settings_page.dart';
import '../features/shell/shell.dart';

GoRouter buildRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => Shell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/borrowers',
              builder: (_, _) => const BorrowerListPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/due', builder: (_, _) => const DueSheetPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/groups', builder: (_, _) => const GroupsPage()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/borrowers/:id/loans/new',
      builder: (_, s) =>
          LoanFormPage(borrowerId: int.parse(s.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/loans/:id',
      builder: (_, s) =>
          LoanDetailPage(loanId: int.parse(s.pathParameters['id']!)),
    ),
    GoRoute(path: '/reports', builder: (_, _) => const ReportsPage()),
    GoRoute(
      path: '/reports/statement/:id',
      builder: (_, st) => ReportViewPage(
        kind: 'statement',
        borrowerId: int.parse(st.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/reports/:kind',
      builder: (_, st) => ReportViewPage(kind: st.pathParameters['kind']!),
    ),
    GoRoute(path: '/import', builder: (_, _) => const ImportPage()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    GoRoute(
      path: '/borrowers/new',
      builder: (_, _) => const BorrowerFormPage(),
    ),
    GoRoute(
      path: '/borrowers/:id/edit',
      builder: (_, s) =>
          BorrowerFormPage(borrowerId: int.parse(s.pathParameters['id']!)),
    ),
  ],
);
