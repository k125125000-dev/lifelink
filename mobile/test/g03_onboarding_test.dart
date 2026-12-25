// G-03 bespoke polish: the onboarding metrics come from the design's own
// computed CSS (36/38 title, 56 pill button at a 24 inset, 52 header,
// ECG progress 33/66/100) instead of theme steps.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:lifelink_mobile/features/general/onboarding_art.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpScreen(
    WidgetTester tester,
    String route, {
    double textScale = 1,
  }) async {
    disableMotionForTest();
    if (textScale != 1) {
      tester.binding.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
    }
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      LifeLinkApp(key: ValueKey(route), initialLocation: route),
    );
    await pumpBounded(tester);
  }

  testWidgets('G-03 slide 1 uses the design metrics', (tester) async {
    await pumpScreen(tester, '/screen/G-03');
    expect(find.byType(LifeLinkLogoMark), findsOneWidget);
    expect(find.byType(EcgProgress), findsOneWidget);
    expect(
      tester.widget<EcgProgress>(find.byType(EcgProgress)).fraction,
      closeTo(1 / 3, .001),
    );

    final title = tester.widget<Text>(find.text('One drop.\nTwo lives.'));
    expect(title.style?.fontSize, 36);
    expect(title.style?.height, closeTo(38 / 36, .001));
    expect(title.style?.fontWeight, FontWeight.w800);
    expect(title.style?.letterSpacing, -1.26);

    final counter = tester.widget<Text>(find.text('1 / 3'));
    expect(counter.style?.fontSize, 13);
    expect(counter.style?.fontWeight, FontWeight.w700);
    final skip = tester.widget<Text>(find.text('Skip'));
    expect(skip.style?.fontSize, 14);
    expect(skip.style?.fontWeight, FontWeight.w700);

    final button = tester.widget<LLButton>(find.byType(LLButton));
    expect(button.borderRadius, 28);
    final size = tester.getSize(find.byType(LLButton));
    expect(size.width, 350);
    expect(size.height, greaterThanOrEqualTo(56));
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-03 slides 2 and 3 match the design scenes', (tester) async {
    await pumpScreen(tester, '/screen/G-03');
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Help is closer\nthan you think.'), findsOneWidget);
    expect(find.text('Stylized scene · sample data'), findsOneWidget);
    expect(
      tester.widget<EcgProgress>(find.byType(EcgProgress)).fraction,
      closeTo(2 / 3, .001),
    );

    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Your blood.\nTheir tomorrow.'), findsOneWidget);
    expect(find.text('Get alerted'), findsOneWidget);
    expect(find.text('Give'), findsOneWidget);
    expect(find.text('Get thanked'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Nearby requests'), findsOneWidget);
    expect(find.text('Thank-you'), findsOneWidget);
    expect(
      find.textContaining('Free and voluntary.'),
      findsOneWidget,
    );
    expect(find.text('Medical safety information'), findsOneWidget);
    expect(
      tester.widget<EcgProgress>(find.byType(EcgProgress)).fraction,
      1,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Get started'));
    await pumpBounded(tester);
    expect(
      tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
      'G-04',
    );
  });

  testWidgets('G-03 slide 3 stays usable at 200% text', (tester) async {
    await pumpScreen(tester, '/screen/G-03', textScale: 2);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Get alerted'), findsOneWidget);
    expect(find.text('Free and voluntary. '
        'Staff verify every request.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-03 Urdu counter stays LTR inside RTL at 200%', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-02', textScale: 2);
    await tester.scrollUntilVisible(
      find.text('اردو'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('اردو'));
    await pumpBounded(tester);
    await tester.scrollUntilVisible(
      find.text('جاری رکھیں').last,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('جاری رکھیں').last);
    await pumpBounded(tester);

    final screen = find.byType(GeneralScreen);
    expect(tester.widget<GeneralScreen>(screen).screenId, 'G-03');
    expect(Directionality.of(tester.element(screen)), TextDirection.rtl);
    expect(
      Directionality.of(tester.element(find.text('1 / 3'))),
      TextDirection.ltr,
    );
    final title = tester.widget<Text>(
      find.text('ایک قطرہ۔\nدو زندگیاں۔'),
    );
    expect(title.style?.letterSpacing, 0);
    expect(
      tester.widget<EcgProgress>(find.byType(EcgProgress)).fraction,
      closeTo(1 / 3, .001),
    );
    expect(tester.takeException(), isNull);
  });
}
