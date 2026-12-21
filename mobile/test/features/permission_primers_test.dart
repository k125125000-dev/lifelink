import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/core/permissions/permission_service.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpRoute(
    WidgetTester tester,
    String route,
    FakePermissionService permissions,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(route),
        initialLocation: route,
        permissionService: permissions,
      ),
    );
    await pumpBounded(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }

  testWidgets('G-09 records a granted notification permission', (tester) async {
    final permissions = FakePermissionService()
      ..notificationRequestResult = PermissionOutcome.granted;
    await pumpRoute(tester, '/screen/G-09', permissions);

    await scrollTo(tester, find.text('Allow alerts'));
    await tester.tap(find.text('Allow alerts'));
    await pumpBounded(tester);

    expect(permissions.notificationRequestCount, 1);
    expect(find.text('Alerts allowed'), findsOneWidget);
    expect(
      DemoStoreScope.of(
        tester.element(find.byType(Scaffold)),
      ).boolValue('notificationsEnabled'),
      isTrue,
    );
  });

  testWidgets('G-09 denied notification permission remains usable', (
    tester,
  ) async {
    final permissions = FakePermissionService()
      ..notificationRequestResult = PermissionOutcome.denied;
    await pumpRoute(tester, '/screen/G-09', permissions);

    await scrollTo(tester, find.text('Allow alerts'));
    await tester.tap(find.text('Allow alerts'));
    await pumpBounded(tester);
    expect(find.text('Allow alerts'), findsOneWidget);
    await scrollTo(tester, find.textContaining('Notifications are off'));
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    expect(permissions.notificationRequestCount, 1);

    await scrollTo(tester, find.text('Not now'));
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);
    expect(find.text('Help that starts close to you'), findsOneWidget);
    expect(permissions.notificationRequestCount, 1);
  });

  testWidgets('G-09 Not now advances without requesting permission', (
    tester,
  ) async {
    final permissions = FakePermissionService();
    await pumpRoute(tester, '/screen/G-09', permissions);

    await scrollTo(tester, find.text('Not now'));
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);

    expect(permissions.notificationRequestCount, 0);
    expect(find.text('Help that starts close to you'), findsOneWidget);
  });

  testWidgets('G-09 permanent denial offers system settings', (tester) async {
    final permissions = FakePermissionService()
      ..notificationRequestResult = PermissionOutcome.permanentlyDenied;
    await pumpRoute(tester, '/screen/G-09', permissions);

    await scrollTo(tester, find.text('Allow alerts'));
    await tester.tap(find.text('Allow alerts'));
    await pumpBounded(tester);
    await scrollTo(tester, find.text('Open settings'));
    expect(find.text('Open settings'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await pumpBounded(tester);
    expect(permissions.settingsOpened, isTrue);
  });

  testWidgets('G-10 requests location only after opt-in and handles denial', (
    tester,
  ) async {
    final permissions = FakePermissionService()
      ..areaRequestResult = LocationOutcome.denied;
    await pumpRoute(tester, '/screen/G-10', permissions);

    expect(permissions.areaRequestCount, 0);
    expect(permissions.preciseRequestCount, 0);
    await tester.tap(find.byType(Switch).first);
    await pumpBounded(tester);
    expect(permissions.areaRequestCount, 1);
    await scrollTo(tester, find.textContaining('Location access is off'));
    expect(find.textContaining('Location access is off'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-10 keeps live-location opt-in separate and precise', (
    tester,
  ) async {
    final permissions = FakePermissionService()
      ..areaRequestResult = LocationOutcome.approximate
      ..preciseRequestResult = LocationOutcome.precise;
    await pumpRoute(tester, '/screen/G-10', permissions);

    await tester.tap(find.byType(Switch).first);
    await pumpBounded(tester);
    expect(permissions.areaRequestCount, 1);
    expect(permissions.preciseRequestCount, 0);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);

    await tester.tap(find.byType(Switch).last);
    await pumpBounded(tester);
    expect(permissions.preciseRequestCount, 1);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isTrue);
  });

  testWidgets('D-04 requests location only on opt-in and denial is safe', (
    tester,
  ) async {
    final permissions = FakePermissionService()
      ..areaRequestResult = LocationOutcome.denied;
    await pumpRoute(tester, '/donor/D-04', permissions);

    expect(permissions.areaRequestCount, 0);
    await tester.scrollUntilVisible(
      find.text('Approximate area for matching'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(Switch).first);
    await pumpBounded(tester);
    expect(permissions.areaRequestCount, 1);
    await tester.scrollUntilVisible(
      find.textContaining('Location access is off'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Location access is off'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Not now'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);
    expect(find.textContaining('Registration complete'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-10 permanent location denial does not block continue', (
    tester,
  ) async {
    final permissions = FakePermissionService()
      ..areaRequestResult = LocationOutcome.permanentlyDenied;
    await pumpRoute(tester, '/screen/G-10', permissions);

    await tester.tap(find.byType(Switch).first);
    await pumpBounded(tester);
    await scrollTo(tester, find.text('Open settings'));
    expect(find.text('Open settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
