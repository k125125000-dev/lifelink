import 'dart:async' show unawaited;
import 'dart:math' show max;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_router.dart';
import 'app/app_routes.dart';
import 'core/permissions/permission_service.dart';
import 'data/demo_store.dart';
import 'design_system/app_theme.dart';
import 'design_system/quality/depth.dart';
import 'l10n/app_localizations.dart';

class LifeLinkApp extends StatefulWidget {
  const LifeLinkApp({
    super.key,
    this.initialLocation = LLRoutePaths.splash,
    this.permissionService = const PlatformPermissionService(),
  });

  /// Explicit local Demo entry that never prompts the operating system.
  /// Production/device runs use the default platform service above.
  factory LifeLinkApp.demo({
    Key? key,
    String initialLocation = LLRoutePaths.splash,
  }) => LifeLinkApp(
    key: key,
    initialLocation: initialLocation,
    permissionService: FakePermissionService(),
  );
  final String initialLocation;
  final PermissionService permissionService;
  @override
  State<LifeLinkApp> createState() => _LifeLinkAppState();
}

class _LifeLinkAppState extends State<LifeLinkApp> {
  final DemoStore _demoStore = DemoStore();
  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;
  bool _largeSimpleMode = false;
  late final GoRouter _router = createLifeLinkRouter(
    initialLocation: widget.initialLocation,
    onLocaleChanged: (languageCode) {
      _demoStore.setValue('language', languageCode);
      if (!mounted) return;
      setState(() => _locale = Locale(languageCode));
    },
    onThemeChanged: (themeMode) {
      _demoStore.setValue('theme', themeMode.name);
      if (!mounted) return;
      setState(() => _themeMode = themeMode);
    },
    themeMode: _themeMode,
    onLargeSimpleChanged: (enabled) {
      _demoStore.setValue('largeText', enabled);
      if (!mounted) return;
      setState(() => _largeSimpleMode = enabled);
    },
    largeSimpleMode: _largeSimpleMode,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_restoreDemoPreferences());
  }

  Future<void> _restoreDemoPreferences() async {
    await _demoStore.load();
    if (!mounted) return;
    final theme = ThemeMode.values.where(
      (mode) => mode.name == _demoStore.stringValue('theme'),
    );
    setState(() {
      _locale = Locale(_demoStore.stringValue('language', fallback: 'en'));
      _themeMode = theme.isEmpty ? ThemeMode.system : theme.first;
      _largeSimpleMode = _demoStore.boolValue('largeText');
    });
  }

  @override
  void dispose() {
    _router.dispose();
    _demoStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PermissionServiceScope(
    service: widget.permissionService,
    child: DemoStoreScope(
      notifier: _demoStore,
      child: MaterialApp.router(
        title: 'LifeLink',
        debugShowCheckedModeBanner: false,
        theme: LifeLinkTheme.light(),
        darkTheme: LifeLinkTheme.dark(),
        themeMode: _themeMode,
        routerConfig: _router,
        builder: (context, child) {
          final content = child ?? const SizedBox.shrink();
          if (!_largeSimpleMode) return LLAtmosphere(child: content);
          final mediaQuery = MediaQuery.of(context);
          final scale = max(1.3, mediaQuery.textScaler.scale(1));
          return LLAtmosphere(
            child: MediaQuery(
              data: mediaQuery.copyWith(textScaler: TextScaler.linear(scale)),
              child: content,
            ),
          );
        },
        locale: _locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
}
