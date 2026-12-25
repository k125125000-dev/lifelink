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
  ('R-01', '/screen/R-01'),
  ('R-02', '/screen/R-02'),
  ('R-03', '/screen/R-03'),
];

/// Screens that also get a 200% text frame, so long labels and the docked
/// navigation are proven at the accessibility ceiling.
const _largeTextScreens = <(String, String)>[
  ('G-03', '/screen/G-03'),
  ('G-11', '/screen/G-11'),
  ('R-01', '/screen/R-01'),
  ('R-02', '/screen/R-02'),
  ('R-03', '/screen/R-03'),
];

/// The prototype's own sample content, so goldens compare like with like.
/// Used only by the `design_*` goldens; never shipped in the app.
Map<String, Object?> _designSeed(bool urdu) => {
  'profile': {
    'name': urdu ? 'عائشہ ملک' : 'Ayesha Malik',
    'bloodGroup': 'O-',
    'bloodGroupVerified': true,
    'donorSince': urdu ? 'دسمبر 2025' : 'Dec 2025',
    'availabilitySummary': urdu
        ? 'دستیاب · خاموش اوقات رات 11 سے صبح 6'
        : 'Available · quiet 11 PM to 6 AM',
    'healthAnswers': <String, Object?>{},
  },
  'donorHistory': [
    for (var i = 0; i < 3; i++) <String, Object?>{'id': 'h$i'},
  ],
  'activeDonorRequestId': 'design',
  'requests': [
    <String, Object?>{
      'id': 'design',
      'bloodGroup': 'O-',
      'component': urdu ? 'ریڈ سیلز' : 'Red cells',
      'units': urdu ? '2 یونٹ' : '2 units',
      'hospital': urdu ? 'سینٹ میری میڈیکل سینٹر' : 'St. Mary’s Medical Center',
      'urgency': 'emergency',
      'respondWithinSeconds': 2500,
      'responseWindowSeconds': 3600,
      'distanceKm': 2.0,
      'etaMinutes': 8,
    },
  ],
};

const _designVariants =
    <({String suffix, String language, String theme, double scale})>[
      (suffix: 'en_light_1x', language: 'en', theme: 'light', scale: 1),
      (suffix: 'en_dark_1x', language: 'en', theme: 'dark', scale: 1),
      (suffix: 'ur_light_1x', language: 'ur', theme: 'light', scale: 1),
      (suffix: 'ur_dark_1x', language: 'ur', theme: 'dark', scale: 1),
      (suffix: 'en_light_2x', language: 'en', theme: 'light', scale: 2),
      (suffix: 'ur_dark_2x', language: 'ur', theme: 'dark', scale: 2),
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

  final cases = [
    for (final (screenId, route) in _proofScreens)
      for (final variant in _proofVariants) (screenId, route, variant, false),
    for (final (screenId, route) in _largeTextScreens)
      (
        screenId,
        route,
        (
          suffix: 'en_light_2x',
          language: 'en',
          theme: 'light',
          scale: 2.0,
        ),
        false,
      ),
    for (final (screenId, route) in const [
      ('D-07', '/donor/D-07'),
      ('G-12', '/screen/G-12'),
    ])
      for (final variant in _designVariants) (screenId, route, variant, true),
  ];
  for (final (screenId, route, variant, design) in cases) {
    final name = '${design ? 'design_' : ''}${screenId}_${variant.suffix}';
    testWidgets('golden $name', (tester) async {
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({
          if (design) ..._designSeed(variant.language == 'ur'),
          'language': variant.language,
          'theme': variant.theme,
        }),
      });
      disableMotionForTest();
      // Real blurred shadows, so frames compare with the prototype.
      debugDisableShadows = !design;
      tester.binding.platformDispatcher.textScaleFactorTestValue =
          variant.scale;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        LifeLinkApp(key: ValueKey(name), initialLocation: route),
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
        matchesGoldenFile('goldens/$name.png'),
      );
      debugDisableShadows = true;
    });
  }
}
