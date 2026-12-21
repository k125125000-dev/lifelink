import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_qr_token.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:lifelink_mobile/features/donor/donor_library_screen.dart';
import 'package:lifelink_mobile/features/requester/request_closure_screen.dart';
import 'package:lifelink_mobile/features/requester/request_status_timeline_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  Future<Map<String, Object?>> seedStore({required String gender}) async {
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
        'activeDonorRequestId': 'outcome-request',
        'activeRequest': request,
        'requests': [request],
        'profile': {'gender': gender, 'bloodGroup': 'A+'},
        'demoQr': token.toMap(),
      }),
    });
    return request;
  }

  Future<void> scan(WidgetTester tester, String outcome) async {
    await tester.scrollUntilVisible(
      find.text('Simulate staff scan'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Simulate staff scan'));
    await pumpBounded(tester);
    await tester.tap(find.text(outcome));
    await pumpBounded(tester);
  }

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
