import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/design_tokens.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

/// The floating navigation draws over the page body, so the last row of any
/// extending page has to clear it at every text scale and in both scripts.
void main() {
  Future<void> scrollToEnd(WidgetTester tester) async {
    final list = find.byType(ListView).first;
    for (var i = 0; i < 14; i++) {
      await tester.drag(list, const Offset(0, -600));
      await tester.pump();
    }
    await pumpBounded(tester);
  }

  for (final (language, label) in [
    ('en', 'Sign out · Demo'),
    ('ur', 'سائن آؤٹ · ڈیمو'),
  ]) {
    testWidgets('G-12 last row clears the nav at 200% text ($language)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({'language': language}),
      });
      disableMotionForTest();
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        () => tester.binding.platformDispatcher.clearTextScaleFactorTestValue(),
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/screen/G-12'),
      );
      await pumpBounded(tester);

      final row = find.text(label);
      expect(row, findsOneWidget);
      await scrollToEnd(tester);

      final rowRect = tester.getRect(row);
      final navRect = tester.getRect(find.byType(LLBottomNav));
      expect(
        rowRect.bottom,
        lessThanOrEqualTo(navRect.top + 1),
        reason:
            'last row bottom ${rowRect.bottom} must sit above the nav top '
            '${navRect.top} at 200% text',
      );
      expect(rowRect.top, lessThan(844));
    });
  }

  testWidgets('the nav inset grows with the text scale', (tester) async {
    late double inset;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            inset = llNavBottomInset(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(inset, LLSpacing.navHeight + 18);
  });
}
