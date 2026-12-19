import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lifelink_mobile/catalog/widget_catalog_screen.dart';
import 'package:lifelink_mobile/design_system/app_theme.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';

abstract final class LLGoldenHarness {
  static Future<void> pumpCatalogue(WidgetTester tester, {required Locale locale, required ThemeMode mode, double textScale = 1}) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(MediaQuery(data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(textScale)), child: MaterialApp(locale: locale, theme: LifeLinkTheme.light(), darkTheme: LifeLinkTheme.dark(), themeMode: mode, supportedLocales: AppLocalizations.supportedLocales, localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate], home: const WidgetCatalogScreen())));
    await tester.pumpAndSettle();
  }
}
