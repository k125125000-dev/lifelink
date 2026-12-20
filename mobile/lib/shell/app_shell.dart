import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/widgets/foundation_widgets.dart';
import '../l10n/app_localizations.dart';

/// Shared five-destination shell for the mobile feature routes.
class LifeLinkShell extends StatelessWidget {
  const LifeLinkShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: LLBottomNav(
      selectedIndex: navigationShell.currentIndex,
      labels: [
        AppLocalizations.of(context).text('home'),
        AppLocalizations.of(context).text('activity'),
        AppLocalizations.of(context).text('needBlood'),
        AppLocalizations.of(context).text('inbox'),
        AppLocalizations.of(context).text('profile'),
      ],
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
    ),
  );
}
