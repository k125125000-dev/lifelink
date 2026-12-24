import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/catalog/widget_catalog_screen.dart';
import 'package:lifelink_mobile/design_system/app_theme.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

abstract final class LLGoldenHarness {
  static bool _fontsLoaded = false;

  // Cache a flag, not the Future: a Future created inside one test's fake
  // async zone never completes when awaited from the next test.
  static Future<void> _loadFonts() async {
    if (_fontsLoaded) return;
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
    _fontsLoaded = true;
  }

  static Future<void> pumpCatalogue(
    WidgetTester tester, {
    required Locale locale,
    required ThemeMode mode,
    double textScale = 1,
  }) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(() async {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
      await tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: LifeLinkTheme.light(),
        darkTheme: LifeLinkTheme.dark(),
        themeMode: mode,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: const WidgetCatalogScreen(),
      ),
    );
    await tester.pump();
    // Use bounded frames so non-settling production animations cannot stall
    // golden capture; MediaQuery disables motion for deterministic output.
    await tester.pump(const Duration(milliseconds: 700));
  }
}
