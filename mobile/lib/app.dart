import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_router.dart';
import 'app/app_routes.dart';
import 'design_system/app_theme.dart';
import 'l10n/app_localizations.dart';

class LifeLinkApp extends StatefulWidget {
  const LifeLinkApp({super.key, this.initialLocation = LLRoutePaths.splash});
  final String initialLocation;
  @override
  State<LifeLinkApp> createState() => _LifeLinkAppState();
}

class _LifeLinkAppState extends State<LifeLinkApp> {
  Locale _locale = const Locale('en');
  late final GoRouter _router = createLifeLinkRouter(
    initialLocation: widget.initialLocation,
    onLocaleChanged: (languageCode) {
      if (!mounted) return;
      setState(() => _locale = Locale(languageCode));
    },
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'LifeLink',
    debugShowCheckedModeBanner: false,
    theme: LifeLinkTheme.light(),
    darkTheme: LifeLinkTheme.dark(),
    routerConfig: _router,
    locale: _locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
  );
}
