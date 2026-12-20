import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../catalog/widget_catalog_screen.dart';
import 'app_routes.dart';
import 'splash_screen.dart';

GoRouter createLifeLinkRouter({String initialLocation = LLRoutePaths.splash}) =>
    GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: LLRoutePaths.root,
          redirect: (_, _) => LLRoutePaths.splash,
        ),
        GoRoute(
          name: LLRouteNames.splash,
          path: LLRoutePaths.splash,
          builder: (_, _) => const LifeLinkSplashScreen(),
        ),
        if (kDebugMode)
          GoRoute(
            name: LLRouteNames.catalogue,
            path: LLRoutePaths.catalogue,
            builder: (_, _) => const WidgetCatalogScreen(),
          ),
      ],
    );
