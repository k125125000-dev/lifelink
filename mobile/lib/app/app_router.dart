import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/widget_catalog_screen.dart';
import '../features/donor/donor_journey_screen.dart';
import '../features/donor/donor_library_screen.dart';
import '../features/donor/donor_registration_screen.dart';
import '../features/general/general_screen.dart';
import '../features/general/srs_error_screen.dart';
import '../features/requester/donor_contact_screen.dart';
import '../features/requester/hospital_map_screen.dart';
import '../features/requester/need_blood_screen.dart';
import '../features/requester/request_activity_screen.dart';
import '../features/requester/request_blood_bank_stock_screen.dart';
import '../features/requester/request_cancel_confirmation_screen.dart';
import '../features/requester/request_closure_screen.dart';
import '../features/requester/request_live_map_screen.dart';
import '../features/requester/request_review_screen.dart';
import '../features/requester/request_series_create_screen.dart';
import '../features/requester/request_series_detail_screen.dart';
import '../features/requester/request_status_timeline_screen.dart';
import '../features/requester/requester_home_screen.dart';
import '../features/requester/requisition_upload_screen.dart';
import '../features/requester/verification_wait_screen.dart';
import 'app_routes.dart';
import 'splash_screen.dart';

GoRouter createLifeLinkRouter({
  required ValueChanged<String> onLocaleChanged,
  required ValueChanged<ThemeMode> onThemeChanged,
  required ThemeMode themeMode,
  required ValueChanged<bool> onLargeSimpleChanged,
  required bool largeSimpleMode,
  String initialLocation = LLRoutePaths.splash,
}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: LLRoutePaths.root, redirect: (_, _) => LLRoutePaths.splash),
    GoRoute(
      path: LLRoutePaths.srsErrorPattern,
      builder: (_, state) =>
          SrsErrorScreen(code: state.pathParameters['code'] ?? 'UNKNOWN'),
    ),
    GoRoute(
      name: LLRouteNames.splash,
      path: LLRoutePaths.splash,
      builder: (_, _) => const LifeLinkSplashScreen(),
    ),
    GoRoute(
      path: LLRoutePaths.mobileScreenPattern,
      builder: (_, state) {
        final screenId = state.pathParameters['screenId'] ?? '';
        final screenState = state.uri.queryParameters['state'] ?? 'success';
        if (screenId == 'R-01') {
          return RequesterHomeScreen(state: screenState);
        }
        if (screenId == 'R-02') {
          return NeedBloodScreen(state: screenState);
        }
        if (screenId == 'R-03') {
          return HospitalMapScreen(state: screenState);
        }
        if (screenId == 'R-04') {
          return RequisitionUploadScreen(state: screenState);
        }
        if (screenId == 'R-05') {
          return RequestReviewScreen(state: screenState);
        }
        if (screenId == 'R-06') {
          return VerificationWaitScreen(
            state: screenState == 'success' ? 'waiting' : screenState,
          );
        }
        if (screenId == 'R-07') {
          return RequestStatusTimelineScreen(state: screenState);
        }
        if (screenId == 'R-08') {
          return RequestLiveMapScreen(state: screenState);
        }
        if (screenId == 'R-09') {
          return DonorContactScreen(state: screenState);
        }
        if (screenId == 'R-10') {
          return RequestClosureScreen(state: screenState);
        }
        if (screenId == 'R-11') {
          return RequestActivityScreen(state: screenState);
        }
        if (screenId == 'R-12') {
          return RequestSeriesCreateScreen(state: screenState);
        }
        if (screenId == 'R-13') {
          return RequestSeriesDetailScreen(
            state: screenState,
            id: state.uri.queryParameters['id'],
          );
        }
        if (screenId == 'R-14') {
          return RequestCancelConfirmationScreen(state: screenState);
        }
        if (screenId == 'R-15') {
          return RequestBloodBankStockScreen(state: screenState);
        }
        return GeneralScreen(
          screenId: screenId,
          state: screenState,
          topic: state.uri.queryParameters['topic'] ?? 'don',
          onLocaleChanged: onLocaleChanged,
          onThemeChanged: onThemeChanged,
          themeMode: themeMode,
          onLargeSimpleChanged: onLargeSimpleChanged,
          largeSimpleMode: largeSimpleMode,
        );
      },
    ),
    GoRoute(
      name: LLRouteNames.donorJourney,
      path: LLRoutePaths.donorJourneyPattern,
      builder: (_, state) {
        final screenId = state.pathParameters['screenId'] ?? '';
        final requested = state.uri.queryParameters['state'];
        if (const {
          'D-01',
          'D-02',
          'D-03',
          'D-04',
          'D-05',
          'D-06',
        }.contains(screenId)) {
          return DonorRegistrationScreen(
            screenId: screenId,
            state: requested ?? 'success',
            returnTo: state.uri.queryParameters['returnTo'],
          );
        }
        if (const {
          'D-15',
          'D-16',
          'D-17',
          'D-18',
          'D-19',
          'D-20',
        }.contains(screenId)) {
          final libraryState = DonorLibraryState.values.where(
            (value) => value.name == requested,
          );
          return DonorLibraryScreen(
            screenId: screenId,
            state: libraryState.isEmpty ? null : libraryState.first,
          );
        }
        final pageState = DonorPageState.values.where(
          (value) => value.name == requested,
        );
        return DonorJourneyScreen(
          screenId: screenId,
          state: pageState.isEmpty ? null : pageState.first,
          alertState: screenId == 'D-07' ? requested : null,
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
