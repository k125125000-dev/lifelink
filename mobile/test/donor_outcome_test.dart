import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_qr_token.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:lifelink_mobile/features/donor/donor_library_screen.dart';
import 'package:lifelink_mobile/features/requester/request_activity_screen.dart';
import 'package:lifelink_mobile/features/requester/request_closure_screen.dart';
import 'package:lifelink_mobile/features/requester/request_status_timeline_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  Future<Map<String, Object?>> seedStore({
    required String gender,
    String language = 'en',
  }) async {
    final request = {
      'id': 'outcome-request',
      'state': 'arrived',
      'bloodGroup': 'A+',
      'units': 1,
      'hospital': 'Sample Hospital',
      'sample': true,
    };
    final token = DemoQrToken.issue(requestId: 'outcome-request');
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'language': language,
        'theme': 'dark',
        'activeDonorRequestId': 'outcome-request',
        'activeRequest': request,
        'requests': [request],
        'profile': {'gender': gender, 'bloodGroup': 'A+'},
        'demoQr': token.toMap(),
      }),
    });
    return request;
  }

  Future<void> scan(
    WidgetTester tester,
    String outcome, {
    String scanLabel = 'Simulate staff scan',
  }) async {
    await tester.scrollUntilVisible(
      find.text(scanLabel),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text(scanLabel));
    await pumpBounded(tester);
    await tester.tap(find.text(outcome));
    await pumpBounded(tester);
  }

  testWidgets('D-15 filters saved sample history and links to requests', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'donorHistory': [
          {
            'id': 'history-2025',
            'donatedAt': '2025-04-12T12:00:00.000Z',
            'bloodGroup': 'A+',
            'hospital': 'Sample Centre 2025',
            'sample': true,
            'readOnly': true,
          },
          {
            'id': 'history-2026',
            'donatedAt': '2026-02-03T12:00:00.000Z',
            'bloodGroup': 'O+',
            'hospital': 'Sample Centre 2026',
            'sample': true,
            'readOnly': true,
          },
        ],
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-15'));
    await pumpBounded(tester);

    expect(find.text('Activity'), findsNWidgets(2));
    expect(find.text('Sample Centre 2025'), findsOneWidget);
    expect(find.text('Sample Centre 2026'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '2025'));
    await pumpBounded(tester);
    expect(find.text('Sample Centre 2025'), findsOneWidget);
    expect(find.text('Sample Centre 2026'), findsNothing);

    await tester.tap(find.text('Requests'));
    await pumpBounded(tester);
    expect(find.byType(RequestActivityScreen), findsOneWidget);
  });

  testWidgets('Donated creates read-only history, cooldown and R-10 closure', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Woman');
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);
    await scan(tester, 'Donated');
    expect(find.text('Thank you for showing up'), findsOneWidget);

    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.mapValue('activeRequest')['state'], 'fulfilled');
    expect(store.listValue('donorHistory'), hasLength(1));
    final history = store.listValue('donorHistory').single;
    final donatedAt = DateTime.parse(history['donatedAt']! as String);
    final expectedCooldown = donatedAt.add(const Duration(days: 112));
    expect(
      store.intValue('cooldownUntil'),
      expectedCooldown.millisecondsSinceEpoch,
    );

    GoRouter.of(
      tester.element(find.byType(DonorJourneyScreen)),
    ).go('/donor/D-14');
    await pumpBounded(tester);
    expect(
      find.textContaining('Sample configuration · medical review pending'),
      findsOneWidget,
    );
    expect(find.textContaining('Next eligible date'), findsOneWidget);

    GoRouter.of(
      tester.element(find.byType(DonorJourneyScreen)),
    ).go('/donor/D-15');
    await pumpBounded(tester);
    expect(find.byType(DonorLibraryScreen), findsOneWidget);
    expect(
      find.textContaining('Sample donation · staff-recorded'),
      findsOneWidget,
    );
    expect(find.text('Read-only sample history'), findsOneWidget);

    GoRouter.of(
      tester.element(find.byType(DonorLibraryScreen)),
    ).go('/screen/R-07');
    await pumpBounded(tester);
    expect(find.byType(RequestStatusTimelineScreen), findsOneWidget);
    expect(find.text('Fulfilled'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Close request'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.textContaining('Close request'));
    await pumpBounded(tester);
    expect(find.byType(RequestClosureScreen), findsOneWidget);
  });

  testWidgets('J1 donor-to-donation journey works in Urdu at 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Woman', language: 'ur');
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);

    await scan(tester, 'عطیہ کیا', scanLabel: 'اسٹاف اسکین کی نقل کریں');
    expect(find.text('آنے کا شکریہ'), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.mapValue('activeRequest')['state'], 'fulfilled');
    expect(store.listValue('donorHistory'), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('J1 donor-to-donation journey works in English at 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Woman');
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);

    await scan(tester, 'Donated');
    expect(find.text('Thank you for showing up'), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.mapValue('activeRequest')['state'], 'fulfilled');
    expect(store.listValue('donorHistory'), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('J3 donor deferral journey remains neutral in Urdu at 200%', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Not set', language: 'ur');
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);

    await scan(tester, 'ملتوی', scanLabel: 'اسٹاف اسکین کی نقل کریں');
    expect(find.text('آج عطیہ ممکن نہیں'), findsWidgets);
    expect(find.textContaining('وجہ بتانا ضروری نہیں'), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.stringValue('donorOutcome'), 'deferred');
    expect(store.listValue('donorHistory'), isEmpty);
    expect(store.intValue('cooldownUntil'), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('J3 donor deferral journey remains neutral in English at 200%', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Not set');
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);

    await scan(tester, 'Deferred');
    expect(find.text('Not able to donate today'), findsWidgets);
    expect(find.textContaining('No reason is needed'), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.stringValue('donorOutcome'), 'deferred');
    expect(store.listValue('donorHistory'), isEmpty);
    expect(store.intValue('cooldownUntil'), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Deferred keeps neutral copy and does not create a donation', (
    tester,
  ) async {
    disableMotionForTest();
    await seedStore(gender: 'Not set');
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);
    await scan(tester, 'Deferred');

    expect(find.text('Not able to donate today'), findsWidgets);
    expect(find.textContaining('No reason is needed'), findsOneWidget);
    expect(find.textContaining('illness'), findsNothing);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.stringValue('donorOutcome'), 'deferred');
    expect(store.mapValue('activeRequest')['state'], 'searching');
    expect(store.listValue('donorHistory'), isEmpty);
    expect(store.intValue('cooldownUntil'), 0);
  });
}
