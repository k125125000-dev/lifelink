import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../catalog/widget_catalog_screen.dart';
import '../features/donor/donor_journey_screen.dart';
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
        GoRoute(
          name: LLRouteNames.donorJourney,
          path: LLRoutePaths.donorJourneyPattern,
          builder: (_, state) {
            final requested = state.uri.queryParameters['state'];
            final pageState = DonorPageState.values.where(
              (value) => value.name == requested,
            );
            return DonorJourneyScreen(
              screenId: state.pathParameters['screenId'] ?? '',
              state: pageState.isEmpty ? null : pageState.first,
            );
          },
        ),
        if (kDebugMode)
          GoRoute(
            name: LLRouteNames.catalogue,
            path: LLRoutePaths.catalogue,
            builder: (_, _) => const WidgetCatalogScreen(),
          ),
      ],
    );
