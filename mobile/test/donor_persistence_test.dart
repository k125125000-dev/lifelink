import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:lifelink_mobile/features/requester/request_activity_screen.dart';
import 'package:lifelink_mobile/features/requester/requester_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpDonor(WidgetTester tester, String id) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: '/donor/$id'));
    await pumpBounded(tester);
  }

  testWidgets('D-01 self-reported profile stays clear at 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpDonor(tester, 'D-01');
    expect(
      find.textContaining('self-reported, not medical clearance'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Continue'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-02 blood groups remain LTR in Urdu at 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur'}),
    });
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-02'));
    await pumpBounded(tester);

    expect(
      Directionality.of(tester.element(find.byType(DonorRegistrationScreen))),
      TextDirection.rtl,
    );
    await tester.scrollUntilVisible(
      find.text('O-'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<Text>(find.text('O-')).textDirection,
      TextDirection.ltr,
    );
    await tester.tap(find.text('O-'));
    await pumpBounded(tester);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    expect(store.mapValue('profile')['bloodGroup'], 'O-');
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-01 and D-02 save sample profile edits locally', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-01');
    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    await tester.enterText(field('Full name'), 'Demo Donor');
    await tester.enterText(field('Birth month and year · MM/YYYY'), '04/1992');
    await tester.scrollUntilVisible(
      find.text('Gender'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(field('Gender'), 'Woman');
    await tester.scrollUntilVisible(
      find.text('Weight · kg'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(field('Weight · kg'), '65');
    await tester.scrollUntilVisible(
      find.text('City and area'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(field('City and area'), 'Sample area');
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);

    await tester.tap(find.text('O+'));
    await pumpBounded(tester);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    final profile = store.mapValue('profile');
    expect(profile['name'], 'Demo Donor');
    expect(profile['birthMonth'], '04');
    expect(profile['birthYear'], '1992');
    expect(profile['gender'], 'Woman');
    expect(profile['bloodGroup'], 'O+');
  });

  testWidgets('D-06 persists availability on this device', (tester) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-06');
    final availabilitySwitch = find.byType(Switch).first;
    await tester.ensureVisible(availabilitySwitch);
    await tester.tap(availabilitySwitch);
    await pumpBounded(tester);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    expect(store.boolValue('availability'), isTrue);
  });

  testWidgets('D-06 shows sample alert, campaign and submitted request', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-06');
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await tester.scrollUntilVisible(
      find.text('Sample donor alert'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(find.text('Sample donor alert'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Campaigns near you'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(find.text('Campaigns near you'), findsOneWidget);

    store.setValue('requests', [
      {
        'id': 'sample-request-from-requester',
        'state': 'waiting',
        'bloodGroup': 'B+',
        'units': '2 units',
        'hospital': 'Sample Hospital',
        'sample': true,
      },
    ]);
    await pumpBounded(tester);
    expect(find.text('Requester-submitted sample request'), findsOneWidget);
    expect(
      find.textContaining(
        'Sample request · \u2066B+ ·\u2069 2 units · Sample Hospital',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Review sample alert'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Review sample alert'));
    await pumpBounded(tester);
    expect(find.byType(DonorRegistrationScreen), findsNothing);
    expect(
      store.stringValue('activeDonorRequestId'),
      'sample-request-from-requester',
    );
  });

  testWidgets('D-06 supports Urdu RTL at 200 percent text', (tester) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpDonor(tester, 'D-06');
    await tester.scrollUntilVisible(
      find.text('الرٹس کے لیے دستیاب'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('الرٹس کے لیے دستیاب'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await pumpBounded(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'D-06 navigation links open activity, request, inbox and profile',
    (tester) async {
      disableMotionForTest();
      await pumpDonor(tester, 'D-06');

      await tester.tap(find.text('Activity'));
      await pumpBounded(tester);
      expect(find.byType(RequestActivityScreen), findsOneWidget);
      GoRouter.of(
        tester.element(find.byType(RequestActivityScreen)),
      ).go('/donor/D-06');
      await pumpBounded(tester);

      await tester.tap(find.text('Need blood'));
      await pumpBounded(tester);
      expect(find.byType(RequesterHomeScreen), findsOneWidget);
      GoRouter.of(
        tester.element(find.byType(RequesterHomeScreen)),
      ).go('/donor/D-06');
      await pumpBounded(tester);

      await tester.tap(find.text('Inbox'));
      await pumpBounded(tester);
      expect(
        tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
        'G-11',
      );
      GoRouter.of(tester.element(find.byType(GeneralScreen))).go('/donor/D-06');
      await pumpBounded(tester);

      await tester.tap(find.text('Profile'));
      await pumpBounded(tester);
      expect(
        tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
        'G-12',
      );
    },
  );
}
