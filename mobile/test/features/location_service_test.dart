import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/core/location/location_service.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('D-10 starts foreground location only in consented live mode', (
    tester,
  ) async {
    disableMotionForTest();
    final service = FakeLocationService();
    addTearDown(service.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LocationServiceScope(
        service: service,
        child: const LifeLinkApp(initialLocation: '/donor/D-10'),
      ),
    );
    await pumpBounded(tester);
    expect(service.startCount, 0, reason: 'Demo must not access device GPS');

    await tester.pumpWidget(const SizedBox.shrink());
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'liveMode': true,
        'liveLocationConsent': true,
      }),
    });
    await tester.pumpWidget(
      LocationServiceScope(
        service: service,
        child: const LifeLinkApp(initialLocation: '/donor/D-10'),
      ),
    );
    await pumpBounded(tester);
    expect(service.startCount, 1);
    expect(service.isTracking, isTrue);

    service.emit(const LocationFix(latitude: 31, longitude: 73));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('I have arrived'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('I have arrived'));
    await pumpBounded(tester);
    expect(service.stopCount, 1);
    expect(service.isTracking, isFalse);
  });
}
