import 'package:flutter/material.dart';
import 'package:satprep/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_routes.dart';
import '../../../../core/widgets/double_back_to_close.dart';
import '../../../plan/presentation/pages/plan_page.dart';
import '../../../quiz/presentation/pages/drills_page.dart';
import '../../../quiz/presentation/pages/module_page.dart';
import '../../../vocab/presentation/pages/vocab_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final titles = [
      l10n.tabDrills,
      l10n.tabVocab,
      l10n.tabModule,
      l10n.tabPlan,
    ];
    const pages = [DrillsPage(), VocabPage(), ModulePage(), PlanPage()];

    return DoubleBackToCloseWrapper(
      message: l10n.pressBackAgainToExit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            titles[_index],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.functions_outlined),
              selectedIcon: const Icon(Icons.functions),
              label: l10n.tabDrills,
            ),
            NavigationDestination(
              icon: const Icon(Icons.abc_outlined),
              selectedIcon: const Icon(Icons.abc),
              label: l10n.tabVocab,
            ),
            NavigationDestination(
              icon: const Icon(Icons.alt_route_outlined),
              selectedIcon: const Icon(Icons.alt_route),
              label: l10n.tabModule,
            ),
            NavigationDestination(
              icon: const Icon(Icons.event_outlined),
              selectedIcon: const Icon(Icons.event),
              label: l10n.tabPlan,
            ),
          ],
        ),
      ),
    );
  }
}
