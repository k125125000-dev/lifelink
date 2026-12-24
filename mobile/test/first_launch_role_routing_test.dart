import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/core/permissions/permission_service.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:lifelink_mobile/features/requester/requester_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> enterRole(WidgetTester tester, String role) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        initialLocation: '/screen/G-07',
        permissionService: FakePermissionService(),
      ),
    );
    await pumpBounded(tester);
    await tester.tap(
      find.text(role == 'donor' ? 'I want to donate' : 'I need blood'),
    );
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);

    await tester.drag(find.byType(ListView).first, const Offset(0, -1400));
    await pumpBounded(tester);
    await tester.tap(find.text('I agree and continue'));
    await pumpBounded(tester);
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);
    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);
  }

  testWidgets('G-09 does not grant alerts; Not now only advances', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final permissions = FakePermissionService();
    await tester.pumpWidget(
      LifeLinkApp(
        initialLocation: '/screen/G-09',
        permissionService: permissions,
      ),
    );
    await pumpBounded(tester);

    var store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    expect(store.boolValue('notificationsEnabled'), isFalse);
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);

    expect(permissions.notificationRequestCount, 0);
    expect(find.text('Help that starts close to you'), findsOneWidget);
    store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    expect(store.boolValue('notificationsEnabled'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-10 keeps area and live-location choices separate', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        initialLocation: '/screen/G-10',
        permissionService: FakePermissionService(),
      ),
    );
    await pumpBounded(tester);

    final screen = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)))
      ..setValue('role', 'requester');
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value,
      isFalse,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile).last).value,
      isFalse,
    );

    await tester.ensureVisible(find.byType(SwitchListTile).first);
    await tester.tap(find.byType(SwitchListTile).first);
    await pumpBounded(tester);
    expect(screen.boolValue('approximateLocation'), isTrue);
    expect(screen.boolValue('liveLocationConsent'), isFalse);

    await tester.ensureVisible(find.byType(SwitchListTile).last);
    await tester.tap(find.byType(SwitchListTile).last);
    await pumpBounded(tester);
    expect(screen.boolValue('approximateLocation'), isTrue);
    expect(screen.boolValue('liveLocationConsent'), isTrue);

    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);
    expect(find.byType(RequesterHomeScreen), findsOneWidget);
  });

  testWidgets('saved requester role routes G-10 to R-01', (tester) async {
    disableMotionForTest();
    await enterRole(tester, 'requester');
    expect(find.byType(RequesterHomeScreen), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(RequesterHomeScreen)),
    );
    await store.flush();
    expect(store.stringValue('role'), 'requester');
    expect(store.boolValue('termsAccepted'), isTrue);
  });

  testWidgets('saved donor role routes G-10 to donor registration D-01', (
    tester,
  ) async {
    disableMotionForTest();
    await enterRole(tester, 'donor');
    expect(find.byType(DonorRegistrationScreen), findsOneWidget);
    expect(find.text('Tell us about you'), findsOneWidget);
    expect(
      find.textContaining('self-reported, not medical clearance'),
      findsOneWidget,
    );
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    expect(store.stringValue('role'), 'donor');
    expect(store.boolValue('termsAccepted'), isTrue);
  });
}
