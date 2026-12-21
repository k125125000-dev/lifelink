import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/requester/requester_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> enterRole(WidgetTester tester, String role) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-07'));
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
    await tester.tap(find.text('Accept and continue · Demo'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await pumpBounded(tester);
    await tester.tap(find.text('Not now'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await pumpBounded(tester);
    await tester.tap(find.text('Continue · Demo'));
    await pumpBounded(tester);
  }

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
    expect(find.text('Donor basics'), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    expect(store.stringValue('role'), 'donor');
    expect(store.boolValue('termsAccepted'), isTrue);
  });
}
