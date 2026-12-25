// G-11 inbox: design metrics, vector medallions and Urdu bidi values.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/icons/ll_vector_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Future<void> pumpInbox(WidgetTester tester, {String language = 'en'}) async {
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': language}),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(key: ValueKey(language), initialLocation: '/screen/G-11'),
    );
    await pumpBounded(tester);
  }

  testWidgets('G-11 draws the design medallions instead of Material icons', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpInbox(tester);
    expect(find.byType(LLIconMedallion), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-11 keeps card metrics from the design', (tester) async {
    disableMotionForTest();
    await pumpInbox(tester);
    final card = tester.getSize(find.byType(LLIconMedallion).first);
    expect(card.width, 40);
    expect(card.height, 40);
    final title = tester.widget<Text>(find.text('Sample donor alert'));
    expect(title.style?.fontSize, 14);
    expect(title.style?.fontWeight, FontWeight.w700);
  });

  testWidgets('G-11 isolates the time so Urdu cannot re-order it', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpInbox(tester, language: 'ur');
    expect(
      Directionality.of(tester.element(find.byType(LLIconMedallion).first)),
      TextDirection.rtl,
    );
    final times = find.textContaining('9:00 AM');
    expect(times, findsWidgets);
    final text = tester.widgetList<Text>(times).first;
    expect(text.data!.contains('\u20669:00 AM\u2069'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-11 stays laid out at 200% text in Urdu', (tester) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpInbox(tester, language: 'ur');
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await pumpBounded(tester);
    expect(tester.takeException(), isNull);
  });

  test('every exported icon path parses to a visible shape', () {
    for (final entry in llIconPaths.entries) {
      final bounds = parseSvgPath(entry.value).getBounds();
      expect(
        bounds.width > 0 && bounds.height > 0,
        isTrue,
        reason: '${entry.key} has no drawable area',
      );
    }
  });
}
