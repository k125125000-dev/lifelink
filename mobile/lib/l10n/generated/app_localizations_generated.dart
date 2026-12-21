import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_generated_en.dart';
import 'app_localizations_generated_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizationsGenerated
/// returned by `AppLocalizationsGenerated.of(context)`.
///
/// Applications need to include `AppLocalizationsGenerated.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations_generated.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizationsGenerated.localizationsDelegates,
///   supportedLocales: AppLocalizationsGenerated.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizationsGenerated.supportedLocales
/// property.
abstract class AppLocalizationsGenerated {
  AppLocalizationsGenerated(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizationsGenerated of(BuildContext context) {
    return Localizations.of<AppLocalizationsGenerated>(
      context,
      AppLocalizationsGenerated,
    )!;
  }

  static const LocalizationsDelegate<AppLocalizationsGenerated> delegate =
      _AppLocalizationsGeneratedDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'LifeLink'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @needBlood.
  ///
  /// In en, this message translates to:
  /// **'Need blood'**
  String get needBlood;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @catalogueTitle.
  ///
  /// In en, this message translates to:
  /// **'LifeLink widget catalogue'**
  String get catalogueTitle;

  /// No description provided for @catalogueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'F0 foundation — shared component states'**
  String get catalogueSubtitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get empty;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offline;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get success;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @sampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get sampleData;

  /// No description provided for @appearsEligible.
  ///
  /// In en, this message translates to:
  /// **'Appears eligible, confirmed by the blood bank'**
  String get appearsEligible;

  /// No description provided for @finalScreening.
  ///
  /// In en, this message translates to:
  /// **'Final screening at the centre'**
  String get finalScreening;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Connecting Humanity. Saving Lives.'**
  String get tagline;

  /// No description provided for @debugCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Open component catalogue'**
  String get debugCatalogue;

  /// No description provided for @requesterHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Requester home'**
  String get requesterHomeTitle;

  /// No description provided for @requesterHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you need. We will guide you through each step.'**
  String get requesterHomeIntro;

  /// No description provided for @requesterNeedBlood.
  ///
  /// In en, this message translates to:
  /// **'I need blood'**
  String get requesterNeedBlood;

  /// No description provided for @requesterSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo mode · Sample data'**
  String get requesterSampleLabel;

  /// No description provided for @requesterSampleActive.
  ///
  /// In en, this message translates to:
  /// **'Sample request · Emergency'**
  String get requesterSampleActive;

  /// No description provided for @requesterActiveDetails.
  ///
  /// In en, this message translates to:
  /// **'A+ · 2 units · Sample Hospital 1'**
  String get requesterActiveDetails;

  /// No description provided for @requesterPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sample hospital verification'**
  String get requesterPendingVerification;

  /// No description provided for @requesterViewRequest.
  ///
  /// In en, this message translates to:
  /// **'View request status'**
  String get requesterViewRequest;

  /// No description provided for @requesterRecentHospitals.
  ///
  /// In en, this message translates to:
  /// **'Recent sample hospitals'**
  String get requesterRecentHospitals;

  /// No description provided for @requesterSampleHospital1.
  ///
  /// In en, this message translates to:
  /// **'Sample Hospital 1'**
  String get requesterSampleHospital1;

  /// No description provided for @requesterSampleHospital2.
  ///
  /// In en, this message translates to:
  /// **'Sample Hospital 2'**
  String get requesterSampleHospital2;

  /// No description provided for @requesterNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get requesterNeedHelp;

  /// No description provided for @requesterOpenHelp.
  ///
  /// In en, this message translates to:
  /// **'Open help centre'**
  String get requesterOpenHelp;

  /// No description provided for @requesterLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample request limit reached'**
  String get requesterLimitTitle;

  /// No description provided for @requesterLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Close a request before creating another in this Demo.'**
  String get requesterLimitBody;

  /// No description provided for @requesterViewRequests.
  ///
  /// In en, this message translates to:
  /// **'View my requests'**
  String get requesterViewRequests;

  /// No description provided for @requesterNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No active request'**
  String get requesterNoRequests;

  /// No description provided for @requesterNoRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Start a sample request when you are ready.'**
  String get requesterNoRequestsBody;

  /// No description provided for @requesterTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get requesterTryAgain;

  /// No description provided for @requesterOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline · sample information is available on this device.'**
  String get requesterOffline;
}

class _AppLocalizationsGeneratedDelegate
    extends LocalizationsDelegate<AppLocalizationsGenerated> {
  const _AppLocalizationsGeneratedDelegate();

  @override
  Future<AppLocalizationsGenerated> load(Locale locale) {
    return SynchronousFuture<AppLocalizationsGenerated>(
      lookupAppLocalizationsGenerated(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsGeneratedDelegate old) => false;
}

AppLocalizationsGenerated lookupAppLocalizationsGenerated(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsGeneratedEn();
    case 'ur':
      return AppLocalizationsGeneratedUr();
  }

  throw FlutterError(
    'AppLocalizationsGenerated.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
