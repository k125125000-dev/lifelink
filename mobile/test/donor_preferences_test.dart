import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_library_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('D-19 availability and quiet hours persist across restart', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-19'));
    await pumpBounded(tester);

    final availability = find.widgetWithText(
      SwitchListTile,
      'Available for requests',
    );
    final quietHours = find.widgetWithText(SwitchListTile, 'Quiet hours');
    expect(availability, findsOneWidget);
    expect(quietHours, findsOneWidget);
    await tester.ensureVisible(availability);
    await tester.tap(availability);
    await pumpBounded(tester);
    await tester.ensureVisible(quietHours);
    await tester.tap(quietHours);
    await pumpBounded(tester);

    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorLibraryScreen)),
    );
    await store.flush();
    expect(store.boolValue('availability'), isTrue);
    expect(store.boolValue('quietHours'), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-19'));
    await pumpBounded(tester);
    final restoredStore = DemoStoreScope.of(
      tester.element(find.byType(DonorLibraryScreen)),
    );
    expect(restoredStore.boolValue('availability'), isTrue);
    expect(restoredStore.boolValue('quietHours'), isFalse);
  });
}
