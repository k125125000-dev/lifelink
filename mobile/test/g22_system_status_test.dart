import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('G-22 online check still states Demo does not sync', (
    tester,
  ) async {
    disableMotionForTest();
    final originalProbe = DemoStore.connectivityProbe;
    DemoStore.connectivityProbe = () async => true;
    addTearDown(() => DemoStore.connectivityProbe = originalProbe);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-22'));
    await pumpBounded(tester);
    await pumpBounded(tester);

    expect(find.text('Connection detected'), findsOneWidget);
    expect(find.textContaining('Queued actions are not sent'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
