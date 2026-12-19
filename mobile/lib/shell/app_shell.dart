import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design_system/widgets/foundation_widgets.dart';
import '../l10n/app_localizations.dart';

class LifeLinkShell extends StatelessWidget {
  const LifeLinkShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;
  @override
  Widget build(BuildContext context) => Scaffold(body: navigationShell, bottomNavigationBar: LLBottomNav(selectedIndex: navigationShell.currentIndex, inboxBadge: 2, labels: [AppLocalizations.of(context).text('home'), AppLocalizations.of(context).text('activity'), AppLocalizations.of(context).text('needBlood'), AppLocalizations.of(context).text('inbox'), AppLocalizations.of(context).text('profile')], onDestinationSelected: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex)));
}

class FoundationTab extends StatelessWidget {
  const FoundationTab({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(appBar: LLAppBar(title: title), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('${loc.text('appName')} · $title\nF0 shell placeholder', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge))));
  }
}
