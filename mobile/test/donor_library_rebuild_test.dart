import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_library_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('D-16 shows labelled sample campaigns and filters them', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-16'));
    await pumpBounded(tester);

    expect(find.text('Campaigns near you'), findsOneWidget);
    expect(find.text('Community Blood Drive'), findsOneWidget);
    expect(find.text('Campus Blood Camp'), findsOneWidget);
    expect(find.text('Selected · Demo sample'), findsOneWidget);
    expect(find.text('Demo sample'), findsNWidgets(2));
    await tester.ensureVisible(find.text('This week'));
    await tester.tap(find.text('This week'));
    await pumpBounded(tester);
    expect(find.text('Community Blood Drive'), findsOneWidget);
    expect(find.text('Campus Blood Camp'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-16 campaign cards remain usable in Urdu RTL at 200%', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-16'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorLibraryScreen))),
      TextDirection.rtl,
    );
    expect(find.text('آپ کے قریب مہمات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final state in ['loading', 'empty', 'error', 'offline', 'success']) {
    testWidgets('D-16 renders $state state', (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/donor/D-16?state=$state'),
      );
      await pumpBounded(tester);
      expect(find.byType(DonorLibraryScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
