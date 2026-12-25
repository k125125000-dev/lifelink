import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('session expiration returns to sign-in route', (tester) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/screen/G-06?state=sessionExpired'),
    );
    await pumpBounded(tester);

    expect(find.text('Your session ended'), findsOneWidget);
    expect(
      find.textContaining('No unsaved sample changes were sent.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Sign in again'));
    await pumpBounded(tester);
    expect(
      tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
      'G-05',
    );
    expect(tester.takeException(), isNull);
  });

  for (final state in ['accountSuspended', 'accountUnderReview']) {
    testWidgets('$state offers a safe Help route in Urdu at large text', (
      tester,
    ) async {
      disableMotionForTest();
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
      });
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/screen/G-12?state=$state'),
      );
      await pumpBounded(tester);

      expect(
        Directionality.of(tester.element(find.byType(GeneralScreen))),
        TextDirection.rtl,
      );
      final helpAction = find.text('مدد کھولیں');
      expect(helpAction, findsOneWidget);
      await tester.ensureVisible(helpAction);
      await pumpBounded(tester);
      await tester.tap(helpAction);
      await pumpBounded(tester);
      expect(
        tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
        'G-17',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
