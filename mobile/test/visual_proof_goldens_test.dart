import 'dart:convert';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

const _proofScreens = <(String, String)>[
  ('G-01', '/splash'),
  ('G-03', '/screen/G-03'),
  ('D-06', '/donor/D-06'),
  ('D-07', '/donor/D-07'),
  ('G-11', '/screen/G-11'),
  ('G-12', '/screen/G-12'),
];

const _proofVariants =
    <({String suffix, String language, String theme, double scale})>[
      (suffix: 'en_light_1x', language: 'en', theme: 'light', scale: 1),
      (suffix: 'ur_dark_2x', language: 'ur', theme: 'dark', scale: 2),
    ];

void main() {
  setUpAll(() async {
    final latin = FontLoader('Plus Jakarta Sans')
      ..addFont(
        rootBundle.load(
          'assets/fonts/plus_jakarta/PlusJakartaSans-Variable.ttf',
        ),
      );
    await latin.load();
    final urdu = FontLoader('Noto Nastaliq Urdu')
      ..addFont(
        rootBundle.load(
          'assets/fonts/noto_nastaliq_urdu/NotoNastaliqUrdu-Variable.ttf',
        ),
      );
    await urdu.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  for (final (screenId, route) in _proofScreens) {
    for (final variant in _proofVariants) {
      testWidgets('$screenId golden ${variant.suffix}', (tester) async {
        SharedPreferences.setMockInitialValues({
          DemoStore.storageKey: jsonEncode({
            'language': variant.language,
            'theme': variant.theme,
          }),
        });
        disableMotionForTest();
        tester.binding.platformDispatcher.textScaleFactorTestValue =
            variant.scale;
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          LifeLinkApp(
            key: ValueKey('$screenId-${variant.suffix}'),
            initialLocation: route,
          ),
        );
        await pumpBounded(tester);
        // Decode asset images first so they appear in the captured frame.
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            await precacheImage((element.widget as Image).image, element);
          }
        });
        await pumpBounded(tester);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(LifeLinkApp),
          matchesGoldenFile('goldens/${screenId}_${variant.suffix}.png'),
        );
      });
    }
  }
}
