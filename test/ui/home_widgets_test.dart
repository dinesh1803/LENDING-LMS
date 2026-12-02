import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/app/home_widgets.dart';
import 'package:lms_app/app/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final cases = <String, Widget>{
    'kpi full': const KpiTile(
      label: 'Interest collected this month',
      paise: 123456789,
      icon: Icons.savings,
      color: Color(0xFFE08E0B),
      deltaPercent: -12,
      caption: 'vs last month',
      spark: [1, 5, 3, 9, 4],
    ),
    'kpi bare': const KpiTile(
      label: 'X',
      paise: 0,
      icon: Icons.savings,
      color: Color(0xFF3B82C4),
      spark: [],
    ),
    'kpi flat spark': const KpiTile(
      label: 'X',
      paise: 5,
      icon: Icons.savings,
      color: Color(0xFF3B82C4),
      deltaPercent: 12,
      spark: [0, 0, 0],
    ),
    'header': SectionHeader('A very long section title ' * 3,
        action: 'See all', onAction: () {}),
    'header plain': const SectionHeader('Top'),
    'chart': const YearProfitChart(
        monthly: [100, 200, -50, 400, 0, 900, 100, 300, 250, 800, 120, 60],
        highlightMonth: 11),
    'chart zero': const YearProfitChart(
        monthly: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], highlightMonth: 3),
    'chart empty': const YearProfitChart(monthly: [], highlightMonth: 1),
    'hero': const HeroPanel(
      greeting: 'Good evening, Ramachandran',
      dateText: 'Sunday, 22 November 2026',
      outstanding: 98765432100,
      principal: 80000000000,
      interest: 18765432100,
      profitThisMonth: 1234500,
      profitYear: 98765400,
    ),
    'hero zero': const HeroPanel(
      greeting: 'Hi',
      dateText: 'Today',
      outstanding: 0,
      principal: 0,
      interest: 0,
      profitThisMonth: 0,
      profitYear: 0,
    ),
    'rank': const RankList(items: [
      ('A very long borrower name that keeps going and going', 500000),
      ('B', 250000),
      ('C', 0),
      ('D', 1),
      ('E', 1),
      ('F', 1),
      ('G', 1),
      ('H', 1),
      ('I', 1),
    ]),
    'kpi loading': KpiTile(
      label: 'X',
      paise: 0,
      icon: Icons.savings,
      color: const Color(0xFF3B82C4),
      loading: true,
      onTap: () {},
    ),
    'hero loading': const HeroPanel(
      greeting: 'Hi',
      dateText: 'Today',
      outstanding: 0,
      principal: 0,
      interest: 0,
      profitThisMonth: 0,
      profitYear: 0,
      loading: true,
    ),
    'quick actions': QuickActionsRow(actions: [
      for (final l in ['Add borrower', 'Collect', 'New loan', 'Groups', 'Reports'])
        QuickAction(icon: Icons.add, label: l, onTap: () {}),
    ]),
    'onboarding': OnboardingCard(onAddBorrower: () {}, onImport: () {}),
    'rank empty': const RankList(items: []),
    'rank zeros': const RankList(items: [('A', 0)]),
  };

  for (final b in Brightness.values) {
    for (final e in cases.entries) {
      testWidgets('${e.key} ${b.name}', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(b),
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: w!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                if (e.key.startsWith('kpi'))
                  SizedBox(width: 160, child: e.value)
                else
                  e.value,
              ]),
            ),
          ),
        ));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
