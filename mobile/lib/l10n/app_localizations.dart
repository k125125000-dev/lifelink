import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Runtime ARB reader used until `flutter gen-l10n` is run in the real toolchain.
/// The ARB assets remain the source of truth; `flutter gen-l10n` output is also
/// configured in l10n.yaml for standard generated-code adoption.
class AppLocalizations {
  const AppLocalizations(this.locale, this._messages);
  final Locale locale;
  final Map<String, dynamic> _messages;

  static const supportedLocales = <Locale>[Locale('en'), Locale('ur')];

  String text(String key) => _messages[key]?.toString() ?? key;

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((item) => item.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final selected = locale.languageCode == 'ur' ? 'ur' : 'en';
    final raw = await rootBundle.loadString('assets/l10n/app_$selected.arb');
    return AppLocalizations(Locale(selected), jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
