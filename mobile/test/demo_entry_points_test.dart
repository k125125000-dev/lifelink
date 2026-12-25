import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/requester/requester_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> launchWelcome(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-04'));
    await pumpBounded(tester);
  }

  testWidgets('G-04 exposes labelled direct donor and requester Demo paths', (
    tester,
  ) async {
    disableMotionForTest();
    await launchWelcome(tester);
    expect(find.text('Demo mode · sample data'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Donor · Demo · sample data'));
    await tester.tap(find.text('Donor · Demo · sample data'));
    await pumpBounded(tester);
    expect(find.byType(DonorRegistrationScreen), findsOneWidget);
    final donorStore = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await donorStore.flush();
    expect(donorStore.stringValue('role'), 'donor');

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpBounded(tester);
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-04'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Requester · Demo · sample data'));
    await tester.tap(find.text('Requester · Demo · sample data'));
    await pumpBounded(tester);
    expect(find.byType(RequesterHomeScreen), findsOneWidget);
    final requesterStore = DemoStoreScope.of(
      tester.element(find.byType(RequesterHomeScreen)),
    );
    await requesterStore.flush();
    expect(requesterStore.stringValue('role'), 'requester');
  });
}
