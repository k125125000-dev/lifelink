import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'test_pump.dart';

void main() {
  testWidgets('ARB locale delegate loads English and Urdu copy', (
    tester,
  ) async {
    Future<void> pump(Locale locale) => tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) =>
              Text(AppLocalizations.of(context).text('appName')),
        ),
      ),
    );
    await pump(const Locale('en'));
    await pumpBounded(tester);
    expect(find.text('LifeLink'), findsOneWidget);
    await pump(const Locale('ur'));
    await pumpBounded(tester);
    expect(find.text('لائف لنک'), findsOneWidget);
  });
}
