import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app/splash_screen.dart';
import 'package:lifelink_mobile/design_system/app_theme.dart';
import 'package:lifelink_mobile/design_system/motion_preferences.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _splash({required bool disableAnimations}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: child!,
  ),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: const LifeLinkSplashScreen(),
);

Finder _splashFade() => find.descendant(
  of: find.byType(LifeLinkSplashScreen),
  matching: find.byType(FadeTransition),
);

Widget _loadingButton({required bool disableAnimations}) => MaterialApp(
  theme: LifeLinkTheme.light(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: child!,
  ),
  home: const Scaffold(
    body: Center(
      child: LLButton(label: 'Loading', state: LLButtonState.loading),
    ),
  ),
);

void main() {
  tearDown(() => LLMotionPreferences.disableAnimationsForTest = false);

  testWidgets('reduced motion completes the splash entrance immediately', (
    tester,
  ) async {
    await tester.pumpWidget(_splash(disableAnimations: true));
    final fade = tester.widget<FadeTransition>(_splashFade());
    expect(fade.opacity.value, 1);
  });

  testWidgets(
    'test override disables splash animation without MediaQuery flag',
    (tester) async {
      LLMotionPreferences.disableAnimationsForTest = true;
      await tester.pumpWidget(_splash(disableAnimations: false));
      final fade = tester.widget<FadeTransition>(_splashFade());
      expect(fade.opacity.value, 1);
    },
  );

  testWidgets('normal motion still runs the splash entrance', (tester) async {
    await tester.pumpWidget(_splash(disableAnimations: false));
    final fade = tester.widget<FadeTransition>(_splashFade());
    expect(fade.opacity.value, lessThan(1));
    await tester.pump(const Duration(milliseconds: 700));
    final completedFade = tester.widget<FadeTransition>(_splashFade());
    expect(completedFade.opacity.value, 1);
  });

  testWidgets('reduced motion makes loading progress deterministic', (
    tester,
  ) async {
    await tester.pumpWidget(_loadingButton(disableAnimations: true));
    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.value, 0.62);
  });

  testWidgets('test override stops the loading indicator loop', (tester) async {
    LLMotionPreferences.disableAnimationsForTest = true;
    await tester.pumpWidget(_loadingButton(disableAnimations: false));
    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.value, 0.62);
  });

  testWidgets('loading progress remains indeterminate when motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(_loadingButton(disableAnimations: false));
    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.value, isNull);
  });
}
