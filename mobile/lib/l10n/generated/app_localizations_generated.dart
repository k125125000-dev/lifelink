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
  /// **'Tell us what you need. We will do the rest.'**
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

  /// No description provided for @requesterGreetingWord.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get requesterGreetingWord;

  /// No description provided for @requesterRecentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get requesterRecentLabel;

  /// No description provided for @requesterDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Medical disclaimer'**
  String get requesterDisclaimer;

  /// No description provided for @requesterDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'LifeLink connects donors and blood banks. It does not give medical advice.'**
  String get requesterDisclaimerBody;

  /// No description provided for @requesterClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get requesterClose;

  /// No description provided for @activityDonations.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get activityDonations;

  /// No description provided for @activityRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get activityRequests;

  /// No description provided for @activityFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activityFilterActive;

  /// No description provided for @activityFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get activityFilterClosed;

  /// No description provided for @activityRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending verification'**
  String get activityRequestPending;

  /// No description provided for @activityRequestActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activityRequestActive;

  /// No description provided for @activityRequestReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get activityRequestReserved;

  /// No description provided for @activityRequestPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially fulfilled'**
  String get activityRequestPartial;

  /// No description provided for @activityRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get activityRequestClosed;

  /// No description provided for @activityRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get activityRequestExpired;

  /// No description provided for @activityNeededBy.
  ///
  /// In en, this message translates to:
  /// **'Needed by'**
  String get activityNeededBy;

  /// No description provided for @activityEmptyActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No active requests'**
  String get activityEmptyActiveTitle;

  /// No description provided for @activityEmptyActiveBody.
  ///
  /// In en, this message translates to:
  /// **'When you need blood, create a request and follow its progress here.'**
  String get activityEmptyActiveBody;

  /// No description provided for @activityEmptyClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'No closed requests'**
  String get activityEmptyClosedTitle;

  /// No description provided for @activityEmptyClosedBody.
  ///
  /// In en, this message translates to:
  /// **'Completed, cancelled and expired sample requests appear here.'**
  String get activityEmptyClosedBody;

  /// No description provided for @activityCreateRequest.
  ///
  /// In en, this message translates to:
  /// **'Create a request'**
  String get activityCreateRequest;

  /// No description provided for @activityOfflineSaved.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing saved sample activity from this device.'**
  String get activityOfflineSaved;

  /// No description provided for @activityErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not load your activity.'**
  String get activityErrorTitle;

  /// No description provided for @activityErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved requests are safe. Check your connection and try again.'**
  String get activityErrorBody;

  /// No description provided for @activityTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get activityTryAgain;

  /// No description provided for @seriesCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a series'**
  String get seriesCreateTitle;

  /// No description provided for @seriesCreateIntro.
  ///
  /// In en, this message translates to:
  /// **'Set up a recurring request. Each occurrence remains separately tracked.'**
  String get seriesCreateIntro;

  /// No description provided for @seriesIntervalDays.
  ///
  /// In en, this message translates to:
  /// **'Every (days)'**
  String get seriesIntervalDays;

  /// No description provided for @seriesOccurrencesCount.
  ///
  /// In en, this message translates to:
  /// **'Number of occurrences'**
  String get seriesOccurrencesCount;

  /// No description provided for @seriesFirstOccurrence.
  ///
  /// In en, this message translates to:
  /// **'First occurrence'**
  String get seriesFirstOccurrence;

  /// No description provided for @seriesChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a future date'**
  String get seriesChooseDate;

  /// No description provided for @seriesSampleDocument.
  ///
  /// In en, this message translates to:
  /// **'Attach labelled sample supporting document'**
  String get seriesSampleDocument;

  /// No description provided for @seriesDocumentPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Demo only. No real file is uploaded or shared.'**
  String get seriesDocumentPrivacy;

  /// No description provided for @seriesApprovalNote.
  ///
  /// In en, this message translates to:
  /// **'Sample staff approval is required once. If approved, it is valid for six months.'**
  String get seriesApprovalNote;

  /// No description provided for @seriesOfflineLocal.
  ///
  /// In en, this message translates to:
  /// **'Offline · this sample series is saved only on this device.'**
  String get seriesOfflineLocal;

  /// No description provided for @seriesErrorLocal.
  ///
  /// In en, this message translates to:
  /// **'The sample series could not be prepared. Nothing was sent.'**
  String get seriesErrorLocal;

  /// No description provided for @seriesSavedPending.
  ///
  /// In en, this message translates to:
  /// **'Sample series saved locally; approval is pending.'**
  String get seriesSavedPending;

  /// No description provided for @seriesOpenDetail.
  ///
  /// In en, this message translates to:
  /// **'View series details'**
  String get seriesOpenDetail;

  /// No description provided for @seriesSave.
  ///
  /// In en, this message translates to:
  /// **'Save sample series'**
  String get seriesSave;

  /// No description provided for @seriesUnitsError.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 10 units.'**
  String get seriesUnitsError;

  /// No description provided for @seriesIntervalError.
  ///
  /// In en, this message translates to:
  /// **'Enter an interval of at least one day.'**
  String get seriesIntervalError;

  /// No description provided for @seriesCountError.
  ///
  /// In en, this message translates to:
  /// **'Choose between 1 and 52 occurrences.'**
  String get seriesCountError;

  /// No description provided for @seriesDateError.
  ///
  /// In en, this message translates to:
  /// **'Choose a future first occurrence date.'**
  String get seriesDateError;

  /// No description provided for @seriesDocumentError.
  ///
  /// In en, this message translates to:
  /// **'Attach the labelled sample supporting document first.'**
  String get seriesDocumentError;

  /// No description provided for @seriesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Series details'**
  String get seriesDetailTitle;

  /// No description provided for @seriesDetailError.
  ///
  /// In en, this message translates to:
  /// **'Sample series details could not be loaded.'**
  String get seriesDetailError;

  /// No description provided for @seriesNoSeriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No series selected'**
  String get seriesNoSeriesTitle;

  /// No description provided for @seriesNoSeriesBody.
  ///
  /// In en, this message translates to:
  /// **'Create a recurring sample request to see its occurrences here.'**
  String get seriesNoSeriesBody;

  /// No description provided for @seriesStarts7DayNote.
  ///
  /// In en, this message translates to:
  /// **'Live search is scheduled to start seven days before each occurrence. Demo does not start a search.'**
  String get seriesStarts7DayNote;

  /// No description provided for @seriesOccurrencesHeading.
  ///
  /// In en, this message translates to:
  /// **'Occurrences'**
  String get seriesOccurrencesHeading;

  /// No description provided for @seriesEvery.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get seriesEvery;

  /// No description provided for @seriesDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get seriesDays;

  /// No description provided for @seriesOccurrencesShort.
  ///
  /// In en, this message translates to:
  /// **'occurrences'**
  String get seriesOccurrencesShort;

  /// No description provided for @seriesApprovalPending.
  ///
  /// In en, this message translates to:
  /// **'Pending sample staff approval'**
  String get seriesApprovalPending;

  /// No description provided for @seriesApprovalApproved.
  ///
  /// In en, this message translates to:
  /// **'Sample staff approval recorded'**
  String get seriesApprovalApproved;

  /// No description provided for @seriesApprovalValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Sample approval valid until'**
  String get seriesApprovalValidUntil;

  /// No description provided for @seriesOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Occurrence'**
  String get seriesOccurrence;

  /// No description provided for @seriesOccurrenceScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get seriesOccurrenceScheduled;

  /// No description provided for @seriesOccurrenceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get seriesOccurrenceCancelled;

  /// No description provided for @seriesDonorCommitments.
  ///
  /// In en, this message translates to:
  /// **'sample donor commitments'**
  String get seriesDonorCommitments;

  /// No description provided for @seriesSampleDonorNote.
  ///
  /// In en, this message translates to:
  /// **'Demo only · no real donors are contacted.'**
  String get seriesSampleDonorNote;

  /// No description provided for @seriesOccurrenceActionNote.
  ///
  /// In en, this message translates to:
  /// **'Only this occurrence changes. The rest of the series stays as scheduled.'**
  String get seriesOccurrenceActionNote;

  /// No description provided for @seriesRescheduleOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Reschedule this occurrence'**
  String get seriesRescheduleOccurrence;

  /// No description provided for @seriesCancelOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Cancel only this occurrence'**
  String get seriesCancelOccurrence;

  /// No description provided for @seriesCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this occurrence?'**
  String get seriesCancelConfirmTitle;

  /// No description provided for @seriesCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Only this date will be cancelled; the series and its other occurrences remain.'**
  String get seriesCancelConfirmBody;

  /// No description provided for @seriesKeepSeries.
  ///
  /// In en, this message translates to:
  /// **'Keep occurrence'**
  String get seriesKeepSeries;

  /// No description provided for @seriesConfirmCancelOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Cancel occurrence'**
  String get seriesConfirmCancelOccurrence;

  /// No description provided for @cancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequestTitle;

  /// No description provided for @cancelRequestIntro.
  ///
  /// In en, this message translates to:
  /// **'You can cancel before the request is fulfilled. Review what happens before confirming.'**
  String get cancelRequestIntro;

  /// No description provided for @cancelRequestOpenConfirm.
  ///
  /// In en, this message translates to:
  /// **'Review cancellation'**
  String get cancelRequestOpenConfirm;

  /// No description provided for @cancelRequestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get cancelRequestConfirmTitle;

  /// No description provided for @cancelRequestConsequence.
  ///
  /// In en, this message translates to:
  /// **'In Live mode, accepted donors are notified within 60 seconds and receive a thank-you. Pending alerts are withdrawn.'**
  String get cancelRequestConsequence;

  /// No description provided for @cancelRequestDemoNoNotify.
  ///
  /// In en, this message translates to:
  /// **'Demo only: cancellation is saved locally. No donor is notified and no message is sent.'**
  String get cancelRequestDemoNoNotify;

  /// No description provided for @cancelRequestKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get cancelRequestKeep;

  /// No description provided for @cancelRequestConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm cancellation'**
  String get cancelRequestConfirmButton;

  /// No description provided for @cancelRequestSaved.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled in this Demo. Donor contact is now hidden.'**
  String get cancelRequestSaved;

  /// No description provided for @cancelRequestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Only a request that is not fulfilled can be cancelled.'**
  String get cancelRequestUnavailable;

  /// No description provided for @cancelRequestNoRequest.
  ///
  /// In en, this message translates to:
  /// **'No open sample request'**
  String get cancelRequestNoRequest;

  /// No description provided for @cancelRequestOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline · cancellation is saved only on this device. No donor is notified.'**
  String get cancelRequestOffline;

  /// No description provided for @cancelRequestError.
  ///
  /// In en, this message translates to:
  /// **'The sample request could not be updated. Nothing was sent.'**
  String get cancelRequestError;

  /// No description provided for @bloodBankStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood bank stock'**
  String get bloodBankStockTitle;

  /// No description provided for @stockSampleDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Demo only · all stock labels and update times are sample data, not live bank inventory.'**
  String get stockSampleDisclaimer;

  /// No description provided for @stockUpdatedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sample status updated'**
  String get stockUpdatedPrefix;

  /// No description provided for @stockMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'minutes ago'**
  String get stockMinutesAgo;

  /// No description provided for @stockUpdatedNow.
  ///
  /// In en, this message translates to:
  /// **'Sample timestamp · current session; not a live stock feed.'**
  String get stockUpdatedNow;

  /// No description provided for @stockUnverifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Unverified · sample'**
  String get stockUnverifiedLabel;

  /// No description provided for @stockOlderThanDay.
  ///
  /// In en, this message translates to:
  /// **'Unverified · sample timestamp older than 24 hours.'**
  String get stockOlderThanDay;

  /// No description provided for @stockOk.
  ///
  /// In en, this message translates to:
  /// **'OK · sample'**
  String get stockOk;

  /// No description provided for @stockLow.
  ///
  /// In en, this message translates to:
  /// **'LOW · sample'**
  String get stockLow;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'OUT · sample'**
  String get stockOut;

  /// No description provided for @callSampleBank.
  ///
  /// In en, this message translates to:
  /// **'Call sample bank'**
  String get callSampleBank;

  /// No description provided for @stockCallDemoOnly.
  ///
  /// In en, this message translates to:
  /// **'Demo only: no call is placed and no real bank phone number is available.'**
  String get stockCallDemoOnly;

  /// No description provided for @stockEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sample banks listed'**
  String get stockEmptyTitle;

  /// No description provided for @stockEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Partner bank stock will appear here when sample records are available.'**
  String get stockEmptyBody;

  /// No description provided for @stockError.
  ///
  /// In en, this message translates to:
  /// **'Sample stock status could not be loaded.'**
  String get stockError;

  /// No description provided for @stockOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline · showing sample status only; no live inventory is available.'**
  String get stockOfflineNotice;

  /// No description provided for @stockClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get stockClose;

  /// No description provided for @viewPartnerStock.
  ///
  /// In en, this message translates to:
  /// **'View sample partner-bank stock'**
  String get viewPartnerStock;

  /// No description provided for @needBloodTitle.
  ///
  /// In en, this message translates to:
  /// **'Need blood'**
  String get needBloodTitle;

  /// No description provided for @needBloodInstruction.
  ///
  /// In en, this message translates to:
  /// **'Create a sample emergency request in a few steps.'**
  String get needBloodInstruction;

  /// No description provided for @urgencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get urgencyLabel;

  /// No description provided for @urgencyEmergency.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY'**
  String get urgencyEmergency;

  /// No description provided for @urgencyUrgent.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get urgencyUrgent;

  /// No description provided for @urgencyScheduled.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULED'**
  String get urgencyScheduled;

  /// No description provided for @bloodGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get bloodGroupLabel;

  /// No description provided for @componentLabel.
  ///
  /// In en, this message translates to:
  /// **'Component'**
  String get componentLabel;

  /// No description provided for @unitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsLabel;

  /// No description provided for @hospitalLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get hospitalLabel;

  /// No description provided for @requiredByLabel.
  ///
  /// In en, this message translates to:
  /// **'Required by'**
  String get requiredByLabel;

  /// No description provided for @componentWholeBlood.
  ///
  /// In en, this message translates to:
  /// **'Whole blood'**
  String get componentWholeBlood;

  /// No description provided for @componentRedCells.
  ///
  /// In en, this message translates to:
  /// **'Red cells'**
  String get componentRedCells;

  /// No description provided for @componentPlatelets.
  ///
  /// In en, this message translates to:
  /// **'Platelets'**
  String get componentPlatelets;

  /// No description provided for @componentPlasma.
  ///
  /// In en, this message translates to:
  /// **'Plasma'**
  String get componentPlasma;

  /// No description provided for @requiredNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get requiredNow;

  /// No description provided for @requiredInTwoHours.
  ///
  /// In en, this message translates to:
  /// **'In 2 hours'**
  String get requiredInTwoHours;

  /// No description provided for @requiredToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get requiredToday;

  /// No description provided for @requiredPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get requiredPick;

  /// No description provided for @changeHospital.
  ///
  /// In en, this message translates to:
  /// **'Choose hospital'**
  String get changeHospital;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get pickDateTime;

  /// No description provided for @deadlineInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future and within the allowed window.'**
  String get deadlineInvalid;

  /// No description provided for @unitsExceeded.
  ///
  /// In en, this message translates to:
  /// **'UNITS_EXCEEDED · Choose 10 units or fewer.'**
  String get unitsExceeded;

  /// No description provided for @selectBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Select a blood group.'**
  String get selectBloodGroup;

  /// No description provided for @selectComponent.
  ///
  /// In en, this message translates to:
  /// **'Select a component.'**
  String get selectComponent;

  /// No description provided for @selectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select a sample hospital.'**
  String get selectHospital;

  /// No description provided for @plateletPlasmaNote.
  ///
  /// In en, this message translates to:
  /// **'Platelets and plasma requests are handled through sample blood-bank stock and staff contact.'**
  String get plateletPlasmaNote;

  /// No description provided for @requestSummary.
  ///
  /// In en, this message translates to:
  /// **'Request summary'**
  String get requestSummary;

  /// No description provided for @summaryIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Add the required details to continue.'**
  String get summaryIncomplete;

  /// No description provided for @continueToRequisition.
  ///
  /// In en, this message translates to:
  /// **'Continue to requisition'**
  String get continueToRequisition;

  /// No description provided for @medicalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Medical disclaimer'**
  String get medicalDisclaimer;

  /// No description provided for @medicalDisclaimerText.
  ///
  /// In en, this message translates to:
  /// **'LifeLink coordinates donors and blood banks. It does not decide medical fitness. Final screening takes place at the centre.'**
  String get medicalDisclaimerText;

  /// No description provided for @deadlineWithinSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Within 7 days'**
  String get deadlineWithinSevenDays;

  /// No description provided for @deadlineWithinNinetyDays.
  ///
  /// In en, this message translates to:
  /// **'Within 90 days'**
  String get deadlineWithinNinetyDays;

  /// No description provided for @hospitalMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose hospital or area'**
  String get hospitalMapTitle;

  /// No description provided for @searchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search is unavailable. Enter the name and area manually.'**
  String get searchUnavailable;

  /// No description provided for @noHospitalResults.
  ///
  /// In en, this message translates to:
  /// **'No matches yet. You can enter a hospital name manually.'**
  String get noHospitalResults;

  /// No description provided for @hospitalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Hospital name or area'**
  String get hospitalSearchHint;

  /// No description provided for @sampleAreaDistance.
  ///
  /// In en, this message translates to:
  /// **'Sample area · 2.1 km'**
  String get sampleAreaDistance;

  /// No description provided for @placeMapPin.
  ///
  /// In en, this message translates to:
  /// **'Place sample pin'**
  String get placeMapPin;

  /// No description provided for @confirmHospital.
  ///
  /// In en, this message translates to:
  /// **'Confirm hospital'**
  String get confirmHospital;

  /// No description provided for @openMapSearch.
  ///
  /// In en, this message translates to:
  /// **'Search on sample map'**
  String get openMapSearch;

  /// No description provided for @requisitionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add the blood requisition'**
  String get requisitionTitle;

  /// No description provided for @requisitionPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only the verifying blood-bank staff should see this document. Photo or PDF, up to 10 MB.'**
  String get requisitionPrivate;

  /// No description provided for @useSampleDocument.
  ///
  /// In en, this message translates to:
  /// **'Attach labelled sample document'**
  String get useSampleDocument;

  /// No description provided for @documentAttached.
  ///
  /// In en, this message translates to:
  /// **'Sample document attached'**
  String get documentAttached;

  /// No description provided for @documentPending.
  ///
  /// In en, this message translates to:
  /// **'Document pending'**
  String get documentPending;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @retakeDocument.
  ///
  /// In en, this message translates to:
  /// **'Remove sample document'**
  String get retakeDocument;

  /// No description provided for @documentSizeError.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 10 MB. Choose a smaller file.'**
  String get documentSizeError;

  /// No description provided for @documentTypeError.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo or PDF.'**
  String get documentTypeError;

  /// No description provided for @documentDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: no real document is uploaded or shared.'**
  String get documentDemoNote;

  /// No description provided for @continueReview.
  ///
  /// In en, this message translates to:
  /// **'Continue to review'**
  String get continueReview;

  /// No description provided for @manualHospitalEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter hospital name manually'**
  String get manualHospitalEntry;

  /// No description provided for @requestReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check and send'**
  String get requestReviewTitle;

  /// No description provided for @holdToSend.
  ///
  /// In en, this message translates to:
  /// **'Hold to send request'**
  String get holdToSend;

  /// No description provided for @holdToSendHint.
  ///
  /// In en, this message translates to:
  /// **'Keep pressed until the progress completes. Assistive activation sends the sample request.'**
  String get holdToSendHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @requestQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved locally. It will be sent when the device is back online.'**
  String get requestQueued;

  /// No description provided for @verificationSteps.
  ///
  /// In en, this message translates to:
  /// **'Sample flow: the blood bank checks the request, then donor search may begin, and status updates appear here.'**
  String get verificationSteps;

  /// No description provided for @editRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editRequest;

  /// No description provided for @verificationStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request'**
  String get verificationStatusTitle;

  /// No description provided for @verificationWaiting.
  ///
  /// In en, this message translates to:
  /// **'The sample blood bank is reviewing your request.'**
  String get verificationWaiting;

  /// No description provided for @verificationDocumentPending.
  ///
  /// In en, this message translates to:
  /// **'Add the requisition before the sample bank can verify this request.'**
  String get verificationDocumentPending;

  /// No description provided for @verificationMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'Sample note: staff asks for a clearer requisition image.'**
  String get verificationMoreInfo;

  /// No description provided for @verificationVerified.
  ///
  /// In en, this message translates to:
  /// **'Sample verified. Donor search may now begin.'**
  String get verificationVerified;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Sample review could not verify the document. Reason: it is unreadable.'**
  String get verificationRejected;

  /// No description provided for @verificationPaused.
  ///
  /// In en, this message translates to:
  /// **'Wider search is paused until sample verification is complete.'**
  String get verificationPaused;

  /// No description provided for @verificationOverdue.
  ///
  /// In en, this message translates to:
  /// **'This sample review is taking longer than expected. No action is needed to resend.'**
  String get verificationOverdue;

  /// No description provided for @verificationSlow.
  ///
  /// In en, this message translates to:
  /// **'Sample verification is taking a little longer. Do not send the request again.'**
  String get verificationSlow;

  /// No description provided for @verificationCancelled.
  ///
  /// In en, this message translates to:
  /// **'This sample request is cancelled.'**
  String get verificationCancelled;

  /// No description provided for @sampleReviewWindow.
  ///
  /// In en, this message translates to:
  /// **'Sample configuration only · review-time estimate is not a guarantee.'**
  String get sampleReviewWindow;

  /// No description provided for @waitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingLabel;

  /// No description provided for @contactSampleBank.
  ///
  /// In en, this message translates to:
  /// **'Contact sample blood bank'**
  String get contactSampleBank;

  /// No description provided for @demoContactNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo only: no call is placed and no real contact details are available.'**
  String get demoContactNotice;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @cancelRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this sample request? The sample donor search will stop.'**
  String get cancelRequestQuestion;

  /// No description provided for @keepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get keepRequest;

  /// No description provided for @confirmCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get confirmCancelRequest;

  /// No description provided for @seeStatusTimeline.
  ///
  /// In en, this message translates to:
  /// **'See status timeline'**
  String get seeStatusTimeline;

  /// No description provided for @liveSearchPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy: requester views never show individual donor positions. Any sample map uses a coarse, rounded location.'**
  String get liveSearchPrivacy;

  /// No description provided for @statusTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get statusTimelineTitle;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get statusSubmitted;

  /// No description provided for @statusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified by sample staff'**
  String get statusVerified;

  /// No description provided for @statusSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for donors'**
  String get statusSearching;

  /// No description provided for @statusDonorsAlerted.
  ///
  /// In en, this message translates to:
  /// **'Sample donors alerted'**
  String get statusDonorsAlerted;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Donor accepted'**
  String get statusAccepted;

  /// No description provided for @statusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusOnTheWay;

  /// No description provided for @statusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived at sample centre'**
  String get statusArrived;

  /// No description provided for @statusFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Fulfilled'**
  String get statusFulfilled;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get currentStatus;

  /// No description provided for @simulateNextUpdate.
  ///
  /// In en, this message translates to:
  /// **'Simulate next sample update'**
  String get simulateNextUpdate;

  /// No description provided for @noDonorLocation.
  ///
  /// In en, this message translates to:
  /// **'Individual donor locations are not shown.'**
  String get noDonorLocation;

  /// No description provided for @statusSampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo status · Sample data'**
  String get statusSampleLabel;

  /// No description provided for @duplicateRequestWarning.
  ///
  /// In en, this message translates to:
  /// **'A similar sample request for this group and hospital was created recently. Check before sending again.'**
  String get duplicateRequestWarning;

  /// No description provided for @sendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get sendAnyway;

  /// No description provided for @contactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact from requester profile'**
  String get contactLabel;

  /// No description provided for @liveMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Live request map'**
  String get liveMapTitle;

  /// No description provided for @schematicMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Schematic sample map · not to scale'**
  String get schematicMapLabel;

  /// No description provided for @hospitalMapMarker.
  ///
  /// In en, this message translates to:
  /// **'Sample hospital'**
  String get hospitalMapMarker;

  /// No description provided for @samplePartnerBankA.
  ///
  /// In en, this message translates to:
  /// **'Sample partner bank A'**
  String get samplePartnerBankA;

  /// No description provided for @samplePartnerBankB.
  ///
  /// In en, this message translates to:
  /// **'Sample partner bank B'**
  String get samplePartnerBankB;

  /// No description provided for @sampleStockUnverified.
  ///
  /// In en, this message translates to:
  /// **'Sample stock · unverified'**
  String get sampleStockUnverified;

  /// No description provided for @sampleStockNoLive.
  ///
  /// In en, this message translates to:
  /// **'No live stock data in Demo'**
  String get sampleStockNoLive;

  /// No description provided for @sampleAlertsSimulated.
  ///
  /// In en, this message translates to:
  /// **'Donor alerts are simulated; no real donors were contacted.'**
  String get sampleAlertsSimulated;

  /// No description provided for @sampleAlertsCount.
  ///
  /// In en, this message translates to:
  /// **'Sample alerts: 3 · simulated'**
  String get sampleAlertsCount;

  /// No description provided for @acceptedSampleDonorCount.
  ///
  /// In en, this message translates to:
  /// **'Accepted sample donors: 1'**
  String get acceptedSampleDonorCount;

  /// No description provided for @sampleEtaOnly.
  ///
  /// In en, this message translates to:
  /// **'Sample ETA only · not live or guaranteed'**
  String get sampleEtaOnly;

  /// No description provided for @sampleLocationConsent.
  ///
  /// In en, this message translates to:
  /// **'Simulate sample donor\'s explicit live-location consent'**
  String get sampleLocationConsent;

  /// No description provided for @sampleLocationRounded.
  ///
  /// In en, this message translates to:
  /// **'Sample marker is rounded to about 100 m; exact donor location is never shown.'**
  String get sampleLocationRounded;

  /// No description provided for @acceptedDonorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accepted sample donors'**
  String get acceptedDonorsTitle;

  /// No description provided for @sampleDonorProfile.
  ///
  /// In en, this message translates to:
  /// **'Sample donor · Demo profile'**
  String get sampleDonorProfile;

  /// No description provided for @viewDonorContact.
  ///
  /// In en, this message translates to:
  /// **'View sample donor contact'**
  String get viewDonorContact;

  /// No description provided for @openSampleMap.
  ///
  /// In en, this message translates to:
  /// **'Open sample live map'**
  String get openSampleMap;

  /// No description provided for @donorContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor contact'**
  String get donorContactTitle;

  /// No description provided for @donorContactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contact details are available only for an accepted donor while the request is open.'**
  String get donorContactUnavailable;

  /// No description provided for @sampleVerifiedGroup.
  ///
  /// In en, this message translates to:
  /// **'Sample-verified blood group'**
  String get sampleVerifiedGroup;

  /// No description provided for @donorContactDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo only: no call or message is sent and no real phone number is available.'**
  String get donorContactDemo;

  /// No description provided for @callSampleDonor.
  ///
  /// In en, this message translates to:
  /// **'Call sample donor'**
  String get callSampleDonor;

  /// No description provided for @messageSampleDonor.
  ///
  /// In en, this message translates to:
  /// **'Message sample donor'**
  String get messageSampleDonor;

  /// No description provided for @closeRequestFeedback.
  ///
  /// In en, this message translates to:
  /// **'Close request and feedback'**
  String get closeRequestFeedback;

  /// No description provided for @closureTitle.
  ///
  /// In en, this message translates to:
  /// **'Close request'**
  String get closureTitle;

  /// No description provided for @outcomeFulfilled.
  ///
  /// In en, this message translates to:
  /// **'All requested units received'**
  String get outcomeFulfilled;

  /// No description provided for @outcomePartiallyFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Part of the request was fulfilled'**
  String get outcomePartiallyFulfilled;

  /// No description provided for @outcomeNotFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Request was not fulfilled'**
  String get outcomeNotFulfilled;

  /// No description provided for @thankYouSample.
  ///
  /// In en, this message translates to:
  /// **'Thank you. This sample note stays on this device; no donor is contacted.'**
  String get thankYouSample;

  /// No description provided for @ratingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Optional private rating'**
  String get ratingPrompt;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Optional feedback'**
  String get feedbackHint;

  /// No description provided for @feedbackPrivate.
  ///
  /// In en, this message translates to:
  /// **'Your rating is private and is not shown publicly.'**
  String get feedbackPrivate;

  /// No description provided for @submitOutcome.
  ///
  /// In en, this message translates to:
  /// **'Save outcome'**
  String get submitOutcome;

  /// No description provided for @closureSaved.
  ///
  /// In en, this message translates to:
  /// **'Outcome saved in Demo'**
  String get closureSaved;

  /// No description provided for @chooseOutcome.
  ///
  /// In en, this message translates to:
  /// **'Choose an outcome to continue.'**
  String get chooseOutcome;

  /// No description provided for @openDonorContact.
  ///
  /// In en, this message translates to:
  /// **'Open sample donor contact'**
  String get openDonorContact;

  /// No description provided for @srsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We could not complete that step'**
  String get srsErrorTitle;

  /// No description provided for @srsErrorHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Help'**
  String get srsErrorHelp;

  /// No description provided for @srsErrorBack.
  ///
  /// In en, this message translates to:
  /// **'Return to the previous screen'**
  String get srsErrorBack;

  /// No description provided for @srsErrorGenericBody.
  ///
  /// In en, this message translates to:
  /// **'No change was made. Review the request status or ask for help before trying again.'**
  String get srsErrorGenericBody;

  /// No description provided for @srsErrorUnitsExceeded.
  ///
  /// In en, this message translates to:
  /// **'The requested units exceed the limit for this request. Reduce the unit count and try again.'**
  String get srsErrorUnitsExceeded;

  /// No description provided for @srsErrorAuthLocked.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is temporarily locked. Open Help to review your account access instead of repeatedly retrying.'**
  String get srsErrorAuthLocked;

  /// No description provided for @srsErrorQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'This check-in code could not be verified. Ask blood-bank staff for a fresh code.'**
  String get srsErrorQrInvalid;

  /// No description provided for @srsErrorQrExpired.
  ///
  /// In en, this message translates to:
  /// **'This check-in code has expired. Ask staff to refresh it before scanning again.'**
  String get srsErrorQrExpired;

  /// No description provided for @srsErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'There have been too many attempts in a short time. Pause before trying again.'**
  String get srsErrorRateLimited;

  /// No description provided for @srsErrorInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be changed in its current state. Refresh its status before trying again.'**
  String get srsErrorInvalidTransition;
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
