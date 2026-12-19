import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../catalog/widget_catalog_screen.dart';
import '../shell/app_shell.dart';
import 'app_routes.dart';

GoRouter createLifeLinkRouter({String initialLocation = LLRoutePaths.catalogue}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: LLRoutePaths.root, redirect: (_, __) => LLRoutePaths.catalogue),
        GoRoute(name: LLRouteNames.catalogue, path: LLRoutePaths.catalogue, builder: (_, __) => const WidgetCatalogScreen()),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => LifeLinkShell(navigationShell: navigationShell),
          branches: [
            _branch(LLRouteNames.home, LLRoutePaths.home, 'Home'),
            _branch(LLRouteNames.activity, LLRoutePaths.activity, 'Activity'),
            _branch(LLRouteNames.needBlood, LLRoutePaths.needBlood, 'Need blood'),
            _branch(LLRouteNames.inbox, LLRoutePaths.inbox, 'Inbox'),
            _branch(LLRouteNames.profile, LLRoutePaths.profile, 'Profile'),
          ],
        ),
        GoRoute(name: LLRouteNames.request, path: LLRoutePaths.requestPattern, builder: (context, state) => Scaffold(appBar: AppBar(title: const Text('Request route placeholder')), body: Center(child: Text('Request ${state.pathParameters['id']}')))),
      ],
    );

StatefulShellBranch _branch(String name, String path, String title) => StatefulShellBranch(routes: [GoRoute(name: name, path: path, builder: (_, __) => FoundationTab(title: title))]);
