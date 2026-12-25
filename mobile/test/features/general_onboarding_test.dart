// TC-FR-GEN-001, TC-FR-GEN-002, TC-FR-AUTH-001/002/003: onboarding paths.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:lifelink_mobile/app/splash_screen.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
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
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      LifeLinkApp(key: ValueKey(route), initialLocation: route),
    );
    await pumpBounded(tester);
  }

  test('FR-GEN-001 screen IDs are explicit app routes', () {
    expect(LLRoutePaths.mobileScreen('G-02'), '/screen/G-02');
    expect(LLRoutePaths.mobileScreen('G-06'), '/screen/G-06');
    expect(LLRoutePaths.mobileScreen('G-08'), '/screen/G-08');
    expect(LLRoutePaths.mobileScreen('G-14'), '/screen/G-14');
    expect(LLRoutePaths.mobileScreen('G-22'), '/screen/G-22');
  });

  testWidgets('G-01 offers first-run and direct Demo entry paths', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpScreen(tester, '/splash');
    expect(find.byType(LifeLinkSplashScreen), findsOneWidget);
    expect(find.text('Continue as guest · Demo'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);
    final languageScreen = find.byType(GeneralScreen);
    expect(languageScreen, findsOneWidget);
    expect(tester.widget<GeneralScreen>(languageScreen).screenId, 'G-02');
  });

  testWidgets('FR-GEN-001 language choice switches to Urdu and continues', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-02');
    await tester.tap(find.text('اردو'));
    await pumpBounded(tester);
    final languageScreen = find.byType(GeneralScreen);
    expect(
      Directionality.of(tester.element(languageScreen)),
      TextDirection.rtl,
    );
    final languageStore = DemoStoreScope.of(tester.element(languageScreen));
    expect(languageStore.stringValue('language'), 'ur');
    expect(
      find.text(
        'پیش نظارہ: اردو منتخب کرنے پر ترتیب دائیں سے بائیں ہو جاتی ہے۔',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('جاری رکھیں'));
    await pumpBounded(tester);
    expect(find.byType(GeneralScreen), findsOneWidget);
    expect(find.text('ایک قطرہ۔\nدو زندگیاں۔'), findsOneWidget);
  });

  testWidgets('G-02 language preview remains usable at 200% text scale', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpScreen(tester, '/screen/G-02');
    await tester.scrollUntilVisible(
      find.text('اردو'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('اردو'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(GeneralScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-04 guest welcome keeps help and Demo routes explicit', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-04');
    expect(
      find.textContaining('Connect people who need blood'),
      findsOneWidget,
    );
    expect(find.text('Continue with phone number'), findsOneWidget);
    expect(find.text('Explore as guest'), findsOneWidget);
    expect(find.textContaining('Donor · Demo · sample data'), findsOneWidget);
    expect(
      find.textContaining('Requester · Demo · sample data'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('real public aggregate counts'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(find.textContaining('real public aggregate counts'), findsOneWidget);
    await tester.tap(find.text('Eligibility information'));
    await pumpBounded(tester);
    expect(
      find.textContaining('does not determine medical fitness'),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await pumpBounded(tester);
    await tester.scrollUntilVisible(
      find.text('Continue with phone number'),
      -180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Continue with phone number'));
    await pumpBounded(tester);
    expect(
      tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
      'G-05',
    );
  });

  testWidgets('G-04 welcome remains readable at 200% text scale', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpScreen(tester, '/screen/G-04');
    expect(
      find.textContaining('Connect people who need blood'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Eligibility information'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(find.text('Eligibility information'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-GEN-002 onboarding has three slides and safety copy', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-03');
    expect(find.text('One drop.\nTwo lives.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Help is closer\nthan you think.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await pumpBounded(tester);
    expect(find.text('Your blood.\nTheir tomorrow.'), findsOneWidget);
    await tester.ensureVisible(find.text('Medical safety information'));
    await pumpBounded(tester);
    await tester.tap(find.text('Medical safety information'));
    await pumpBounded(tester);
    expect(
      find.textContaining('Final screening takes place at the centre.'),
      findsOneWidget,
    );
  });

  testWidgets('G-03 remains readable at 200% text scale', (tester) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpScreen(tester, '/screen/G-03');
    expect(tester.takeException(), isNull);
    for (final title in [
      'One drop.\nTwo lives.',
      'Help is closer\nthan you think.',
      'Your blood.\nTheir tomorrow.',
    ]) {
      expect(find.text(title), findsOneWidget);
      if (title != 'Your blood.\nTheir tomorrow.') {
        await tester.ensureVisible(find.text('Next'));
        await pumpBounded(tester);
        await tester.tap(find.text('Next'));
        await pumpBounded(tester);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('G-03 Urdu RTL remains readable at 200% text scale', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpScreen(tester, '/screen/G-02');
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
    expect(find.text('ایک قطرہ۔\nدو زندگیاں۔'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('اگلا'));
    await pumpBounded(tester);
    expect(find.text('مدد آپ کے\nقریب ہے۔'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-NOT-010 inbox filters, persists read state and empty state', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-11');
    // The design opens on the "All" segment, so both sample items show.
    expect(find.text('Sample donor alert'), findsOneWidget);
    expect(find.text('Sample request update'), findsOneWidget);
    expect(find.text('2 unread'), findsOneWidget);

    await tester.tap(find.text('Updates'));
    await pumpBounded(tester);
    expect(find.text('Sample request update'), findsOneWidget);
    expect(find.text('Sample donor alert'), findsNothing);
    expect(
      find.text('Sample status · verified by sample staff'),
      findsOneWidget,
    );
    final store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    await tester.tap(find.text('Sample request update'));
    await pumpBounded(tester);
    expect(
      store
          .listValue('inbox')
          .firstWhere((item) => item['id'] == 'sample-update-01')['read'],
      isTrue,
    );

    await tester.tap(find.text('All'));
    await pumpBounded(tester);
    await tester.tap(find.text('Urgent'));
    await pumpBounded(tester);
    expect(find.text('Sample donor alert'), findsOneWidget);
    expect(find.text('Sample request update'), findsNothing);
    store.setValue('inbox', []);
    await pumpBounded(tester);
    expect(find.text('No urgent messages'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-12 profile persists role and Settings row opens G-14', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-12');
    expect(find.text('Sample donor'), findsOneWidget);
    await tester.tap(find.text('Requester'));
    await pumpBounded(tester);
    final store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    expect(store.stringValue('role'), 'requester');
    await tester.scrollUntilVisible(
      find.text('Settings'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Settings'));
    await pumpBounded(tester);
    expect(
      tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
      'G-14',
    );
  });

  testWidgets('FR-AUTH-009 consent remains locked until summary is read', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-08');
    final accept = find.widgetWithText(LLButton, 'I agree and continue');
    expect(tester.widget<LLButton>(accept).onPressed, isNull);
    expect(
      find.textContaining('Final screening is done at the centre.'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await pumpBounded(tester);
    expect(tester.widget<LLButton>(accept).onPressed, isNotNull);
  });

  testWidgets('G-08 privacy summary reflows at 200% text scale', (
    tester,
  ) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpScreen(tester, '/screen/G-08');
    final privacyCopy = find.textContaining(
      'We use your number to verify you and your area',
    );
    await tester.scrollUntilVisible(
      privacyCopy,
      140,
      scrollable: find.byType(Scrollable).first,
    );
    expect(privacyCopy, findsOneWidget);

    final accept = find.widgetWithText(LLButton, 'I agree and continue');
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await pumpBounded(tester);
    expect(tester.widget<LLButton>(accept).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-AUTH-005 requires an explicit role choice', (tester) async {
    await pumpScreen(tester, '/screen/G-07');
    expect(
      tester.widget<GeneralScreen>(find.byType(GeneralScreen)).screenId,
      'G-07',
    );
    await tester.scrollUntilVisible(
      find.text('Continue'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    final continueButton = find.byType(LLButton).last;
    expect(tester.widget<LLButton>(continueButton).onPressed, isNull);

    await tester.ensureVisible(find.text('I need blood'));
    await pumpBounded(tester);
    await tester.tap(find.text('I need blood'));
    await pumpBounded(tester);
    expect(tester.widget<LLButton>(continueButton).onPressed, isNotNull);
  });

  testWidgets('FR-AUTH-001 phone entry validates before continuing', (
    tester,
  ) async {
    await pumpScreen(tester, '/screen/G-05');
    await tester.tap(find.text('Continue · Demo'));
    await pumpBounded(tester);
    expect(
      find.text('Enter a 10-digit mobile number after +92.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('phone-input')),
      '3001234567',
    );
    await tester.tap(find.text('Continue · Demo'));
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
      find.text('How do you want to help?').evaluate().isNotEmpty ||
          find.text('آپ کس طرح مدد کرنا چاہیں گے؟').evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets('G-05 to G-07 remain usable at 200% text scale', (tester) async {
    disableMotionForTest();
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await pumpScreen(tester, '/screen/G-05');
    expect(find.text('Enter your mobile number'), findsOneWidget);
    final phoneLayoutException = tester.takeException();
    expect(phoneLayoutException, isNull, reason: '$phoneLayoutException');

    await pumpScreen(tester, '/screen/G-06');
    await tester.enterText(find.byKey(const ValueKey('otp-input')), '246810');
    await tester.tap(find.byType(LLButton).first);
    await pumpBounded(tester);
    expect(find.text('How do you want to help?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('I need blood'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('I need blood'));
    await pumpBounded(tester);
    expect(tester.takeException(), isNull);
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
