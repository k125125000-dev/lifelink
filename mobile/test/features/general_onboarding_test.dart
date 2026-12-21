// TC-FR-GEN-001, TC-FR-GEN-002, TC-FR-AUTH-001/002/003: onboarding paths.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> pumpScreen(WidgetTester tester, String route) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: route));
    await pumpBounded(tester);
  }

  test('FR-GEN-001 screen IDs are explicit app routes', () {
    expect(LLRoutePaths.mobileScreen('G-02'), '/screen/G-02');
    expect(LLRoutePaths.mobileScreen('G-06'), '/screen/G-06');
    expect(LLRoutePaths.mobileScreen('G-08'), '/screen/G-08');
    expect(LLRoutePaths.mobileScreen('G-14'), '/screen/G-14');
    expect(LLRoutePaths.mobileScreen('G-22'), '/screen/G-22');
  });

  testWidgets('FR-GEN-001 language choice switches to Urdu and continues', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-02');
    await tester.tap(find.text('اردو'));
    await pumpBounded(tester);
    expect(
      find.text(
        'پیش نظارہ: اردو منتخب کرنے پر ترتیب دائیں سے بائیں ہو جاتی ہے۔',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('جاری رکھیں'));
    await pumpBounded(tester);
    expect(find.byType(GeneralScreen), findsOneWidget);
    expect(find.text('ایک قطرہ، دو زندگیاں'), findsOneWidget);
  });

  testWidgets('FR-GEN-002 onboarding has three slides and safety copy', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-03');
    expect(find.text('One drop. Two lives.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Help is closer than you think.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Your blood. Their tomorrow.'), findsOneWidget);
    await tester.tap(find.text('Medical safety information'));
    await pumpBounded(tester);
    expect(
      find.textContaining('Final screening takes place at the centre.'),
      findsOneWidget,
    );
  });

  testWidgets('FR-NOT-010 urgent filter never shows update rows', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-11');
    expect(find.text('No urgent messages'), findsOneWidget);
    expect(find.text('Sample request update'), findsNothing);

    await tester.tap(find.text('Updates'));
    await pumpBounded(tester);
    expect(find.text('Sample request update'), findsOneWidget);
    expect(
      find.text('This request has been completed, thank you.'),
      findsOneWidget,
    );
  });

  testWidgets('FR-AUTH-009 consent remains locked until summary is read', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-08');
    final accept = find.widgetWithText(LLButton, 'Accept and continue · Demo');
    expect(tester.widget<LLButton>(accept).onPressed, isNull);
    expect(
      find.textContaining('Final screening takes place at the centre.'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await pumpBounded(tester);
    expect(tester.widget<LLButton>(accept).onPressed, isNotNull);
  });

  testWidgets('FR-AUTH-005 requires an explicit role choice', (tester) async {
    await pumpScreen(tester, '/screen/G-07');
    final continueButton = find.widgetWithText(LLButton, 'Continue');
    expect(tester.widget<LLButton>(continueButton).onPressed, isNull);

    await tester.tap(find.text('I need blood'));
    await pumpBounded(tester);
    expect(tester.widget<LLButton>(continueButton).onPressed, isNotNull);
  });

  testWidgets('FR-AUTH-001 phone entry validates before continuing', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-05');
    await tester.tap(find.text('Continue').last);
    await pumpBounded(tester);
    expect(
      find.text('Enter a 10-digit mobile number after +92.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('phone-input')),
      '3001234567',
    );
    await tester.tap(find.text('Continue').last);
    await pumpBounded(tester);
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
  });

  testWidgets('FR-AUTH-002/003 Demo OTP is labelled, local and never sent', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-06');
    expect(find.textContaining('246810'), findsWidgets);
    expect(find.textContaining('SMS'), findsWidgets);
    await tester.enterText(find.byKey(const ValueKey('otp-input')), '246810');
    await tester.tap(find.byType(LLButton).first);
    await pumpBounded(tester);
    expect(find.byType(GeneralScreen), findsOneWidget);
    expect(
      find.text('Choose how to take part').evaluate().isNotEmpty ||
          find.text('اپنا کردار منتخب کریں').evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets(
    'UX-003 general screens expose loading, empty, error and offline variants',
    (tester) async {
      for (final state in ['loading', 'empty', 'error', 'offline']) {
        await pumpScreen(tester, '/screen/G-04?state=$state');
        expect(find.byType(GeneralScreen), findsOneWidget, reason: state);
        if (state == 'loading') {
          expect(find.byType(LLSkeleton), findsOneWidget);
        }
        if (state == 'empty') {
          expect(find.text('No information yet'), findsOneWidget);
        }
        if (state == 'error') {
          expect(find.text('This screen could not load'), findsOneWidget);
        }
        if (state == 'offline') {
          expect(find.text('You are offline'), findsOneWidget);
        }
      }
    },
  );
}
