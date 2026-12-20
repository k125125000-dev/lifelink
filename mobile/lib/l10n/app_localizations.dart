import 'package:flutter/widgets.dart';

import 'generated/app_localizations_generated.dart';

/// Thin keyed adapter for feature-owned string IDs backed by generated ARB.
class AppLocalizations {
  const AppLocalizations(this._generated);

  factory AppLocalizations.of(BuildContext context) =>
      AppLocalizations(AppLocalizationsGenerated.of(context));

  final AppLocalizationsGenerated _generated;

  static const List<Locale> supportedLocales =
      AppLocalizationsGenerated.supportedLocales;
  static const LocalizationsDelegate<AppLocalizationsGenerated> delegate =
      AppLocalizationsGenerated.delegate;

  String text(String key) => switch (key) {
    'appName' => _generated.appName,
    'home' => _generated.home,
    'activity' => _generated.activity,
    'needBlood' => _generated.needBlood,
    'inbox' => _generated.inbox,
    'profile' => _generated.profile,
    'catalogueTitle' => _generated.catalogueTitle,
    'catalogueSubtitle' => _generated.catalogueSubtitle,
    'loading' => _generated.loading,
    'empty' => _generated.empty,
    'error' => _generated.error,
    'offline' => _generated.offline,
    'success' => _generated.success,
    'donate' => _generated.donate,
    'request' => _generated.request,
    'sampleData' => _generated.sampleData,
    'appearsEligible' => _generated.appearsEligible,
    'finalScreening' => _generated.finalScreening,
    'tagline' => _generated.tagline,
    'debugCatalogue' => _generated.debugCatalogue,
    _ => throw ArgumentError.value(key, 'key', 'Unknown localization key'),
  };
}
