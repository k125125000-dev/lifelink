import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('G-21 required update keeps the Demo store link honest', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-21'));
    await pumpBounded(tester);

    expect(find.byType(GeneralScreen), findsOneWidget);
    expect(find.text('Update LifeLink to continue'), findsOneWidget);
    await tester.tap(find.text('Open app store'));
    await pumpBounded(tester);
    expect(find.text('Store link not configured'), findsOneWidget);
    expect(find.textContaining('release configuration'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
