import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  test('DemoStore persists language, theme, and large-text settings', () async {
    SharedPreferences.setMockInitialValues({});
    final store = DemoStore();
    await store.load();
    store
      ..setValue('language', 'ur')
      ..setValue('theme', 'dark')
      ..setValue('largeText', true);
    await store.flush();

    final prefs = await SharedPreferences.getInstance();
    final values = jsonDecode(prefs.getString(DemoStore.storageKey)!) as Map;
    expect(values['language'], 'ur');
    expect(values['theme'], 'dark');
    expect(values['largeText'], isTrue);
    store.dispose();
  });

  testWidgets('app restores persisted locale, theme and large-text mode', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'language': 'ur',
        'theme': 'dark',
        'largeText': true,
      }),
    });
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-02'));
    await pumpBounded(tester);

    expect(find.text('زبان منتخب کریں'), findsWidgets);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      MediaQuery.textScalerOf(
        tester.element(find.text('زبان منتخب کریں').first),
      ).scale(1),
      greaterThan(1),
    );
  });
}
