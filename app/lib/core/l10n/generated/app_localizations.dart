import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// The application name
  ///
  /// In en, this message translates to:
  /// **'Hometown Workforce'**
  String get appName;

  /// No description provided for @threadAcceptTimeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Yes, that works.'**
  String get threadAcceptTimeGeneric;

  /// No description provided for @threadAcceptTimeAt.
  ///
  /// In en, this message translates to:
  /// **'Yes, {time} works for me.'**
  String threadAcceptTimeAt(String time);

  /// No description provided for @invoicePdfColDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get invoicePdfColDescription;

  /// No description provided for @invoicePdfColQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get invoicePdfColQty;

  /// No description provided for @invoicePdfColUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get invoicePdfColUnit;

  /// No description provided for @invoicePdfColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get invoicePdfColAmount;

  /// No description provided for @discoverBookPrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to book: {service}'**
  String discoverBookPrompt(String service);

  /// No description provided for @contractorBookPrompt.
  ///
  /// In en, this message translates to:
  /// **'I want to book {name} for a service'**
  String contractorBookPrompt(String name);

  /// No description provided for @searchSeedHelpWith.
  ///
  /// In en, this message translates to:
  /// **'I need help with {category}'**
  String searchSeedHelpWith(String category);

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get navSocial;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @calendarPersonalEvent.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get calendarPersonalEvent;

  /// No description provided for @calendarPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal appointment'**
  String get calendarPersonalTitle;

  /// No description provided for @calendarPersonalHint.
  ///
  /// In en, this message translates to:
  /// **'Dentist, kid\'s game, lunch...'**
  String get calendarPersonalHint;

  /// No description provided for @calendarAddPersonal.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get calendarAddPersonal;

  /// No description provided for @calendarBlockTimeOff.
  ///
  /// In en, this message translates to:
  /// **'Block this time off'**
  String get calendarBlockTimeOff;

  /// No description provided for @calendarPersonalAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your calendar'**
  String get calendarPersonalAdded;

  /// No description provided for @calendarPersonalRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get calendarPersonalRemoved;

  /// No description provided for @calendarLegendActive.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get calendarLegendActive;

  /// No description provided for @calendarLegendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get calendarLegendDone;

  /// No description provided for @calendarLegendPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get calendarLegendPersonal;

  /// No description provided for @calendarLegendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get calendarLegendUnavailable;

  /// No description provided for @prospectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find contractors'**
  String get prospectsTitle;

  /// No description provided for @prospectsFind.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get prospectsFind;

  /// No description provided for @prospectsMyList.
  ///
  /// In en, this message translates to:
  /// **'My list'**
  String get prospectsMyList;

  /// No description provided for @prospectsTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get prospectsTrade;

  /// No description provided for @prospectsTradeHint.
  ///
  /// In en, this message translates to:
  /// **'Roofer, plumber...'**
  String get prospectsTradeHint;

  /// No description provided for @prospectsWhere.
  ///
  /// In en, this message translates to:
  /// **'City or ZIP'**
  String get prospectsWhere;

  /// No description provided for @prospectsWhereHint.
  ///
  /// In en, this message translates to:
  /// **'39501'**
  String get prospectsWhereHint;

  /// No description provided for @prospectsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get prospectsSearch;

  /// No description provided for @prospectsIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Find pros near you'**
  String get prospectsIntroTitle;

  /// No description provided for @prospectsIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Search a trade and a place to see local businesses, then work the list: who you called, who said yes, who said no.'**
  String get prospectsIntroBody;

  /// No description provided for @prospectsNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found there'**
  String get prospectsNoResults;

  /// No description provided for @prospectsNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different trade or a nearby city.'**
  String get prospectsNoResultsBody;

  /// No description provided for @prospectsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get prospectsAll;

  /// No description provided for @prospectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get prospectsEmptyTitle;

  /// No description provided for @prospectsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save businesses from a search and they show up here.'**
  String get prospectsEmptyBody;

  /// No description provided for @prospectSaved.
  ///
  /// In en, this message translates to:
  /// **'Added to your list'**
  String get prospectSaved;

  /// No description provided for @prospectOnList.
  ///
  /// In en, this message translates to:
  /// **'On your list'**
  String get prospectOnList;

  /// No description provided for @prospectAddToList.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get prospectAddToList;

  /// No description provided for @prospectAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get prospectAddNote;

  /// No description provided for @prospectNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get prospectNoteLabel;

  /// No description provided for @prospectNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Left a voicemail, call back Tuesday...'**
  String get prospectNoteHint;

  /// No description provided for @prospectWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get prospectWebsite;

  /// No description provided for @prospectAlreadyKnown.
  ///
  /// In en, this message translates to:
  /// **'Already a contact'**
  String get prospectAlreadyKnown;

  /// No description provided for @prospectStatusToContact.
  ///
  /// In en, this message translates to:
  /// **'To contact'**
  String get prospectStatusToContact;

  /// No description provided for @prospectStatusContacted.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get prospectStatusContacted;

  /// No description provided for @prospectStatusYes.
  ///
  /// In en, this message translates to:
  /// **'Said yes'**
  String get prospectStatusYes;

  /// No description provided for @prospectStatusNo.
  ///
  /// In en, this message translates to:
  /// **'Said no'**
  String get prospectStatusNo;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get commonShow;

  /// No description provided for @commonHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get commonHide;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @fieldInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get fieldInvalidEmail;

  /// No description provided for @fieldInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get fieldInvalidPhone;

  /// No description provided for @fieldMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get fieldMustBePositive;

  /// No description provided for @fieldPriceRange.
  ///
  /// In en, this message translates to:
  /// **'High must be more than low'**
  String get fieldPriceRange;

  /// No description provided for @fieldTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short'**
  String get fieldTooShort;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get commonSkip;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @notifPermissionOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You won\'t hear about new jobs or replies.'**
  String get notifPermissionOffBanner;

  /// No description provided for @notifPermissionOffAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notifPermissionOffAction;

  /// Shown at the top of any screen while offline
  ///
  /// In en, this message translates to:
  /// **'Offline. Changes will sync when you reconnect.'**
  String get offlineBanner;

  /// No description provided for @syncQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued. Will send when you reconnect.'**
  String get syncQueued;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes saved'**
  String get syncSynced;

  /// No description provided for @syncSheetTitlePending.
  ///
  /// In en, this message translates to:
  /// **'Saving your changes'**
  String get syncSheetTitlePending;

  /// No description provided for @syncSheetBodySynced.
  ///
  /// In en, this message translates to:
  /// **'Everything is backed up to the cloud. You can work offline, and changes sync on their own when you\'re back online.'**
  String get syncSheetBodySynced;

  /// No description provided for @syncSheetBodyPending.
  ///
  /// In en, this message translates to:
  /// **'You have {count} change(s) waiting to upload. They\'ll sync automatically, or you can sync now.'**
  String syncSheetBodyPending(int count);

  /// No description provided for @syncSheetSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncSheetSyncNow;

  /// No description provided for @syncSheetTitleFailed.
  ///
  /// In en, this message translates to:
  /// **'Some changes need attention'**
  String get syncSheetTitleFailed;

  /// No description provided for @syncSheetBodyFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} change(s) couldn\'t reach the cloud. They\'re kept on this phone. Retry to send them again.'**
  String syncSheetBodyFailed(int count);

  /// No description provided for @syncSheetRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed changes'**
  String get syncSheetRetryFailed;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String syncFailed(int count);

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String syncPending(int count);

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'The pocket toolkit for home services.'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quote with a photo. Manage clients offline. Get more jobs.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @availabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availabilityTitle;

  /// No description provided for @availabilitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set the days and hours you work. Customers can only book inside these.'**
  String get availabilitySubtitle;

  /// No description provided for @availabilityWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Work days'**
  String get availabilityWorkDays;

  /// No description provided for @availabilityHours.
  ///
  /// In en, this message translates to:
  /// **'Work hours'**
  String get availabilityHours;

  /// No description provided for @availabilityAddHours.
  ///
  /// In en, this message translates to:
  /// **'Add hours'**
  String get availabilityAddHours;

  /// No description provided for @availabilityVacation.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get availabilityVacation;

  /// No description provided for @availabilityAddVacation.
  ///
  /// In en, this message translates to:
  /// **'Add a day off'**
  String get availabilityAddVacation;

  /// No description provided for @availabilityNoVacation.
  ///
  /// In en, this message translates to:
  /// **'No days off scheduled'**
  String get availabilityNoVacation;

  /// No description provided for @availabilitySaved.
  ///
  /// In en, this message translates to:
  /// **'Availability saved'**
  String get availabilitySaved;

  /// No description provided for @availabilityOutsideHours.
  ///
  /// In en, this message translates to:
  /// **'Off hours'**
  String get availabilityOutsideHours;

  /// No description provided for @availabilityWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get availabilityWeekly;

  /// No description provided for @availabilityWeeklyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to set its hours. Each day can be different.'**
  String get availabilityWeeklyHint;

  /// No description provided for @availabilityDayOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get availabilityDayOff;

  /// No description provided for @availabilityAddRange.
  ///
  /// In en, this message translates to:
  /// **'Add a time range'**
  String get availabilityAddRange;

  /// No description provided for @availabilityTimeOff.
  ///
  /// In en, this message translates to:
  /// **'Time off'**
  String get availabilityTimeOff;

  /// No description provided for @availabilityTimeOffHint.
  ///
  /// In en, this message translates to:
  /// **'Block specific dates or hours without taking the whole day off.'**
  String get availabilityTimeOffHint;

  /// No description provided for @availabilityAddTimeOff.
  ///
  /// In en, this message translates to:
  /// **'Block time off'**
  String get availabilityAddTimeOff;

  /// No description provided for @availabilityAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get availabilityAllDay;

  /// No description provided for @availabilityNoTimeOff.
  ///
  /// In en, this message translates to:
  /// **'No time blocked off'**
  String get availabilityNoTimeOff;

  /// No description provided for @availabilityCopyToAll.
  ///
  /// In en, this message translates to:
  /// **'Copy to all work days'**
  String get availabilityCopyToAll;

  /// No description provided for @availabilityVacationHint.
  ///
  /// In en, this message translates to:
  /// **'Block whole days off, like a trip from one date to another.'**
  String get availabilityVacationHint;

  /// No description provided for @availabilityAddVacationRange.
  ///
  /// In en, this message translates to:
  /// **'Add days off'**
  String get availabilityAddVacationRange;

  /// No description provided for @availabilityVacationRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String availabilityVacationRange(Object from, Object to);

  /// No description provided for @availabilityHoursSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Off} =1{1 time range} other{{count} time ranges}}'**
  String availabilityHoursSummary(int count);

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarDay;

  /// No description provided for @availabilityFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get availabilityFrom;

  /// No description provided for @availabilityTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get availabilityTo;

  /// No description provided for @availabilitySetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your availability'**
  String get availabilitySetupTitle;

  /// No description provided for @availabilitySetupBody.
  ///
  /// In en, this message translates to:
  /// **'Tell customers when you work so bookings land at the right times.'**
  String get availabilitySetupBody;

  /// No description provided for @availabilitySetupCta.
  ///
  /// In en, this message translates to:
  /// **'Set it up'**
  String get availabilitySetupCta;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @onboardingAddTrade.
  ///
  /// In en, this message translates to:
  /// **'Add another trade'**
  String get onboardingAddTrade;

  /// No description provided for @onboardingTradeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pressure washing'**
  String get onboardingTradeHint;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @tourSeeFeatures.
  ///
  /// In en, this message translates to:
  /// **'See what it does'**
  String get tourSeeFeatures;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get tourStart;

  /// No description provided for @tourPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimate from a photo'**
  String get tourPhotoTitle;

  /// No description provided for @tourPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Snap a job, get a labor estimate and a priced material list in seconds.'**
  String get tourPhotoBody;

  /// No description provided for @tourSmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Texts customers for you'**
  String get tourSmsTitle;

  /// No description provided for @tourSmsBody.
  ///
  /// In en, this message translates to:
  /// **'Your business line replies to customers automatically, books jobs, and keeps every conversation in one inbox.'**
  String get tourSmsBody;

  /// No description provided for @tourMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Live material pricing'**
  String get tourMaterialsTitle;

  /// No description provided for @tourMaterialsBody.
  ///
  /// In en, this message translates to:
  /// **'Real prices from local suppliers, added to your quote with your markup applied.'**
  String get tourMaterialsBody;

  /// No description provided for @tourScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week, organized'**
  String get tourScheduleTitle;

  /// No description provided for @tourScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'A smart calendar that fills itself, with reminders and on-my-way alerts.'**
  String get tourScheduleBody;

  /// No description provided for @tourProMessengerTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s a messenger that runs your business'**
  String get tourProMessengerTitle;

  /// No description provided for @tourProMessengerBody.
  ///
  /// In en, this message translates to:
  /// **'It looks like the texting app you already use, but every conversation becomes an organized job and customer. Your whole book of business in one familiar inbox, with no data entry.'**
  String get tourProMessengerBody;

  /// No description provided for @tourProScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your hours, your rate'**
  String get tourProScheduleTitle;

  /// No description provided for @tourProScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Set the days you work and what you charge once. After that, jobs book themselves inside your rules and never outside them.'**
  String get tourProScheduleBody;

  /// No description provided for @tourProTextToJobTitle.
  ///
  /// In en, this message translates to:
  /// **'A text becomes a priced job'**
  String get tourProTextToJobTitle;

  /// No description provided for @tourProTextToJobBody.
  ///
  /// In en, this message translates to:
  /// **'Paste a customer\'s message and it fills in the service, name, address, phone and date. Then it suggests a fair price and can build a full quote with materials. The job lands on your calendar while you\'re still on the ladder.'**
  String get tourProTextToJobBody;

  /// No description provided for @tourProBusinessLineTitle.
  ///
  /// In en, this message translates to:
  /// **'Your own business line'**
  String get tourProBusinessLineTitle;

  /// No description provided for @tourProBusinessLineBody.
  ///
  /// In en, this message translates to:
  /// **'Get a real phone number customers can text. It answers like you, follows up and books the job, even while you work. Jump in anytime and it steps aside.'**
  String get tourProBusinessLineBody;

  /// No description provided for @tourProEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo to quote, quote to invoice'**
  String get tourProEstimateTitle;

  /// No description provided for @tourProEstimateBody.
  ///
  /// In en, this message translates to:
  /// **'Snap the job for an organized material list with live store prices, labor and a fair AI price. The customer sees one clean total; turn the quote into an invoice in a tap. Jobs, quotes, invoices and customers all stay linked.'**
  String get tourProEstimateBody;

  /// No description provided for @tourProReferTitle.
  ///
  /// In en, this message translates to:
  /// **'Pass jobs to a nearby pro'**
  String get tourProReferTitle;

  /// No description provided for @tourProReferBody.
  ///
  /// In en, this message translates to:
  /// **'Can\'t take a job? Hand it to a trusted pro in your area with one tap. You\'re part of a local crew that has each other\'s back, not going it alone.'**
  String get tourProReferBody;

  /// No description provided for @tourConsumerEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Snap it, get a price'**
  String get tourConsumerEstimateTitle;

  /// No description provided for @tourConsumerEstimateBody.
  ///
  /// In en, this message translates to:
  /// **'Send a photo or a few words about what you need and get a fair estimate back, plus times you can actually pick from. No phone tag, no waiting on callbacks.'**
  String get tourConsumerEstimateBody;

  /// No description provided for @tourConsumerBrowseTitle.
  ///
  /// In en, this message translates to:
  /// **'See it done, book it'**
  String get tourConsumerBrowseTitle;

  /// No description provided for @tourConsumerBrowseBody.
  ///
  /// In en, this message translates to:
  /// **'Browse real before-and-after work from pros near you, point at one and say \'this is what I want\', and book it in a single tap.'**
  String get tourConsumerBrowseBody;

  /// No description provided for @referJobAction.
  ///
  /// In en, this message translates to:
  /// **'Refer this job'**
  String get referJobAction;

  /// No description provided for @referJobSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search any pro on Hometown by name'**
  String get referJobSearchHint;

  /// No description provided for @referJobSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No pro by that name yet.'**
  String get referJobSearchNone;

  /// No description provided for @referJobFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get referJobFavorite;

  /// No description provided for @referJobUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get referJobUnfavorite;

  /// No description provided for @referJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Refer to a nearby pro'**
  String get referJobTitle;

  /// No description provided for @referJobSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t take it? Hand it to a trusted pro in your area.'**
  String get referJobSubtitle;

  /// No description provided for @referJobButton.
  ///
  /// In en, this message translates to:
  /// **'Refer job'**
  String get referJobButton;

  /// No description provided for @referJobEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pros signed up near you yet.'**
  String get referJobEmpty;

  /// Hands the job to staff to place by hand, for areas where no pro has signed up. Jason asked for this: the app listed nearby pros and, where there were none, the screen that exists to pass a job on was a dead end.
  ///
  /// In en, this message translates to:
  /// **'Have the Hometown team find someone'**
  String get referToStaff;

  /// No description provided for @referToStaffDone.
  ///
  /// In en, this message translates to:
  /// **'Sent. The team will find someone and get back to you.'**
  String get referToStaffDone;

  /// No description provided for @referJobDone.
  ///
  /// In en, this message translates to:
  /// **'Referred to {name}.'**
  String referJobDone(String name);

  /// No description provided for @referJobRating.
  ///
  /// In en, this message translates to:
  /// **'{rating}★'**
  String referJobRating(String rating);

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Before & after'**
  String get discoverTitle;

  /// No description provided for @discoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Real work from pros near you and across the country.'**
  String get discoverSubtitle;

  /// No description provided for @discoverAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get discoverAllCategories;

  /// No description provided for @discoverScopeNational.
  ///
  /// In en, this message translates to:
  /// **'Nationwide'**
  String get discoverScopeNational;

  /// No description provided for @discoverScopeLocal.
  ///
  /// In en, this message translates to:
  /// **'Near me'**
  String get discoverScopeLocal;

  /// No description provided for @discoverBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get discoverBefore;

  /// No description provided for @discoverAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get discoverAfter;

  /// No description provided for @discoverBookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get discoverBookNow;

  /// No description provided for @discoverEmpty.
  ///
  /// In en, this message translates to:
  /// **'No before & after work here yet. Try another category or switch to nationwide.'**
  String get discoverEmpty;

  /// No description provided for @discoverBookingStarted.
  ///
  /// In en, this message translates to:
  /// **'Booking started. Pick a time in chat.'**
  String get discoverBookingStarted;

  /// No description provided for @discoverDragToCompare.
  ///
  /// In en, this message translates to:
  /// **'Drag to compare'**
  String get discoverDragToCompare;

  /// No description provided for @discoverGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get discoverGallery;

  /// No description provided for @discoverViewPro.
  ///
  /// In en, this message translates to:
  /// **'View pro'**
  String get discoverViewPro;

  /// No description provided for @discoverPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String discoverPhotoCount(int index, int total);

  /// No description provided for @discoverByPro.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String discoverByPro(String name);

  /// No description provided for @onboardingAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your availability'**
  String get onboardingAvailabilityTitle;

  /// No description provided for @onboardingAvailabilityBody.
  ///
  /// In en, this message translates to:
  /// **'Tell customers when you work so bookings land at the right times. You can change this anytime.'**
  String get onboardingAvailabilityBody;

  /// No description provided for @onboardingAvailabilitySet.
  ///
  /// In en, this message translates to:
  /// **'Set my hours'**
  String get onboardingAvailabilitySet;

  /// No description provided for @onboardingAvailabilityDone.
  ///
  /// In en, this message translates to:
  /// **'Hours saved'**
  String get onboardingAvailabilityDone;

  /// No description provided for @onboardingSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipForNow;

  /// No description provided for @onboardingHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingHaveAccount;

  /// No description provided for @onboardingRoleQuestion.
  ///
  /// In en, this message translates to:
  /// **'What brings you here?'**
  String get onboardingRoleQuestion;

  /// No description provided for @onboardingRoleContractor.
  ///
  /// In en, this message translates to:
  /// **'I work in home services'**
  String get onboardingRoleContractor;

  /// No description provided for @onboardingRoleContractorSub.
  ///
  /// In en, this message translates to:
  /// **'Plumbing, cleaning, lawn care, and more'**
  String get onboardingRoleContractorSub;

  /// No description provided for @onboardingRoleConsumer.
  ///
  /// In en, this message translates to:
  /// **'I want to hire someone'**
  String get onboardingRoleConsumer;

  /// No description provided for @onboardingRoleConsumerSub.
  ///
  /// In en, this message translates to:
  /// **'Find a verified pro near you'**
  String get onboardingRoleConsumerSub;

  /// No description provided for @onboardingSwitchLater.
  ///
  /// In en, this message translates to:
  /// **'You can switch later.'**
  String get onboardingSwitchLater;

  /// No description provided for @onboardingHourlyTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you charge?'**
  String get onboardingHourlyTitle;

  /// No description provided for @onboardingHourlySub.
  ///
  /// In en, this message translates to:
  /// **'This powers labor cost in your estimates. Change it any time.'**
  String get onboardingHourlySub;

  /// No description provided for @onboardingHourlyPerHour.
  ///
  /// In en, this message translates to:
  /// **'per hour'**
  String get onboardingHourlyPerHour;

  /// No description provided for @onboardingFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re set up.'**
  String get onboardingFinishTitle;

  /// No description provided for @onboardingFinishSub.
  ///
  /// In en, this message translates to:
  /// **'Everything saves on this phone. Sign in any time to sync across devices.'**
  String get onboardingFinishSub;

  /// No description provided for @onboardingOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open the app'**
  String get onboardingOpenApp;

  /// No description provided for @onboardingValuePhoto.
  ///
  /// In en, this message translates to:
  /// **'Quote with a photo in seconds'**
  String get onboardingValuePhoto;

  /// No description provided for @onboardingValueOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline, no account needed'**
  String get onboardingValueOffline;

  /// No description provided for @onboardingValueScheduling.
  ///
  /// In en, this message translates to:
  /// **'Smart scheduling that fills your calendar'**
  String get onboardingValueScheduling;

  /// No description provided for @dashGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashGreeting(String name);

  /// No description provided for @dashHelloThere.
  ///
  /// In en, this message translates to:
  /// **'Hello there'**
  String get dashHelloThere;

  /// No description provided for @dashQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashQuickActions;

  /// No description provided for @dashSendText.
  ///
  /// In en, this message translates to:
  /// **'Send a text'**
  String get dashSendText;

  /// No description provided for @qaSendText.
  ///
  /// In en, this message translates to:
  /// **'Send text'**
  String get qaSendText;

  /// No description provided for @welcomeActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s finish setting up'**
  String get welcomeActionsTitle;

  /// No description provided for @welcomeActionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A couple quick things so customers can find and book you.'**
  String get welcomeActionsSubtitle;

  /// No description provided for @welcomeActionsDoNow.
  ///
  /// In en, this message translates to:
  /// **'Do it now'**
  String get welcomeActionsDoNow;

  /// No description provided for @welcomeActionsRemindLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get welcomeActionsRemindLater;

  /// No description provided for @welcomeActionsNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get welcomeActionsNotNow;

  /// No description provided for @pendingVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Get approved'**
  String get pendingVerificationTitle;

  /// No description provided for @pendingVerificationBody.
  ///
  /// In en, this message translates to:
  /// **'Verify your account so customers can hire you and pros can send you work.'**
  String get pendingVerificationBody;

  /// No description provided for @pendingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish your profile'**
  String get pendingProfileTitle;

  /// No description provided for @pendingProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Add the missing details so your profile is public and you can get paid.'**
  String get pendingProfileBody;

  /// No description provided for @pendingAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your availability'**
  String get pendingAvailabilityTitle;

  /// No description provided for @pendingAvailabilityBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us the days and hours you work so customers can book the right time.'**
  String get pendingAvailabilityBody;

  /// No description provided for @dashTextToJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn a message into a job'**
  String get dashTextToJobTitle;

  /// No description provided for @dashTextToJobHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a customer\'s text and the job and price fill themselves.'**
  String get dashTextToJobHint;

  /// No description provided for @dashTextToJobCta.
  ///
  /// In en, this message translates to:
  /// **'Create job'**
  String get dashTextToJobCta;

  /// No description provided for @dashFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up'**
  String get dashFinishSetup;

  /// No description provided for @dashWeekAhead.
  ///
  /// In en, this message translates to:
  /// **'Week ahead'**
  String get dashWeekAhead;

  /// No description provided for @dashThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get dashThisWeek;

  /// No description provided for @dashNearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get dashNearYou;

  /// No description provided for @dashSignInToSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync across devices'**
  String get dashSignInToSync;

  /// No description provided for @dashFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s focus'**
  String get dashFocusTitle;

  /// No description provided for @dashHeroEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated pipeline'**
  String get dashHeroEstimated;

  /// No description provided for @dashHeroJobsToday.
  ///
  /// In en, this message translates to:
  /// **'Jobs today'**
  String get dashHeroJobsToday;

  /// No description provided for @dashHeroJobsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming jobs'**
  String get dashHeroJobsUpcoming;

  /// No description provided for @dashHeroApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get dashHeroApproved;

  /// No description provided for @dashHeroApprovedJobs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No jobs scheduled} =1{1 job scheduled} other{{count} jobs scheduled}}'**
  String dashHeroApprovedJobs(int count);

  /// No description provided for @dashHeroPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get dashHeroPending;

  /// No description provided for @dashHeroPendingJobs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting} =1{1 waiting on a date} other{{count} waiting on a date}}'**
  String dashHeroPendingJobs(int count);

  /// No description provided for @qaNewJobLong.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get qaNewJobLong;

  /// No description provided for @qaSendTextSub.
  ///
  /// In en, this message translates to:
  /// **'Message a customer'**
  String get qaSendTextSub;

  /// No description provided for @qaNewJobSub.
  ///
  /// In en, this message translates to:
  /// **'Log work + price it'**
  String get qaNewJobSub;

  /// No description provided for @qaMileageShort.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get qaMileageShort;

  /// No description provided for @dashHeroNext.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get dashHeroNext;

  /// No description provided for @dashHeroNoNext.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get dashHeroNoNext;

  /// Live line when nothing is upcoming but past-dated jobs are still open.
  ///
  /// In en, this message translates to:
  /// **'To close out'**
  String get dashHeroToCloseOut;

  /// No description provided for @dashHeroToCloseOutCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job past its date} other{{count} jobs past their date}}'**
  String dashHeroToCloseOutCount(int count);

  /// No description provided for @dashHeroNoNextHint.
  ///
  /// In en, this message translates to:
  /// **'No jobs scheduled yet'**
  String get dashHeroNoNextHint;

  /// No description provided for @dashHeroNow.
  ///
  /// In en, this message translates to:
  /// **'Right now'**
  String get dashHeroNow;

  /// No description provided for @dashHeroNowHint.
  ///
  /// In en, this message translates to:
  /// **'Job in progress'**
  String get dashHeroNowHint;

  /// No description provided for @dashHeroLater.
  ///
  /// In en, this message translates to:
  /// **'Later today'**
  String get dashHeroLater;

  /// No description provided for @dashHeroDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get dashHeroDoneToday;

  /// No description provided for @dashHeroDoneTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job finished today} other{{count} jobs finished today}}'**
  String dashHeroDoneTodayCount(int count);

  /// No description provided for @dashHeroAllDone.
  ///
  /// In en, this message translates to:
  /// **'Day\'s done'**
  String get dashHeroAllDone;

  /// No description provided for @dashHeroAllDoneHint.
  ///
  /// In en, this message translates to:
  /// **'All of today\'s work is finished'**
  String get dashHeroAllDoneHint;

  /// No description provided for @dashHeroOverdue.
  ///
  /// In en, this message translates to:
  /// **'Past its time'**
  String get dashHeroOverdue;

  /// No description provided for @dashFocusJobsToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing scheduled today} =1{1 job today} other{{count} jobs today}}'**
  String dashFocusJobsToday(int count);

  /// No description provided for @dashFocusEstimated.
  ///
  /// In en, this message translates to:
  /// **'{amount} estimated across upcoming work'**
  String dashFocusEstimated(String amount);

  /// No description provided for @dashOpenJobs.
  ///
  /// In en, this message translates to:
  /// **'Open jobs'**
  String get dashOpenJobs;

  /// No description provided for @dashAllJobs.
  ///
  /// In en, this message translates to:
  /// **'All jobs'**
  String get dashAllJobs;

  /// No description provided for @dashCompleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish your profile'**
  String get dashCompleteProfileTitle;

  /// No description provided for @completenessWhyFirstName.
  ///
  /// In en, this message translates to:
  /// **'Customers see your name on quotes, invoices and messages.'**
  String get completenessWhyFirstName;

  /// No description provided for @completenessWhyLastName.
  ///
  /// In en, this message translates to:
  /// **'Customers see your full name on quotes, invoices and messages.'**
  String get completenessWhyLastName;

  /// No description provided for @completenessWhyPhone.
  ///
  /// In en, this message translates to:
  /// **'So customers can reach you and your business line can be set up.'**
  String get completenessWhyPhone;

  /// No description provided for @completenessWhyServiceAddress.
  ///
  /// In en, this message translates to:
  /// **'Helps us show you for jobs near where you\'re based.'**
  String get completenessWhyServiceAddress;

  /// No description provided for @completenessWhyZipcode.
  ///
  /// In en, this message translates to:
  /// **'Sets your local phone number and shows you to nearby customers. Without it you get a non-local number and never appear in search.'**
  String get completenessWhyZipcode;

  /// No description provided for @completenessWhyBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Customers can\'t find or hire you until your business has a name.'**
  String get completenessWhyBusinessName;

  /// No description provided for @completenessWhyServiceArea.
  ///
  /// In en, this message translates to:
  /// **'Sets your local phone number and shows you to nearby customers. Without it you get a non-local number and never appear in search.'**
  String get completenessWhyServiceArea;

  /// No description provided for @completenessWhyPrimarySpecialty.
  ///
  /// In en, this message translates to:
  /// **'Customers search by trade. Pick yours or they won\'t see you for those jobs.'**
  String get completenessWhyPrimarySpecialty;

  /// No description provided for @completenessWhyVerification.
  ///
  /// In en, this message translates to:
  /// **'Get verified so customers can book you. Upload an ID to unlock public jobs.'**
  String get completenessWhyVerification;

  /// No description provided for @qaSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get qaSnap;

  /// No description provided for @qaNewJob.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get qaNewJob;

  /// No description provided for @qaTextToJob.
  ///
  /// In en, this message translates to:
  /// **'Text → Job'**
  String get qaTextToJob;

  /// No description provided for @qaSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get qaSchedule;

  /// No description provided for @qaQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get qaQuote;

  /// No description provided for @qaMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get qaMarkDone;

  /// No description provided for @qaTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get qaTrack;

  /// No description provided for @qaReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get qaReceipt;

  /// No description provided for @qaTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get qaTimer;

  /// No description provided for @qaMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get qaMileage;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @customerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get customerDelete;

  /// No description provided for @customerDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this customer?'**
  String get customerDeleteConfirmTitle;

  /// No description provided for @customerDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the customer and their local record. This can\'t be undone.'**
  String get customerDeleteConfirmBody;

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeleted;

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers yet. Add your first one to start tracking jobs.'**
  String get customersEmpty;

  /// No description provided for @customersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get customersAdd;

  /// No description provided for @customerNew.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerNew;

  /// No description provided for @customerFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get customerFirstName;

  /// No description provided for @customerLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get customerLastName;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerName;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get customerPhone;

  /// No description provided for @customerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get customerEmail;

  /// No description provided for @customerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get customerAddress;

  /// No description provided for @customerNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get customerNotes;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved'**
  String get customerSaved;

  /// No description provided for @customerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No customers} =1{1 customer} other{{count} customers}}'**
  String customerCount(int count);

  /// No description provided for @jobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsTitle;

  /// No description provided for @jobsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No jobs yet. Create one to get started.'**
  String get jobsEmpty;

  /// No description provided for @jobStatActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get jobStatActive;

  /// No description provided for @jobStatScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get jobStatScheduled;

  /// No description provided for @jobStatPipeline.
  ///
  /// In en, this message translates to:
  /// **'Pipeline'**
  String get jobStatPipeline;

  /// No description provided for @jobStatCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get jobStatCompleted;

  /// No description provided for @jobStep1.
  ///
  /// In en, this message translates to:
  /// **'Add a job from a lead, an estimate, or by hand.'**
  String get jobStep1;

  /// No description provided for @jobStep2.
  ///
  /// In en, this message translates to:
  /// **'Schedule it and we\'ll put it on your calendar.'**
  String get jobStep2;

  /// No description provided for @jobStep3.
  ///
  /// In en, this message translates to:
  /// **'Swipe to mark it done, then invoice in one tap.'**
  String get jobStep3;

  /// No description provided for @sortScheduledSoon.
  ///
  /// In en, this message translates to:
  /// **'Scheduled: soonest'**
  String get sortScheduledSoon;

  /// No description provided for @jobNew.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get jobNew;

  /// No description provided for @jobService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get jobService;

  /// No description provided for @jobServiceHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s the work? e.g. Pool deep clean'**
  String get jobServiceHint;

  /// No description provided for @jobPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get jobPhotos;

  /// No description provided for @showcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Show this work'**
  String get showcaseTitle;

  /// No description provided for @showcaseBody.
  ///
  /// In en, this message translates to:
  /// **'Put it on our public page with the before and after, what you charged, and the state. No address, no customer name.'**
  String get showcaseBody;

  /// No description provided for @showcasePublish.
  ///
  /// In en, this message translates to:
  /// **'Show it'**
  String get showcasePublish;

  /// No description provided for @showcaseLive.
  ///
  /// In en, this message translates to:
  /// **'On the public page'**
  String get showcaseLive;

  /// No description provided for @showcaseLiveBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone can see the photos, the price and the state. Nothing else.'**
  String get showcaseLiveBody;

  /// No description provided for @showcaseWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Take it down'**
  String get showcaseWithdraw;

  /// No description provided for @showcaseWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Taken down.'**
  String get showcaseWithdrawn;

  /// No description provided for @showcasePublished.
  ///
  /// In en, this message translates to:
  /// **'It\'s on the public page.'**
  String get showcasePublished;

  /// No description provided for @showcaseView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get showcaseView;

  /// No description provided for @showcaseNeeds.
  ///
  /// In en, this message translates to:
  /// **'To show this job'**
  String get showcaseNeeds;

  /// No description provided for @jobAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get jobAddPhotos;

  /// No description provided for @jobScheduledFor.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for'**
  String get jobScheduledFor;

  /// No description provided for @driveNavigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get driveNavigate;

  /// No description provided for @driveShowTime.
  ///
  /// In en, this message translates to:
  /// **'See drive time'**
  String get driveShowTime;

  /// No description provided for @jobTasks.
  ///
  /// In en, this message translates to:
  /// **'Punch list'**
  String get jobTasks;

  /// No description provided for @jobTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get jobTasksEmpty;

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAdd;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get taskTitleHint;

  /// No description provided for @taskRoomHint.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get taskRoomHint;

  /// No description provided for @taskAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get taskAddPhoto;

  /// No description provided for @taskAiFromText.
  ///
  /// In en, this message translates to:
  /// **'Paste a list'**
  String get taskAiFromText;

  /// No description provided for @taskAiFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Scan a photo'**
  String get taskAiFromPhoto;

  /// No description provided for @punchListParsing.
  ///
  /// In en, this message translates to:
  /// **'Reading your list…'**
  String get punchListParsing;

  /// No description provided for @punchListFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that list. Try again or add tasks by hand.'**
  String get punchListFailed;

  /// No description provided for @jobStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get jobStatus;

  /// No description provided for @jobNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get jobNotes;

  /// No description provided for @jobNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add notes about this job'**
  String get jobNotesEmpty;

  /// No description provided for @jobPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price low'**
  String get jobPriceLow;

  /// No description provided for @jobPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price high'**
  String get jobPriceHigh;

  /// No description provided for @jobSaved.
  ///
  /// In en, this message translates to:
  /// **'Job saved'**
  String get jobSaved;

  /// No description provided for @jobContactName.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get jobContactName;

  /// No description provided for @jobContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get jobContactPhone;

  /// No description provided for @jobPasteMessage.
  ///
  /// In en, this message translates to:
  /// **'Paste the customer\'s message'**
  String get jobPasteMessage;

  /// No description provided for @jobPasteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. \"Friday at 12pm, fix a roof leak at 1295 Warwick, call John 555-1234\"'**
  String get jobPasteHint;

  /// No description provided for @jobAutofill.
  ///
  /// In en, this message translates to:
  /// **'Auto-fill from message'**
  String get jobAutofill;

  /// No description provided for @jobConvertFromMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn into a job'**
  String get jobConvertFromMessage;

  /// No description provided for @msgCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get msgCopy;

  /// No description provided for @msgCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get msgCopied;

  /// No description provided for @msgReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get msgReply;

  /// No description provided for @msgForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get msgForward;

  /// No description provided for @msgDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get msgDelete;

  /// No description provided for @msgDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get msgDeleted;

  /// No description provided for @msgDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get msgDeleteConfirm;

  /// No description provided for @msgForwardPick.
  ///
  /// In en, this message translates to:
  /// **'Forward to…'**
  String get msgForwardPick;

  /// No description provided for @msgForwarded.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get msgForwarded;

  /// No description provided for @msgSelectMode.
  ///
  /// In en, this message translates to:
  /// **'Select messages'**
  String get msgSelectMode;

  /// No description provided for @msgSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String msgSelectedCount(int count);

  /// No description provided for @msgNewBelow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new message} other{{count} new messages}}'**
  String msgNewBelow(int count);

  /// No description provided for @msgReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to'**
  String get msgReplyingTo;

  /// No description provided for @chatDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatDelete;

  /// No description provided for @chatDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this entire conversation? This can\'t be undone.'**
  String get chatDeleteConfirm;

  /// No description provided for @chatDeleted.
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted'**
  String get chatDeleted;

  /// No description provided for @chatPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get chatPin;

  /// No description provided for @chatUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get chatUnpin;

  /// No description provided for @chatMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatMute;

  /// No description provided for @chatUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get chatUnmute;

  /// No description provided for @chatMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get chatMarkRead;

  /// No description provided for @chatMarkUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get chatMarkUnread;

  /// No description provided for @chatMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get chatMore;

  /// No description provided for @chatPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get chatPhotos;

  /// No description provided for @chatNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos in this conversation yet'**
  String get chatNoPhotos;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @jobParsing.
  ///
  /// In en, this message translates to:
  /// **'Reading the message…'**
  String get jobParsing;

  /// No description provided for @jobParseFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled from the message. Review and save'**
  String get jobParseFilled;

  /// No description provided for @jobParseNothing.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a job in that message'**
  String get jobParseNothing;

  /// No description provided for @jobSuggestPrice.
  ///
  /// In en, this message translates to:
  /// **'Suggest price'**
  String get jobSuggestPrice;

  /// No description provided for @jobGenerateQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote + materials'**
  String get jobGenerateQuote;

  /// No description provided for @jobPriceSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested price. Adjust it if needed'**
  String get jobPriceSuggested;

  /// No description provided for @jobPricingThinking.
  ///
  /// In en, this message translates to:
  /// **'Pricing…'**
  String get jobPricingThinking;

  /// No description provided for @jobMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked done'**
  String get jobMarkedDone;

  /// No description provided for @swipeDone.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get swipeDone;

  /// No description provided for @swipeReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get swipeReschedule;

  /// No description provided for @swipeArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get swipeArchive;

  /// No description provided for @jobRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled'**
  String get jobRescheduled;

  /// No description provided for @jobNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No date set'**
  String get jobNoSchedule;

  /// No description provided for @jobUpcomingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No upcoming jobs} =1{1 upcoming job} other{{count} upcoming jobs}}'**
  String jobUpcomingCount(int count);

  /// No description provided for @jobPickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer (optional)'**
  String get jobPickCustomer;

  /// No description provided for @jobNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get jobNoCustomer;

  /// No description provided for @jobEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit job'**
  String get jobEdit;

  /// No description provided for @jobDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete job'**
  String get jobDelete;

  /// No description provided for @jobDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this job? This can\'t be undone.'**
  String get jobDeleteConfirm;

  /// No description provided for @jobLinkedCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get jobLinkedCustomer;

  /// No description provided for @jobLinkedEstimates.
  ///
  /// In en, this message translates to:
  /// **'Estimates'**
  String get jobLinkedEstimates;

  /// No description provided for @jobNoLinkedCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer linked'**
  String get jobNoLinkedCustomer;

  /// No description provided for @customerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// No description provided for @customerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get customerMessage;

  /// No description provided for @customerLinkedJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get customerLinkedJobs;

  /// No description provided for @customerCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get customerCall;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer not found'**
  String get customerNotFound;

  /// No description provided for @jobNotFound.
  ///
  /// In en, this message translates to:
  /// **'Job not found'**
  String get jobNotFound;

  /// No description provided for @magicLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the customer a link to upload photos'**
  String get magicLinkTitle;

  /// No description provided for @magicLinkGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate link'**
  String get magicLinkGenerate;

  /// No description provided for @magicLinkGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get magicLinkGenerating;

  /// No description provided for @magicLinkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get magicLinkCopy;

  /// No description provided for @magicLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get magicLinkCopied;

  /// No description provided for @magicLinkShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get magicLinkShare;

  /// No description provided for @magicLinkNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What should they send? e.g. photos of the deck'**
  String get magicLinkNoteHint;

  /// No description provided for @magicLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the link. Try again.'**
  String get magicLinkFailed;

  /// No description provided for @estimatorTitle.
  ///
  /// In en, this message translates to:
  /// **'New estimate'**
  String get estimatorTitle;

  /// No description provided for @estimatorTabPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get estimatorTabPhoto;

  /// No description provided for @estimatorTabText.
  ///
  /// In en, this message translates to:
  /// **'Describe'**
  String get estimatorTabText;

  /// No description provided for @estimatorTabLink.
  ///
  /// In en, this message translates to:
  /// **'Magic link'**
  String get estimatorTabLink;

  /// No description provided for @estimatorAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get estimatorAddPhotos;

  /// No description provided for @estimatorNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get estimatorNoteHint;

  /// No description provided for @estimatorDescribeHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the job, e.g. paint a 12x14 bedroom'**
  String get estimatorDescribeHint;

  /// No description provided for @estimatorAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Get estimate'**
  String get estimatorAnalyze;

  /// No description provided for @estimatorAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get estimatorAnalyzing;

  /// No description provided for @estimatorConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Smart estimate'**
  String get estimatorConfidenceMedium;

  /// No description provided for @estimatorConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Rough estimate. Review it carefully'**
  String get estimatorConfidenceLow;

  /// No description provided for @estimatorClarifyTitle.
  ///
  /// In en, this message translates to:
  /// **'A few quick questions'**
  String get estimatorClarifyTitle;

  /// No description provided for @estimatorSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get estimatorSaveDraft;

  /// No description provided for @estimatorOfflineSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. We\'ll process the estimate when you\'re back online.'**
  String get estimatorOfflineSaved;

  /// No description provided for @estimatorNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo first.'**
  String get estimatorNoPhotos;

  /// No description provided for @estimatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimates'**
  String get estimatesTitle;

  /// No description provided for @estimatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No estimates yet. Snap a photo to create your first quote.'**
  String get estimatesEmpty;

  /// No description provided for @estimateStatPipeline.
  ///
  /// In en, this message translates to:
  /// **'Pipeline'**
  String get estimateStatPipeline;

  /// No description provided for @estimateStatWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get estimateStatWon;

  /// No description provided for @estimateStatWinRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get estimateStatWinRate;

  /// No description provided for @estimateStatCount.
  ///
  /// In en, this message translates to:
  /// **'Estimates'**
  String get estimateStatCount;

  /// No description provided for @estimateStep1.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo and get a drafted scope and a price range.'**
  String get estimateStep1;

  /// No description provided for @estimateStep2.
  ///
  /// In en, this message translates to:
  /// **'Tweak it, then send it to the customer.'**
  String get estimateStep2;

  /// No description provided for @estimateStep3.
  ///
  /// In en, this message translates to:
  /// **'Turn an accepted estimate into a job in one tap.'**
  String get estimateStep3;

  /// No description provided for @estimateStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get estimateStatusDraft;

  /// No description provided for @estimateStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get estimateStatusSent;

  /// No description provided for @estimateStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get estimateStatusAccepted;

  /// No description provided for @estimateStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get estimateStatusExpired;

  /// No description provided for @estimateLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get estimateLabor;

  /// No description provided for @estimateMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get estimateMaterials;

  /// No description provided for @estimateMarkup.
  ///
  /// In en, this message translates to:
  /// **'Markup'**
  String get estimateMarkup;

  /// No description provided for @estimateRange.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get estimateRange;

  /// No description provided for @estimateSend.
  ///
  /// In en, this message translates to:
  /// **'Send to client'**
  String get estimateSend;

  /// No description provided for @estimateConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert to job'**
  String get estimateConvert;

  /// No description provided for @estimateDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete estimate'**
  String get estimateDelete;

  /// No description provided for @estimateSent.
  ///
  /// In en, this message translates to:
  /// **'Estimate sent'**
  String get estimateSent;

  /// No description provided for @estimateSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get estimateSharePdf;

  /// No description provided for @estimatePrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get estimatePrint;

  /// No description provided for @estimateConverted.
  ///
  /// In en, this message translates to:
  /// **'Converted to a job'**
  String get estimateConverted;

  /// No description provided for @estimateNotFound.
  ///
  /// In en, this message translates to:
  /// **'Estimate not found'**
  String get estimateNotFound;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @invoicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet. Create one from a completed job.'**
  String get invoicesEmpty;

  /// No description provided for @invoiceNew.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get invoiceNew;

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceTotal;

  /// No description provided for @invoiceStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invoiceStatusDraft;

  /// No description provided for @invoiceStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get invoiceStatusSent;

  /// No description provided for @invoiceStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoiceStatusPaid;

  /// No description provided for @invoiceStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get invoiceStatusOverdue;

  /// No description provided for @invoiceSend.
  ///
  /// In en, this message translates to:
  /// **'Send to client'**
  String get invoiceSend;

  /// No description provided for @invoiceViewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get invoiceViewPdf;

  /// No description provided for @invoiceMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get invoiceMarkPaid;

  /// No description provided for @invoiceSent.
  ///
  /// In en, this message translates to:
  /// **'Invoice sent'**
  String get invoiceSent;

  /// No description provided for @invoicePaid.
  ///
  /// In en, this message translates to:
  /// **'Marked paid'**
  String get invoicePaid;

  /// No description provided for @invoiceAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get invoiceAmount;

  /// No description provided for @invoiceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invoice not found'**
  String get invoiceNotFound;

  /// No description provided for @receiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsTitle;

  /// No description provided for @receiptsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet. Snap one to track your expenses.'**
  String get receiptsEmpty;

  /// No description provided for @receiptStatMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get receiptStatMonth;

  /// No description provided for @receiptStatYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get receiptStatYear;

  /// No description provided for @receiptStatCount.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptStatCount;

  /// No description provided for @receiptStatTopVendor.
  ///
  /// In en, this message translates to:
  /// **'Top vendor'**
  String get receiptStatTopVendor;

  /// No description provided for @receiptStep1.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt and we read the vendor and total for you.'**
  String get receiptStep1;

  /// No description provided for @receiptStep2.
  ///
  /// In en, this message translates to:
  /// **'Tag it to a job and a category.'**
  String get receiptStep2;

  /// No description provided for @receiptStep3.
  ///
  /// In en, this message translates to:
  /// **'Export a clean CSV at tax time.'**
  String get receiptStep3;

  /// No description provided for @receiptDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptDetailTitle;

  /// No description provided for @receiptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit receipt'**
  String get receiptEdit;

  /// No description provided for @receiptEditTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receiptEditTotal;

  /// No description provided for @receiptEditNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get receiptEditNotes;

  /// No description provided for @receiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt updated'**
  String get receiptSaved;

  /// No description provided for @receiptCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get receiptCategory;

  /// No description provided for @receiptItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get receiptItems;

  /// No description provided for @receiptDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this receipt?'**
  String get receiptDeleteConfirmTitle;

  /// No description provided for @receiptDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the receipt and its photo from your records.'**
  String get receiptDeleteConfirmBody;

  /// No description provided for @receiptDeleted.
  ///
  /// In en, this message translates to:
  /// **'Receipt deleted'**
  String get receiptDeleted;

  /// No description provided for @receiptViewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get receiptViewPhoto;

  /// No description provided for @receiptFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get receiptFromGallery;

  /// No description provided for @receiptReadingAi.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt…'**
  String get receiptReadingAi;

  /// No description provided for @expenseMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get expenseMaterials;

  /// No description provided for @expenseTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get expenseTools;

  /// No description provided for @expenseFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get expenseFuel;

  /// No description provided for @expenseEquipmentRental.
  ///
  /// In en, this message translates to:
  /// **'Equipment rental'**
  String get expenseEquipmentRental;

  /// No description provided for @expenseSubcontractor.
  ///
  /// In en, this message translates to:
  /// **'Subcontractor'**
  String get expenseSubcontractor;

  /// No description provided for @expensePermits.
  ///
  /// In en, this message translates to:
  /// **'Permits & fees'**
  String get expensePermits;

  /// No description provided for @expenseOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get expenseOffice;

  /// No description provided for @expenseMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get expenseMeals;

  /// No description provided for @expenseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseOther;

  /// No description provided for @receiptCapture.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get receiptCapture;

  /// No description provided for @receiptVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get receiptVendor;

  /// No description provided for @receiptTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receiptTotal;

  /// No description provided for @receiptScanning.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt...'**
  String get receiptScanning;

  /// No description provided for @receiptScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that. Enter the details by hand.'**
  String get receiptScanFailed;

  /// No description provided for @receiptSave.
  ///
  /// In en, this message translates to:
  /// **'Save receipt'**
  String get receiptSave;

  /// No description provided for @receiptDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete receipt'**
  String get receiptDelete;

  /// No description provided for @receiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get receiptDate;

  /// No description provided for @receiptNotFound.
  ///
  /// In en, this message translates to:
  /// **'Receipt not found'**
  String get receiptNotFound;

  /// No description provided for @mileageTitle.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get mileageTitle;

  /// No description provided for @mileageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips logged yet.'**
  String get mileageEmpty;

  /// No description provided for @mileageStatDeduction.
  ///
  /// In en, this message translates to:
  /// **'Deduction (YTD)'**
  String get mileageStatDeduction;

  /// No description provided for @mileageStatYearMiles.
  ///
  /// In en, this message translates to:
  /// **'Miles this year'**
  String get mileageStatYearMiles;

  /// No description provided for @mileageStatTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get mileageStatTrips;

  /// No description provided for @mileageStatAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg trip'**
  String get mileageStatAvg;

  /// No description provided for @mileageStep1.
  ///
  /// In en, this message translates to:
  /// **'Log a trip, or start one to track it live.'**
  String get mileageStep1;

  /// No description provided for @mileageStep2.
  ///
  /// In en, this message translates to:
  /// **'Add the purpose so it\'s IRS-ready at tax time.'**
  String get mileageStep2;

  /// No description provided for @mileageStep3.
  ///
  /// In en, this message translates to:
  /// **'We total your deductible miles automatically.'**
  String get mileageStep3;

  /// No description provided for @mileageDeductionLabel.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get mileageDeductionLabel;

  /// No description provided for @mileageDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get mileageDuration;

  /// No description provided for @mileagePurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get mileagePurpose;

  /// No description provided for @mileagePurposeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Drive to job site, supply run'**
  String get mileagePurposeHint;

  /// No description provided for @mileageDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get mileageDate;

  /// No description provided for @mileageDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get mileageDetailTitle;

  /// No description provided for @mileageRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get mileageRouteLabel;

  /// No description provided for @mileageDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this trip?'**
  String get mileageDeleteConfirmTitle;

  /// No description provided for @mileageDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the trip and its deduction from your log.'**
  String get mileageDeleteConfirmBody;

  /// No description provided for @mileageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Trip deleted'**
  String get mileageDeleted;

  /// No description provided for @mileageStart.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get mileageStart;

  /// No description provided for @mileageEnd.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get mileageEnd;

  /// No description provided for @mileageMiles.
  ///
  /// In en, this message translates to:
  /// **'Miles'**
  String get mileageMiles;

  /// No description provided for @mileageNew.
  ///
  /// In en, this message translates to:
  /// **'Log a trip'**
  String get mileageNew;

  /// No description provided for @mileageTripOpen.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress'**
  String get mileageTripOpen;

  /// No description provided for @mileageNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get mileageNotes;

  /// No description provided for @mileageSave.
  ///
  /// In en, this message translates to:
  /// **'Save trip'**
  String get mileageSave;

  /// No description provided for @mileageStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get mileageStarted;

  /// No description provided for @mileageEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get mileageEnded;

  /// No description provided for @messengerTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messengerTitle;

  /// No description provided for @messengerNewSms.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get messengerNewSms;

  /// No description provided for @messengerCompose.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get messengerCompose;

  /// No description provided for @newSmsToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get newSmsToLabel;

  /// No description provided for @newSmsToHint.
  ///
  /// In en, this message translates to:
  /// **'Name or phone number'**
  String get newSmsToHint;

  /// No description provided for @newSmsSearchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get newSmsSearchCustomer;

  /// No description provided for @newSmsCustomerNoPhone.
  ///
  /// In en, this message translates to:
  /// **'This customer has no phone number yet. Add one first.'**
  String get newSmsCustomerNoPhone;

  /// No description provided for @newSmsMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get newSmsMessageHint;

  /// No description provided for @newSmsIntroWithBusiness.
  ///
  /// In en, this message translates to:
  /// **'{name} with {business}. Please reply with your name, service address, a short description of the work, and any related pictures.'**
  String newSmsIntroWithBusiness(Object name, Object business);

  /// No description provided for @newSmsIntroName.
  ///
  /// In en, this message translates to:
  /// **'{name} here. Please reply with your name, service address, a short description of the work, and any related pictures.'**
  String newSmsIntroName(Object name);

  /// No description provided for @newSmsIntroGeneric.
  ///
  /// In en, this message translates to:
  /// **'Hi! Please reply with your name, service address, a short description of the work, and any related pictures.'**
  String get newSmsIntroGeneric;

  /// No description provided for @newSmsSend.
  ///
  /// In en, this message translates to:
  /// **'Send text'**
  String get newSmsSend;

  /// No description provided for @newSmsNoBusinessLine.
  ///
  /// In en, this message translates to:
  /// **'Set up your business line first to text customers.'**
  String get newSmsNoBusinessLine;

  /// No description provided for @threadsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet. New customer messages show up here.'**
  String get threadsEmpty;

  /// No description provided for @threadFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get threadFilterAll;

  /// No description provided for @threadFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get threadFilterUnread;

  /// No description provided for @threadFilterAi.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get threadFilterAi;

  /// No description provided for @threadAiActive.
  ///
  /// In en, this message translates to:
  /// **'AI is replying'**
  String get threadAiActive;

  /// No description provided for @threadAiPaused.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get threadAiPaused;

  /// No description provided for @threadTakeOver.
  ///
  /// In en, this message translates to:
  /// **'Take over'**
  String get threadTakeOver;

  /// No description provided for @threadAiOn.
  ///
  /// In en, this message translates to:
  /// **'Turn AI On'**
  String get threadAiOn;

  /// No description provided for @threadAiOff.
  ///
  /// In en, this message translates to:
  /// **'Turn AI Off'**
  String get threadAiOff;

  /// No description provided for @threadAiPausedByReply.
  ///
  /// In en, this message translates to:
  /// **'You replied, so the AI paused in this chat. Tap \"Turn AI On\" when you want it to answer again.'**
  String get threadAiPausedByReply;

  /// No description provided for @threadForceBook.
  ///
  /// In en, this message translates to:
  /// **'Force Booking'**
  String get threadForceBook;

  /// No description provided for @threadForceBookTip.
  ///
  /// In en, this message translates to:
  /// **'Build the job from this conversation'**
  String get threadForceBookTip;

  /// No description provided for @threadForceBookReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the conversation...'**
  String get threadForceBookReading;

  /// No description provided for @threadForceBookNothing.
  ///
  /// In en, this message translates to:
  /// **'Not enough in this conversation yet. Add the service, the address or a time and try again.'**
  String get threadForceBookNothing;

  /// No description provided for @threadForceBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Force Booking'**
  String get threadForceBookTitle;

  /// No description provided for @threadLetAi.
  ///
  /// In en, this message translates to:
  /// **'Let it auto-reply'**
  String get threadLetAi;

  /// No description provided for @threadViewJob.
  ///
  /// In en, this message translates to:
  /// **'View job'**
  String get threadViewJob;

  /// No description provided for @threadJobsCount.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} jobs'**
  String threadJobsCount(int current, int total);

  /// No description provided for @threadSwipeJobs.
  ///
  /// In en, this message translates to:
  /// **'Swipe'**
  String get threadSwipeJobs;

  /// No description provided for @threadJobDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get threadJobDone;

  /// No description provided for @threadProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get threadProvider;

  /// No description provided for @threadInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get threadInputHint;

  /// No description provided for @threadAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo'**
  String get threadAttachPhoto;

  /// No description provided for @threadAssist.
  ///
  /// In en, this message translates to:
  /// **'Suggest a reply'**
  String get threadAssist;

  /// No description provided for @threadAssistIntro.
  ///
  /// In en, this message translates to:
  /// **'Thanks for reaching out! Here are my next openings:'**
  String get threadAssistIntro;

  /// No description provided for @threadAssistOutro.
  ///
  /// In en, this message translates to:
  /// **'Let me know which works and I\'ll send a price.'**
  String get threadAssistOutro;

  /// No description provided for @threadAssistNoSlots.
  ///
  /// In en, this message translates to:
  /// **'Thanks for reaching out! Let me check my schedule and get right back to you with times and a price.'**
  String get threadAssistNoSlots;

  /// No description provided for @threadAssistReady.
  ///
  /// In en, this message translates to:
  /// **'Reply drafted. Review and send'**
  String get threadAssistReady;

  /// No description provided for @threadWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Say hello to {name}'**
  String threadWelcomeTitle(String name);

  /// No description provided for @threadWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'This is the start of your conversation. Keep it friendly and professional.'**
  String get threadWelcomeBody;

  /// No description provided for @threadGreetingHi.
  ///
  /// In en, this message translates to:
  /// **'Hi! 👋'**
  String get threadGreetingHi;

  /// No description provided for @threadGreetingAvailability.
  ///
  /// In en, this message translates to:
  /// **'Hi! Do you have availability this week?'**
  String get threadGreetingAvailability;

  /// No description provided for @threadGreetingQuote.
  ///
  /// In en, this message translates to:
  /// **'Hi! Could you share a quote?'**
  String get threadGreetingQuote;

  /// No description provided for @threadEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation.'**
  String get threadEmpty;

  /// No description provided for @threadNotFound.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found'**
  String get threadNotFound;

  /// Composer button, shown while messages go to the CUSTOMER. The label is the ACTION: tapping switches to talking privately with the assistant.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get threadAskAi;

  /// Composer button, shown while messages go to the ASSISTANT. The label is the ACTION: tapping switches back to texting the customer.
  ///
  /// In en, this message translates to:
  /// **'Text customer'**
  String get threadTextCustomer;

  /// Persistent strip above the composer while private mode is armed. A hint disappears on the first keystroke, so this carries the warning instead.
  ///
  /// In en, this message translates to:
  /// **'Only you. The customer won\'t see this.'**
  String get threadPrivateBanner;

  /// No description provided for @threadPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the assistant what to do…'**
  String get threadPrivateHint;

  /// No description provided for @threadPrivateBadge.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get threadPrivateBadge;

  /// Header of the incoming job referrals card on the contractor home screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{A pro passed you a job} other{{count} pros passed you jobs}}'**
  String referralInboxTitle(int count);

  /// No description provided for @referralAccept.
  ///
  /// In en, this message translates to:
  /// **'Take it'**
  String get referralAccept;

  /// No description provided for @referralDecline.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get referralDecline;

  /// No description provided for @referralAccepted.
  ///
  /// In en, this message translates to:
  /// **'It\'s yours. The job moved to your calendar.'**
  String get referralAccepted;

  /// No description provided for @referralDeclined.
  ///
  /// In en, this message translates to:
  /// **'Passed. They can offer it to someone else.'**
  String get referralDeclined;

  /// Title of the feed screen. Deliberately not "neighborhood": the feed is national and always was, every post is visible everywhere in the country.
  ///
  /// In en, this message translates to:
  /// **'Real work'**
  String get feedTitle;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No work posted yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Before-and-after jobs from pros around the country show up here.'**
  String get feedEmptyBody;

  /// No description provided for @feedBookThis.
  ///
  /// In en, this message translates to:
  /// **'Book this'**
  String get feedBookThis;

  /// No description provided for @feedBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get feedBookAgain;

  /// No description provided for @feedYourPost.
  ///
  /// In en, this message translates to:
  /// **'Your post'**
  String get feedYourPost;

  /// No description provided for @profileFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get profileFollow;

  /// No description provided for @profileFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get profileFollowing;

  /// No description provided for @profileConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get profileConnect;

  /// No description provided for @profileConnectPending.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get profileConnectPending;

  /// No description provided for @profileBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get profileBlock;

  /// No description provided for @profileUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get profileUnblock;

  /// No description provided for @profileReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get profileReport;

  /// No description provided for @profileFollowersLabel.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get profileFollowersLabel;

  /// No description provided for @profileFollowingLabel.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get profileFollowingLabel;

  /// No description provided for @profileFollowersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String profileFollowersCount(int count);

  /// No description provided for @profileFollowingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} following'**
  String profileFollowingCount(int count);

  /// No description provided for @profileConnectSent.
  ///
  /// In en, this message translates to:
  /// **'Connection request sent'**
  String get profileConnectSent;

  /// No description provided for @profileBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get profileBlocked;

  /// No description provided for @profileAvailableForCollab.
  ///
  /// In en, this message translates to:
  /// **'Open to collaborate'**
  String get profileAvailableForCollab;

  /// No description provided for @profileYearsExperience.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs experience'**
  String profileYearsExperience(int years);

  /// No description provided for @connectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connectionsTitle;

  /// No description provided for @connectionsTabAll.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connectionsTabAll;

  /// No description provided for @connectionsTabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get connectionsTabRequests;

  /// No description provided for @connectionsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get connectionsAccept;

  /// No description provided for @connectionsDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get connectionsDecline;

  /// No description provided for @connectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No connections yet'**
  String get connectionsEmpty;

  /// No description provided for @connectionsRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get connectionsRequestsEmpty;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Posts you save appear here'**
  String get savedEmpty;

  /// No description provided for @feedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feedSave;

  /// No description provided for @postDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get postDelete;

  /// No description provided for @postDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get postDeleteConfirmTitle;

  /// No description provided for @postDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your post. This can\'t be undone.'**
  String get postDeleteConfirmBody;

  /// No description provided for @postDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get postDeleted;

  /// No description provided for @postNotPosted.
  ///
  /// In en, this message translates to:
  /// **'This post didn\'t upload, so nobody else can see it yet.'**
  String get postNotPosted;

  /// No description provided for @postNotPostedTile.
  ///
  /// In en, this message translates to:
  /// **'Not posted'**
  String get postNotPostedTile;

  /// No description provided for @postPostingTile.
  ///
  /// In en, this message translates to:
  /// **'Posting…'**
  String get postPostingTile;

  /// No description provided for @postPosting.
  ///
  /// In en, this message translates to:
  /// **'Still uploading. It will show here when it\'s up.'**
  String get postPosting;

  /// No description provided for @postNotPublished.
  ///
  /// In en, this message translates to:
  /// **'This post wasn\'t published: one of its photos didn\'t pass review, for example because it shows a customer\'s name, address or phone. Delete it and post the job again with other photos.'**
  String get postNotPublished;

  /// No description provided for @postNotPublishedTile.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get postNotPublishedTile;

  /// No description provided for @feedSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get feedSaved;

  /// No description provided for @feedShowMore.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get feedShowMore;

  /// No description provided for @feedShowLess.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get feedShowLess;

  /// No description provided for @feedVideoEncoding.
  ///
  /// In en, this message translates to:
  /// **'Encoding…'**
  String get feedVideoEncoding;

  /// No description provided for @feedVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'Video couldn\'t be processed'**
  String get feedVideoFailed;

  /// No description provided for @feedCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get feedCommentsTitle;

  /// No description provided for @feedAddCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment…'**
  String get feedAddCommentHint;

  /// No description provided for @feedTabFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get feedTabFollowing;

  /// No description provided for @feedTabDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get feedTabDiscover;

  /// No description provided for @feedTabTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get feedTabTrending;

  /// No description provided for @blockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedTitle;

  /// No description provided for @blockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get blockedEmpty;

  /// No description provided for @feedLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get feedLike;

  /// No description provided for @feedComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get feedComment;

  /// No description provided for @feedShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get feedShare;

  /// No description provided for @feedCostLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get feedCostLabor;

  /// No description provided for @feedCostMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get feedCostMaterials;

  /// No description provided for @feedCostTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get feedCostTotal;

  /// No description provided for @postNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a completed job'**
  String get postNewTitle;

  /// No description provided for @postPickJob.
  ///
  /// In en, this message translates to:
  /// **'Pick a completed job'**
  String get postPickJob;

  /// No description provided for @postMediaSection.
  ///
  /// In en, this message translates to:
  /// **'Photos & video'**
  String get postMediaSection;

  /// No description provided for @postAddVideo.
  ///
  /// In en, this message translates to:
  /// **'Add a video (max 1 min)'**
  String get postAddVideo;

  /// No description provided for @postVideoReady.
  ///
  /// In en, this message translates to:
  /// **'Video ready'**
  String get postVideoReady;

  /// No description provided for @postVideoProcessing.
  ///
  /// In en, this message translates to:
  /// **'Preparing video…'**
  String get postVideoProcessing;

  /// No description provided for @postVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That video is too large even after compression. Try a shorter clip.'**
  String get postVideoTooLarge;

  /// No description provided for @postVideoTooLargeMb.
  ///
  /// In en, this message translates to:
  /// **'That video is too large ({mb} MB). The maximum is 200 MB, so try a shorter clip.'**
  String postVideoTooLargeMb(int mb);

  /// No description provided for @postVideoCompressFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t process that video. Try another one.'**
  String get postVideoCompressFailed;

  /// No description provided for @postPickJobHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a finished job to show off, or add one you did before.'**
  String get postPickJobHint;

  /// No description provided for @postCreateJob.
  ///
  /// In en, this message translates to:
  /// **'Add a past job'**
  String get postCreateJob;

  /// No description provided for @postCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get postCaption;

  /// No description provided for @postCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Say a little about the work'**
  String get postCaptionHint;

  /// No description provided for @postPriceVisibility.
  ///
  /// In en, this message translates to:
  /// **'Show pricing'**
  String get postPriceVisibility;

  /// No description provided for @postPublic.
  ///
  /// In en, this message translates to:
  /// **'Show total'**
  String get postPublic;

  /// No description provided for @postRanged.
  ///
  /// In en, this message translates to:
  /// **'Show a range'**
  String get postRanged;

  /// No description provided for @postHidden.
  ///
  /// In en, this message translates to:
  /// **'Hide pricing'**
  String get postHidden;

  /// No description provided for @postAudience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get postAudience;

  /// No description provided for @postAudienceLocal.
  ///
  /// In en, this message translates to:
  /// **'Local feed'**
  String get postAudienceLocal;

  /// No description provided for @postAudienceFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get postAudienceFollowers;

  /// No description provided for @postAudiencePrivate.
  ///
  /// In en, this message translates to:
  /// **'Customer only'**
  String get postAudiencePrivate;

  /// No description provided for @postPublish.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postPublish;

  /// No description provided for @postPublished.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get postPublished;

  /// No description provided for @postReviewRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a review request?'**
  String get postReviewRequestTitle;

  /// No description provided for @postReviewRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get postReviewRequestSend;

  /// No description provided for @portfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolioTitle;

  /// No description provided for @portfolioEmpty.
  ///
  /// In en, this message translates to:
  /// **'Share your first completed job to start your portfolio.'**
  String get portfolioEmpty;

  /// No description provided for @contractorProfileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get contractorProfileVerified;

  /// No description provided for @contractorProfileReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get contractorProfileReviews;

  /// No description provided for @contractorProfilePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Recent work'**
  String get contractorProfilePortfolio;

  /// No description provided for @contractorProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contractorProfileMessage;

  /// No description provided for @contractorProfileBook.
  ///
  /// In en, this message translates to:
  /// **'Book a service'**
  String get contractorProfileBook;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get scheduleToday;

  /// No description provided for @scheduleUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get scheduleUpcoming;

  /// No description provided for @scheduleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet. Find a pro to book one.'**
  String get scheduleEmpty;

  /// No description provided for @scheduleOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get scheduleOnTheWay;

  /// No description provided for @apptStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get apptStatusScheduled;

  /// No description provided for @apptStatusEnRoute.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get apptStatusEnRoute;

  /// No description provided for @apptStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get apptStatusInProgress;

  /// No description provided for @apptStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get apptStatusCompleted;

  /// No description provided for @apptStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get apptStatusCancelled;

  /// No description provided for @apptMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get apptMessage;

  /// No description provided for @apptReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get apptReschedule;

  /// No description provided for @apptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get apptCancel;

  /// No description provided for @apptCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this appointment?'**
  String get apptCancelConfirmTitle;

  /// No description provided for @apptCancelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your pro will be notified that this appointment was cancelled.'**
  String get apptCancelConfirmBody;

  /// No description provided for @apptCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep appointment'**
  String get apptCancelKeep;

  /// No description provided for @apptMessageNoThread.
  ///
  /// In en, this message translates to:
  /// **'No conversation with this pro yet.'**
  String get apptMessageNoThread;

  /// No description provided for @apptNotFound.
  ///
  /// In en, this message translates to:
  /// **'Appointment not found'**
  String get apptNotFound;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'What do you need done?'**
  String get searchPrompt;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. clean my deck, fix a sink'**
  String get searchHint;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get searchCategories;

  /// No description provided for @searchNearbyPros.
  ///
  /// In en, this message translates to:
  /// **'Pros near you'**
  String get searchNearbyPros;

  /// No description provided for @searchOffline.
  ///
  /// In en, this message translates to:
  /// **'Search needs a connection. Browse your saved work meanwhile.'**
  String get searchOffline;

  /// No description provided for @searchBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked. See it under Schedule.'**
  String get searchBooked;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifTitle;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get notifEmpty;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAllRead;

  /// No description provided for @notifEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get notifEnable;

  /// No description provided for @notifActionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get notifActionReply;

  /// No description provided for @notifActionMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get notifActionMarkRead;

  /// No description provided for @notifReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Tap to open the chat.'**
  String get notifReplyFailed;

  /// No description provided for @alarmOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'I\'m on my way'**
  String get alarmOnMyWay;

  /// No description provided for @alarmSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get alarmSnooze;

  /// No description provided for @alarmOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get alarmOpen;

  /// No description provided for @dashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you set up'**
  String get dashEmptyTitle;

  /// No description provided for @dashEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first job and customer. Everything saves right here on your phone.'**
  String get dashEmptyBody;

  /// No description provided for @dashAddFirstJob.
  ///
  /// In en, this message translates to:
  /// **'Add your first job'**
  String get dashAddFirstJob;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get statusEstimated;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get authWelcomeBack;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authContinueApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueApple;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get authPasswordHint;

  /// No description provided for @authPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get authPasswordRule;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgot;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// No description provided for @authFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get authFirstName;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get authLastName;

  /// No description provided for @authPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get authPhone;

  /// No description provided for @authBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get authBusinessName;

  /// No description provided for @authProProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your pro profile'**
  String get authProProfileTitle;

  /// No description provided for @authProProfileBody.
  ///
  /// In en, this message translates to:
  /// **'This account isn\'t set up as a contractor yet. Add your business name to activate your pro tools.'**
  String get authProProfileBody;

  /// No description provided for @authProProfileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Activate pro profile'**
  String get authProProfileConfirm;

  /// No description provided for @authProProfileSkip.
  ///
  /// In en, this message translates to:
  /// **'Continue as customer'**
  String get authProProfileSkip;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Sync across devices and back up everything you\'ve added.'**
  String get authCreateAccountSub;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authWhyAccount.
  ///
  /// In en, this message translates to:
  /// **'You can keep using the app without one. An account just syncs your work to the cloud.'**
  String get authWhyAccount;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get authSessionExpired;

  /// No description provided for @authSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String authSignedInAs(String name);

  /// No description provided for @authSignInToSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync'**
  String get authSignInToSync;

  /// No description provided for @authAnonymous.
  ///
  /// In en, this message translates to:
  /// **'You\'re using the app without an account'**
  String get authAnonymous;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsDarkMode;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get settingsSync;

  /// No description provided for @settingsSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get settingsSyncNow;

  /// No description provided for @settingsPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All changes saved} =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String settingsPendingChanges(int count);

  /// No description provided for @settingsSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get settingsSubscription;

  /// No description provided for @settingsManagePlan.
  ///
  /// In en, this message translates to:
  /// **'Manage plan'**
  String get settingsManagePlan;

  /// No description provided for @settingsFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get settingsFreePlan;

  /// No description provided for @settingsTier1Plan.
  ///
  /// In en, this message translates to:
  /// **'Pro plan'**
  String get settingsTier1Plan;

  /// No description provided for @settingsTier2Plan.
  ///
  /// In en, this message translates to:
  /// **'Workforce plan'**
  String get settingsTier2Plan;

  /// Plan name while the launch giveaway is unlocking everything for an account that never paid.
  ///
  /// In en, this message translates to:
  /// **'Full access'**
  String get settingsFullAccessPlan;

  /// Says when the giveaway ends, in place of a manage-subscription action there is nothing to manage for.
  ///
  /// In en, this message translates to:
  /// **'Free until {date}'**
  String settingsFreeUntil(String date);

  /// No description provided for @settingsUpgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get settingsUpgradeToPro;

  /// No description provided for @settingsUpgradeToWorkforce.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Workforce'**
  String get settingsUpgradeToWorkforce;

  /// No description provided for @settingsManageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get settingsManageSubscription;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Make every quote your best one.'**
  String get paywallTitle;

  /// No description provided for @paywallTrial.
  ///
  /// In en, this message translates to:
  /// **'7-day free trial'**
  String get paywallTrial;

  /// No description provided for @paywallStartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get paywallStartTrial;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get paywallRestore;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get paywallTerms;

  /// No description provided for @paywallPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get paywallPrivacy;

  /// No description provided for @paywallComingSoon.
  ///
  /// In en, this message translates to:
  /// **'In-app purchases open soon. Everything you\'ve added stays free in the meantime.'**
  String get paywallComingSoon;

  /// No description provided for @paywallPlanProTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get paywallPlanProTitle;

  /// No description provided for @paywallPlanWorkforceTitle.
  ///
  /// In en, this message translates to:
  /// **'Workforce'**
  String get paywallPlanWorkforceTitle;

  /// No description provided for @paywallPlanLengthMonthly.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewing monthly subscription'**
  String get paywallPlanLengthMonthly;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'A premium feature'**
  String get lockedTitle;

  /// No description provided for @lockedUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockedUnlock;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to do this.'**
  String get errorOffline;

  /// No description provided for @errorOfflineEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimates need a connection. We saved your photo and will process it when you\'re back online.'**
  String get errorOfflineEstimate;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileTitle;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and cannot be undone. Are you sure?'**
  String get profileDeleteConfirm;

  /// No description provided for @profileHourlyRate.
  ///
  /// In en, this message translates to:
  /// **'Hourly rate'**
  String get profileHourlyRate;

  /// No description provided for @profileBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get profileBusinessName;

  /// No description provided for @profileServiceZip.
  ///
  /// In en, this message translates to:
  /// **'Service-area ZIP'**
  String get profileServiceZip;

  /// No description provided for @profileServiceZipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 39631'**
  String get profileServiceZipHint;

  /// No description provided for @profileServiceZipDesc.
  ///
  /// In en, this message translates to:
  /// **'Where you work. We use it to give you a local phone number and to show you to nearby customers.'**
  String get profileServiceZipDesc;

  /// No description provided for @profileServiceRadius.
  ///
  /// In en, this message translates to:
  /// **'How far you travel (miles)'**
  String get profileServiceRadius;

  /// No description provided for @profileServiceRadiusHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 25'**
  String get profileServiceRadiusHint;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profileFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get profileLastName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileEmailLocked.
  ///
  /// In en, this message translates to:
  /// **'Your email is your sign-in and can\'t be changed here.'**
  String get profileEmailLocked;

  /// No description provided for @profilePublicSection.
  ///
  /// In en, this message translates to:
  /// **'Public profile'**
  String get profilePublicSection;

  /// No description provided for @profileTrades.
  ///
  /// In en, this message translates to:
  /// **'Trades you work'**
  String get profileTrades;

  /// No description provided for @profileHeadline.
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get profileHeadline;

  /// No description provided for @profileHeadlineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Licensed painter · 10 yrs'**
  String get profileHeadlineHint;

  /// No description provided for @profileBio.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileBio;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'Tell clients about your work and what you specialize in.'**
  String get profileBioHint;

  /// No description provided for @profileYearsExpLabel.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get profileYearsExpLabel;

  /// No description provided for @profileCollabHint.
  ///
  /// In en, this message translates to:
  /// **'Let other pros know you\'re open to teaming up.'**
  String get profileCollabHint;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get profileDangerZone;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNew;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotTitle;

  /// No description provided for @forgotEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get forgotEmail;

  /// No description provided for @forgotSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get forgotSendCode;

  /// No description provided for @forgotCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get forgotCode;

  /// No description provided for @forgotNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get forgotNewPassword;

  /// No description provided for @forgotReset.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotReset;

  /// No description provided for @forgotCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to your email'**
  String get forgotCodeSent;

  /// No description provided for @forgotIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send a code to reset your password.'**
  String get forgotIntro;

  /// No description provided for @forgotSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset. Please sign in.'**
  String get forgotSuccess;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Get verified'**
  String get verifyTitle;

  /// No description provided for @verifyTier1Required.
  ///
  /// In en, this message translates to:
  /// **'Verification is a Pro feature. Upgrade to submit your business for review.'**
  String get verifyTier1Required;

  /// No description provided for @verifyUpgrade.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get verifyUpgrade;

  /// No description provided for @verifyStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Business info'**
  String get verifyStep1Title;

  /// No description provided for @verifyBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get verifyBusinessName;

  /// No description provided for @verifyEin.
  ///
  /// In en, this message translates to:
  /// **'EIN (optional)'**
  String get verifyEin;

  /// No description provided for @verifyZip.
  ///
  /// In en, this message translates to:
  /// **'Service area ZIP'**
  String get verifyZip;

  /// No description provided for @verifyRadius.
  ///
  /// In en, this message translates to:
  /// **'Service radius'**
  String get verifyRadius;

  /// No description provided for @verifyRadiusMiles.
  ///
  /// In en, this message translates to:
  /// **'{miles} mi'**
  String verifyRadiusMiles(int miles);

  /// No description provided for @verifyStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get verifyStep2Title;

  /// No description provided for @verifyIdFront.
  ///
  /// In en, this message translates to:
  /// **'ID front'**
  String get verifyIdFront;

  /// No description provided for @verifyIdBack.
  ///
  /// In en, this message translates to:
  /// **'ID back'**
  String get verifyIdBack;

  /// No description provided for @verifySelfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie'**
  String get verifySelfie;

  /// No description provided for @verifyStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get verifyStep3Title;

  /// No description provided for @verifyPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Add a few photos of your best work. You can skip this for now.'**
  String get verifyPortfolio;

  /// No description provided for @verifyStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Agreement'**
  String get verifyStep4Title;

  /// No description provided for @verifyAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms of service and verification policy.'**
  String get verifyAgreeTerms;

  /// No description provided for @verifyAgree10dlc.
  ///
  /// In en, this message translates to:
  /// **'By providing my phone number, I agree to receive SMS account, appointment and customer-messaging notifications from Hometown Workforce. Message frequency may vary. Standard Message and Data Rates may apply. Reply STOP to opt out. Reply HELP for help. We will not share mobile information with third parties for promotional or marketing purposes.'**
  String get verifyAgree10dlc;

  /// No description provided for @smsOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'SMS notifications'**
  String get smsOptInTitle;

  /// No description provided for @smsOptInIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your personal mobile number to get account, appointment and customer-messaging text alerts from Hometown Workforce. This is where you receive alerts, not your business line.'**
  String get smsOptInIntro;

  /// No description provided for @smsOptInPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Your mobile phone number'**
  String get smsOptInPhoneLabel;

  /// No description provided for @smsOptInPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'(555) 123-4567'**
  String get smsOptInPhoneHint;

  /// No description provided for @smsOptInConsent.
  ///
  /// In en, this message translates to:
  /// **'By providing your phone number, you agree to receive SMS account, appointment and customer-messaging notifications from Hometown Workforce. Message frequency may vary. Standard Message and Data Rates may apply. Reply STOP to opt out. Reply HELP for help. We will not share mobile information with third parties for promotional or marketing purposes.'**
  String get smsOptInConsent;

  /// No description provided for @smsOptInTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get smsOptInTerms;

  /// No description provided for @smsOptInPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get smsOptInPrivacy;

  /// No description provided for @smsOptInPolicyLine.
  ///
  /// In en, this message translates to:
  /// **'See our {terms} and {privacy}.'**
  String smsOptInPolicyLine(Object privacy, Object terms);

  /// No description provided for @smsOptInSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign up for SMS updates'**
  String get smsOptInSubmit;

  /// No description provided for @smsOptInDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed up for SMS updates.'**
  String get smsOptInDone;

  /// No description provided for @smsOptInError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your SMS sign-up. Check your connection and try again.'**
  String get smsOptInError;

  /// No description provided for @verifySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get verifySubmit;

  /// No description provided for @verifySubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t submit your application. Check your connection and try again.'**
  String get verifySubmitFailed;

  /// No description provided for @verifySubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get verifySubmittedTitle;

  /// No description provided for @verifySubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We review applications within 48 hours and will let you know once you are verified.'**
  String get verifySubmittedBody;

  /// No description provided for @verifyComingSoon.
  ///
  /// In en, this message translates to:
  /// **'We will review your application and follow up by email.'**
  String get verifyComingSoon;

  /// No description provided for @trustChipUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Get approved to take clients'**
  String get trustChipUnverifiedTitle;

  /// No description provided for @trustChipUnverifiedBody.
  ///
  /// In en, this message translates to:
  /// **'Use every tool now. To be hired by customers and accept referred jobs, get approved by an admin. It\'s free.'**
  String get trustChipUnverifiedBody;

  /// No description provided for @trustChipUnverifiedCta.
  ///
  /// In en, this message translates to:
  /// **'Get approved'**
  String get trustChipUnverifiedCta;

  /// No description provided for @trustChipReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Application under review'**
  String get trustChipReviewTitle;

  /// No description provided for @trustChipReviewBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re reviewing your details. You\'ll be hireable as soon as you\'re approved. Keep using your tools meanwhile.'**
  String get trustChipReviewBody;

  /// No description provided for @trustChipRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval needs attention'**
  String get trustChipRejectedTitle;

  /// No description provided for @trustChipRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your application wasn\'t approved. Review the reason and resubmit.'**
  String get trustChipRejectedBody;

  /// No description provided for @trustChipRejectedCta.
  ///
  /// In en, this message translates to:
  /// **'Review & resubmit'**
  String get trustChipRejectedCta;

  /// No description provided for @trustChipApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Approved Pro'**
  String get trustChipApprovedTitle;

  /// No description provided for @trustChipApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re verified. Customers can hire you and pros can refer you work.'**
  String get trustChipApprovedBody;

  /// No description provided for @trustGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Approval required'**
  String get trustGateTitle;

  /// No description provided for @trustGateBody.
  ///
  /// In en, this message translates to:
  /// **'An admin needs to approve you before you can {action}. It\'s free: just add a few details so customers can trust you.'**
  String trustGateBody(Object action);

  /// No description provided for @trustGateActionReceiveClients.
  ///
  /// In en, this message translates to:
  /// **'be hired by customers'**
  String get trustGateActionReceiveClients;

  /// No description provided for @trustGateActionReceiveReferrals.
  ///
  /// In en, this message translates to:
  /// **'accept referred jobs'**
  String get trustGateActionReceiveReferrals;

  /// No description provided for @trustGateActionPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'publish your public profile'**
  String get trustGateActionPublicProfile;

  /// No description provided for @trustGateCta.
  ///
  /// In en, this message translates to:
  /// **'Get approved'**
  String get trustGateCta;

  /// No description provided for @approvedProBadge.
  ///
  /// In en, this message translates to:
  /// **'Approved Pro'**
  String get approvedProBadge;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Business line'**
  String get phoneTitle;

  /// No description provided for @phoneActivating.
  ///
  /// In en, this message translates to:
  /// **'Activating your business line...'**
  String get phoneActivating;

  /// No description provided for @phoneActivatingBody.
  ///
  /// In en, this message translates to:
  /// **'Your number is being provisioned. Check back shortly.'**
  String get phoneActivatingBody;

  /// No description provided for @phoneNeedsZipTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you work?'**
  String get phoneNeedsZipTitle;

  /// No description provided for @phoneNeedsZipBody.
  ///
  /// In en, this message translates to:
  /// **'Add your service-area ZIP code so we can give you a phone number that\'s local to your customers. People are far more likely to answer a local number.'**
  String get phoneNeedsZipBody;

  /// No description provided for @phoneNeedsZipAction.
  ///
  /// In en, this message translates to:
  /// **'Add your service area'**
  String get phoneNeedsZipAction;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Your business number'**
  String get phoneNumber;

  /// No description provided for @phoneCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get phoneCopy;

  /// No description provided for @phoneCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get phoneCopied;

  /// No description provided for @phoneUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage this month'**
  String get phoneUsage;

  /// No description provided for @phoneCalls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 call} other{{count} calls}}'**
  String phoneCalls(int count);

  /// No description provided for @phoneTexts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 text} other{{count} texts}}'**
  String phoneTexts(int count);

  /// No description provided for @phoneBehavior.
  ///
  /// In en, this message translates to:
  /// **'Line behavior'**
  String get phoneBehavior;

  /// No description provided for @phoneGreeting.
  ///
  /// In en, this message translates to:
  /// **'Greeting'**
  String get phoneGreeting;

  /// No description provided for @phoneGreetingHint.
  ///
  /// In en, this message translates to:
  /// **'The first thing the assistant says to a new customer who texts this number.'**
  String get phoneGreetingHint;

  /// No description provided for @phoneAutoReply.
  ///
  /// In en, this message translates to:
  /// **'AI auto-reply'**
  String get phoneAutoReply;

  /// No description provided for @phoneAutoReplyDesc.
  ///
  /// In en, this message translates to:
  /// **'The assistant answers new texts and follows up until a job is booked. Turn off to handle every text yourself.'**
  String get phoneAutoReplyDesc;

  /// No description provided for @phoneBusinessHours.
  ///
  /// In en, this message translates to:
  /// **'Business hours only'**
  String get phoneBusinessHours;

  /// No description provided for @phoneBusinessHoursDesc.
  ///
  /// In en, this message translates to:
  /// **'Outside your set hours, the assistant lets customers know you\'ll reply the next working day.'**
  String get phoneBusinessHoursDesc;

  /// No description provided for @phoneVacation.
  ///
  /// In en, this message translates to:
  /// **'Vacation mode'**
  String get phoneVacation;

  /// No description provided for @phoneVacationDesc.
  ///
  /// In en, this message translates to:
  /// **'Pause new bookings. The assistant still replies politely and saves the lead for later.'**
  String get phoneVacationDesc;

  /// No description provided for @phoneForwarding.
  ///
  /// In en, this message translates to:
  /// **'Forward calls to my phone'**
  String get phoneForwarding;

  /// No description provided for @phoneForwardingDesc.
  ///
  /// In en, this message translates to:
  /// **'Incoming calls to your business number ring your personal phone.'**
  String get phoneForwardingDesc;

  /// No description provided for @phoneForwardNumber.
  ///
  /// In en, this message translates to:
  /// **'Forward to this number'**
  String get phoneForwardNumber;

  /// No description provided for @phoneForwardNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. (555) 123-4567'**
  String get phoneForwardNumberHint;

  /// No description provided for @phoneSave.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get phoneSave;

  /// No description provided for @phoneSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get phoneSaved;

  /// No description provided for @phoneTier2Required.
  ///
  /// In en, this message translates to:
  /// **'The business line is a Workforce feature. Upgrade to claim your number.'**
  String get phoneTier2Required;

  /// No description provided for @phoneUpgrade.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get phoneUpgrade;

  /// No description provided for @phoneActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get phoneActiveLabel;

  /// No description provided for @phoneHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How your line works'**
  String get phoneHowTitle;

  /// No description provided for @phoneHowStep1.
  ///
  /// In en, this message translates to:
  /// **'Share this number with customers, or put it on your truck, cards and listings.'**
  String get phoneHowStep1;

  /// No description provided for @phoneHowStep2.
  ///
  /// In en, this message translates to:
  /// **'When they text, your assistant replies right away: it answers questions, quotes and books jobs.'**
  String get phoneHowStep2;

  /// No description provided for @phoneHowStep3.
  ///
  /// In en, this message translates to:
  /// **'Every conversation lands in your inbox. Jump in any time and the assistant steps aside.'**
  String get phoneHowStep3;

  /// No description provided for @phoneUsageCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get phoneUsageCalls;

  /// No description provided for @phoneUsageTexts.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get phoneUsageTexts;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsBusinessLine.
  ///
  /// In en, this message translates to:
  /// **'Business line'**
  String get settingsBusinessLine;

  /// No description provided for @menuViewAsConsumer.
  ///
  /// In en, this message translates to:
  /// **'View as consumer'**
  String get menuViewAsConsumer;

  /// No description provided for @menuViewAsContractor.
  ///
  /// In en, this message translates to:
  /// **'Back to contractor view'**
  String get menuViewAsContractor;

  /// No description provided for @menuGetVerified.
  ///
  /// In en, this message translates to:
  /// **'Get verified'**
  String get menuGetVerified;

  /// No description provided for @menuVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification pending'**
  String get menuVerificationPending;

  /// No description provided for @menuVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified pro'**
  String get menuVerifiedBadge;

  /// No description provided for @menuHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get menuHelpSupport;

  /// No description provided for @menuPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get menuPlanFree;

  /// No description provided for @menuPlanTier1.
  ///
  /// In en, this message translates to:
  /// **'Pro toolkit'**
  String get menuPlanTier1;

  /// No description provided for @menuPlanTier2.
  ///
  /// In en, this message translates to:
  /// **'Workforce pro'**
  String get menuPlanTier2;

  /// No description provided for @menuGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get menuGuestTitle;

  /// No description provided for @menuGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync across devices'**
  String get menuGuestSubtitle;

  /// No description provided for @menuOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Account menu'**
  String get menuOpenProfile;

  /// No description provided for @authSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in anytime. Your data stays safe on this device.'**
  String get authSignOutConfirmBody;

  /// No description provided for @reportPostAction.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get reportPostAction;

  /// No description provided for @reportPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get reportPostTitle;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or misleading'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud'**
  String get reportReasonScam;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Our team will review this post.'**
  String get reportSubmitted;

  /// No description provided for @blockUserAction.
  ///
  /// In en, this message translates to:
  /// **'Block this pro'**
  String get blockUserAction;

  /// No description provided for @blockUserConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this pro?'**
  String get blockUserConfirmTitle;

  /// No description provided for @blockUserConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see their posts in your feed anymore. You can unblock them from Settings.'**
  String get blockUserConfirmBody;

  /// No description provided for @blockUserDone.
  ///
  /// In en, this message translates to:
  /// **'Pro blocked'**
  String get blockUserDone;

  /// No description provided for @blockedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsersTitle;

  /// No description provided for @blockedUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedUsersEmpty;

  /// No description provided for @commonUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get commonUnblock;

  /// No description provided for @commonBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get commonBlock;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get settingsPrivacySection;

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegalSection;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTerms;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About this app'**
  String get settingsAbout;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @authAgreeNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our'**
  String get authAgreeNotice;

  /// No description provided for @paywallPerkSnap.
  ///
  /// In en, this message translates to:
  /// **'Quote from a photo in seconds'**
  String get paywallPerkSnap;

  /// No description provided for @paywallPerkMagicLink.
  ///
  /// In en, this message translates to:
  /// **'Send a magic link to collect photos'**
  String get paywallPerkMagicLink;

  /// No description provided for @paywallPerkUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited jobs, photos, and receipts'**
  String get paywallPerkUnlimited;

  /// No description provided for @paywallPerkSync.
  ///
  /// In en, this message translates to:
  /// **'Sync across all your devices'**
  String get paywallPerkSync;

  /// No description provided for @paywallHeadline.
  ///
  /// In en, this message translates to:
  /// **'Choose the plan that grows your business'**
  String get paywallHeadline;

  /// No description provided for @paywallSubhead.
  ///
  /// In en, this message translates to:
  /// **'Start with a 7-day free trial. Cancel anytime.'**
  String get paywallSubhead;

  /// No description provided for @paywallPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get paywallPerMonth;

  /// No description provided for @paywallAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewable monthly subscription'**
  String get paywallAutoRenew;

  /// No description provided for @paywallPerYear.
  ///
  /// In en, this message translates to:
  /// **'/yr'**
  String get paywallPerYear;

  /// No description provided for @paywallYearlyPerMonth.
  ///
  /// In en, this message translates to:
  /// **'About {price}/mo'**
  String paywallYearlyPerMonth(String price);

  /// No description provided for @paywallYearlySave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String paywallYearlySave(int percent);

  /// No description provided for @paywallAutoRenewYearly.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewable yearly subscription'**
  String get paywallAutoRenewYearly;

  /// No description provided for @paywallPlanLengthYearly.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewing yearly subscription'**
  String get paywallPlanLengthYearly;

  /// No description provided for @paywallProTagline.
  ///
  /// In en, this message translates to:
  /// **'Run your jobs like a pro'**
  String get paywallProTagline;

  /// No description provided for @paywallWorkforceTagline.
  ///
  /// In en, this message translates to:
  /// **'Let AI run your phone line'**
  String get paywallWorkforceTagline;

  /// No description provided for @paywallEverythingInPro.
  ///
  /// In en, this message translates to:
  /// **'Everything in Pro, plus:'**
  String get paywallEverythingInPro;

  /// No description provided for @paywallMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get paywallMostPopular;

  /// No description provided for @paywallContinue.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get paywallContinue;

  /// No description provided for @paywallSelectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get paywallSelectPlan;

  /// No description provided for @paywallSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get paywallSelected;

  /// No description provided for @paywallRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get paywallRestored;

  /// No description provided for @paywallNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases found'**
  String get paywallNothingToRestore;

  /// No description provided for @postGuidelinesNotice.
  ///
  /// In en, this message translates to:
  /// **'By posting you agree to our Community Guidelines'**
  String get postGuidelinesNotice;

  /// No description provided for @profileDeleteLocalDone.
  ///
  /// In en, this message translates to:
  /// **'Your account and local data were deleted.'**
  String get profileDeleteLocalDone;

  /// No description provided for @paywallChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get paywallChoosePlan;

  /// No description provided for @paywallMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthly;

  /// No description provided for @paywallYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearly;

  /// No description provided for @paywallTierPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get paywallTierPro;

  /// No description provided for @paywallTierWorkforce.
  ///
  /// In en, this message translates to:
  /// **'Workforce'**
  String get paywallTierWorkforce;

  /// No description provided for @paywallBestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get paywallBestValue;

  /// No description provided for @paywallPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. You were not charged.'**
  String get paywallPurchaseFailed;

  /// No description provided for @paywallLegalDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically for the same price and length unless canceled at least 24 hours before the current period ends. Payment is charged to your store account on confirmation, and your account is charged for renewal within 24 hours before the period ends. Manage or cancel anytime in your account settings.'**
  String get paywallLegalDisclosure;

  /// No description provided for @paywallHaveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a code?'**
  String get paywallHaveCode;

  /// No description provided for @settingsRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestorePurchases;

  /// No description provided for @jobAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get jobAddress;

  /// No description provided for @jobMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get jobMarkDone;

  /// No description provided for @jobCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get jobCreateInvoice;

  /// No description provided for @jobViewInvoice.
  ///
  /// In en, this message translates to:
  /// **'View invoice'**
  String get jobViewInvoice;

  /// No description provided for @jobViewEstimate.
  ///
  /// In en, this message translates to:
  /// **'View estimate'**
  String get jobViewEstimate;

  /// No description provided for @jobDraftInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'This job already has a draft invoice'**
  String get jobDraftInvoiceTitle;

  /// No description provided for @jobDraftInvoiceBody.
  ///
  /// In en, this message translates to:
  /// **'{amount}, not sent yet. Open it to finish it, or create another if this is a separate bill.'**
  String jobDraftInvoiceBody(String amount);

  /// No description provided for @jobDraftInvoiceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the draft'**
  String get jobDraftInvoiceOpen;

  /// No description provided for @jobDraftInvoiceNew.
  ///
  /// In en, this message translates to:
  /// **'Create another invoice'**
  String get jobDraftInvoiceNew;

  /// No description provided for @jobInvoiceRow.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number}'**
  String jobInvoiceRow(String number);

  /// No description provided for @customerText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get customerText;

  /// No description provided for @estimateDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this estimate? This can\'t be undone.'**
  String get estimateDeleteConfirm;

  /// No description provided for @estimateViewJob.
  ///
  /// In en, this message translates to:
  /// **'View linked job'**
  String get estimateViewJob;

  /// No description provided for @estimateSaved.
  ///
  /// In en, this message translates to:
  /// **'Estimate saved'**
  String get estimateSaved;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @invoiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Invoice saved'**
  String get invoiceSaved;

  /// No description provided for @invoiceCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get invoiceCreatedOn;

  /// No description provided for @invoiceSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get invoiceSentOn;

  /// No description provided for @invoicePaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicePaidOn;

  /// No description provided for @commonExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get commonExportCsv;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearchHint;

  /// No description provided for @apptRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Appointment rescheduled'**
  String get apptRescheduled;

  /// No description provided for @threadFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get threadFallbackName;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connection problem. Please try again.'**
  String get errorNetwork;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to that.'**
  String get errorForbidden;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'That was changed somewhere else. Pull to refresh.'**
  String get errorConflict;

  /// No description provided for @errorSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time is already booked. Pick another one.'**
  String get errorSlotTaken;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save on this device. Please try again.'**
  String get errorStorage;

  /// No description provided for @feedBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get feedBefore;

  /// No description provided for @feedAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get feedAfter;

  /// No description provided for @feedSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get feedSending;

  /// No description provided for @feedLocalPro.
  ///
  /// In en, this message translates to:
  /// **'Local pro'**
  String get feedLocalPro;

  /// No description provided for @feedProNumber.
  ///
  /// In en, this message translates to:
  /// **'Pro #{id}'**
  String feedProNumber(String id);

  /// No description provided for @commentYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get commentYou;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete comment?'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This comment will be removed for everyone.'**
  String get commentDeleteBody;

  /// No description provided for @scheduleYourPro.
  ///
  /// In en, this message translates to:
  /// **'Your pro'**
  String get scheduleYourPro;

  /// No description provided for @jobCapReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the free limit of 50 jobs. Create an account to keep going.'**
  String get jobCapReached;

  /// No description provided for @feedShareFallback.
  ///
  /// In en, this message translates to:
  /// **'Check out this local work'**
  String get feedShareFallback;

  /// No description provided for @categoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get categoryCleaning;

  /// No description provided for @categoryPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get categoryPlumbing;

  /// No description provided for @categoryElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get categoryElectrical;

  /// No description provided for @categoryPainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get categoryPainting;

  /// No description provided for @categoryLandscaping.
  ///
  /// In en, this message translates to:
  /// **'Landscaping'**
  String get categoryLandscaping;

  /// No description provided for @categoryHandyman.
  ///
  /// In en, this message translates to:
  /// **'Handyman'**
  String get categoryHandyman;

  /// No description provided for @categoryMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get categoryMoving;

  /// No description provided for @categoryHvac.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get categoryHvac;

  /// No description provided for @categoryRoofing.
  ///
  /// In en, this message translates to:
  /// **'Roofing'**
  String get categoryRoofing;

  /// No description provided for @categoryFlooring.
  ///
  /// In en, this message translates to:
  /// **'Flooring'**
  String get categoryFlooring;

  /// No description provided for @categoryAppliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get categoryAppliances;

  /// No description provided for @categoryPestControl.
  ///
  /// In en, this message translates to:
  /// **'Pest control'**
  String get categoryPestControl;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get calendarTitle;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled yet. Add a date to a job and it shows up here.'**
  String get calendarEmpty;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get calendarThisWeek;

  /// No description provided for @calendarLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get calendarLater;

  /// No description provided for @calendarUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'No date yet'**
  String get calendarUnscheduled;

  /// No description provided for @scheduleStatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get scheduleStatToday;

  /// No description provided for @scheduleTimeBlocked.
  ///
  /// In en, this message translates to:
  /// **'Time blocked off'**
  String get scheduleTimeBlocked;

  /// No description provided for @scheduleTimeUnblocked.
  ///
  /// In en, this message translates to:
  /// **'Time freed up'**
  String get scheduleTimeUnblocked;

  /// No description provided for @scheduleSelectJobs.
  ///
  /// In en, this message translates to:
  /// **'Select jobs'**
  String get scheduleSelectJobs;

  /// No description provided for @scheduleMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get scheduleMarkDone;

  /// No description provided for @scheduleSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String scheduleSelected(int count);

  /// No description provided for @scheduleStatWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get scheduleStatWeek;

  /// No description provided for @scheduleStatUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get scheduleStatUnscheduled;

  /// No description provided for @scheduleStatNext.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get scheduleStatNext;

  /// No description provided for @scheduleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This day is open'**
  String get scheduleEmptyTitle;

  /// No description provided for @scheduleEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No jobs or appointments scheduled. Add one or set your availability so customers can book.'**
  String get scheduleEmptyMessage;

  /// No description provided for @scheduleAddJob.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get scheduleAddJob;

  /// No description provided for @scheduleSetAvailability.
  ///
  /// In en, this message translates to:
  /// **'Set availability'**
  String get scheduleSetAvailability;

  /// No description provided for @apptRate.
  ///
  /// In en, this message translates to:
  /// **'Rate your pro'**
  String get apptRate;

  /// No description provided for @apptYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get apptYourRating;

  /// No description provided for @apptRateTitle.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get apptRateTitle;

  /// No description provided for @apptRateComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get apptRateComment;

  /// No description provided for @apptRateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get apptRateSubmit;

  /// No description provided for @apptRated.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your review!'**
  String get apptRated;

  /// No description provided for @dashPaidWeek.
  ///
  /// In en, this message translates to:
  /// **'Paid this week'**
  String get dashPaidWeek;

  /// No description provided for @dashOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get dashOutstanding;

  /// No description provided for @dashGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get dashGetStarted;

  /// No description provided for @dashStepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer'**
  String get dashStepCustomer;

  /// No description provided for @dashStepJob.
  ///
  /// In en, this message translates to:
  /// **'Create your first job'**
  String get dashStepJob;

  /// No description provided for @dashStepEstimate.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo estimate'**
  String get dashStepEstimate;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Hometown Workforce is locked'**
  String get lockTitle;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify. App lock unchanged.'**
  String get settingsAppLockFailed;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re booked!'**
  String get bookingConfirmedTitle;

  /// No description provided for @bookingConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Your appointment is confirmed.'**
  String get bookingConfirmedBody;

  /// No description provided for @bookingConfirmedWith.
  ///
  /// In en, this message translates to:
  /// **'Your appointment with {name} is confirmed.'**
  String bookingConfirmedWith(String name);

  /// No description provided for @bookingViewAppointment.
  ///
  /// In en, this message translates to:
  /// **'View appointment'**
  String get bookingViewAppointment;

  /// No description provided for @bookingKeepChatting.
  ///
  /// In en, this message translates to:
  /// **'Keep chatting'**
  String get bookingKeepChatting;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @projectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get projectsEmptyTitle;

  /// No description provided for @projectsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Group work that takes several visits, like a backyard refresh, into one plan you can book step by step.'**
  String get projectsEmptyBody;

  /// No description provided for @projectsNew.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get projectsNew;

  /// No description provided for @projectsActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get projectsActive;

  /// No description provided for @projectsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get projectsClosed;

  /// No description provided for @projectsJobsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} jobs'**
  String projectsJobsProgress(int done, int total);

  /// No description provided for @projectsNextVisit.
  ///
  /// In en, this message translates to:
  /// **'Next: {label}'**
  String projectsNextVisit(String label);

  /// No description provided for @projectStepBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get projectStepBook;

  /// No description provided for @projectStepMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get projectStepMarkDone;

  /// No description provided for @projectStepReopen.
  ///
  /// In en, this message translates to:
  /// **'Mark as planned'**
  String get projectStepReopen;

  /// No description provided for @projectStepRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get projectStepRemove;

  /// No description provided for @projectAddStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get projectAddStep;

  /// No description provided for @projectStepHint.
  ///
  /// In en, this message translates to:
  /// **'Step title'**
  String get projectStepHint;

  /// No description provided for @projectClose.
  ///
  /// In en, this message translates to:
  /// **'Close project'**
  String get projectClose;

  /// No description provided for @projectReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen project'**
  String get projectReopen;

  /// No description provided for @projectDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete project'**
  String get projectDelete;

  /// No description provided for @projectDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this project? Booked appointments stay on your schedule.'**
  String get projectDeleteConfirm;

  /// No description provided for @projectStepLinked.
  ///
  /// In en, this message translates to:
  /// **'Appointment linked to your project.'**
  String get projectStepLinked;

  /// No description provided for @projectDescribeLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you want to get done?'**
  String get projectDescribeLabel;

  /// No description provided for @projectDescribeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. refresh my backyard before summer'**
  String get projectDescribeHint;

  /// No description provided for @projectGeneratePlan.
  ///
  /// In en, this message translates to:
  /// **'Generate plan'**
  String get projectGeneratePlan;

  /// No description provided for @projectPlanSteps.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get projectPlanSteps;

  /// No description provided for @projectTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectTitleLabel;

  /// No description provided for @projectCreate.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get projectCreate;

  /// No description provided for @jobOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'On my way'**
  String get jobOnMyWay;

  /// No description provided for @jobOnMyWayMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}! I\'m on my way to your place now. See you soon. (Sent from Hometown Workforce)'**
  String jobOnMyWayMessage(String name);

  /// No description provided for @messagesAnonTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to message customers'**
  String get messagesAnonTitle;

  /// No description provided for @messagesAnonBody.
  ///
  /// In en, this message translates to:
  /// **'Customer conversations need an account so replies reach you anywhere.'**
  String get messagesAnonBody;

  /// No description provided for @socialAnonTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share your work'**
  String get socialAnonTitle;

  /// No description provided for @socialAnonBody.
  ///
  /// In en, this message translates to:
  /// **'Create a free account to post finished jobs and build your local reputation.'**
  String get socialAnonBody;

  /// No description provided for @authSignInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get authSignInCta;

  /// No description provided for @feedEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Find a pro'**
  String get feedEmptyCta;

  /// No description provided for @threadSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get threadSearchHint;

  /// No description provided for @threadSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get threadSortLabel;

  /// No description provided for @threadSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get threadSortRecent;

  /// No description provided for @threadSortCreated.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get threadSortCreated;

  /// No description provided for @threadSortAppointment.
  ///
  /// In en, this message translates to:
  /// **'Next appointment'**
  String get threadSortAppointment;

  /// No description provided for @threadFilterAppointments.
  ///
  /// In en, this message translates to:
  /// **'Active jobs'**
  String get threadFilterAppointments;

  /// No description provided for @threadYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: '**
  String get threadYouPrefix;

  /// No description provided for @threadNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get threadNoMessages;

  /// No description provided for @threadApptOn.
  ///
  /// In en, this message translates to:
  /// **'Appointment {date}'**
  String threadApptOn(String date);

  /// No description provided for @threadSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No conversations match “{query}”'**
  String threadSearchEmpty(String query);

  /// No description provided for @estimatorTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get estimatorTakePhoto;

  /// No description provided for @estimatorFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get estimatorFromGallery;

  /// No description provided for @estimateLivePrices.
  ///
  /// In en, this message translates to:
  /// **'Live prices'**
  String get estimateLivePrices;

  /// No description provided for @estimateApproxPrice.
  ///
  /// In en, this message translates to:
  /// **'Est.'**
  String get estimateApproxPrice;

  /// No description provided for @calendarDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled for this day.'**
  String get calendarDayEmpty;

  /// No description provided for @scheduleDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No appointments this day. Tap search to book a pro.'**
  String get scheduleDayEmpty;

  /// No description provided for @estimatorConvertToJob.
  ///
  /// In en, this message translates to:
  /// **'Convert to job'**
  String get estimatorConvertToJob;

  /// No description provided for @estimatorUseInJob.
  ///
  /// In en, this message translates to:
  /// **'Use in this job'**
  String get estimatorUseInJob;

  /// No description provided for @estimatorConvertedToJob.
  ///
  /// In en, this message translates to:
  /// **'Saved as a job'**
  String get estimatorConvertedToJob;

  /// No description provided for @estimatorMarkupHint.
  ///
  /// In en, this message translates to:
  /// **'Materials pickup fee'**
  String get estimatorMarkupHint;

  /// No description provided for @estimatorRefine.
  ///
  /// In en, this message translates to:
  /// **'Refine estimate'**
  String get estimatorRefine;

  /// No description provided for @estimatorYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get estimatorYourAnswer;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @invoiceFilterOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get invoiceFilterOutstanding;

  /// No description provided for @invoiceFilterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoiceFilterPaid;

  /// No description provided for @invoiceFilterDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invoiceFilterDraft;

  /// No description provided for @invoiceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by client, job, or amount'**
  String get invoiceSearchHint;

  /// No description provided for @invoiceStatOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get invoiceStatOverdue;

  /// No description provided for @invoiceStatAvgDays.
  ///
  /// In en, this message translates to:
  /// **'Avg days to pay'**
  String get invoiceStatAvgDays;

  /// No description provided for @invoiceStatDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String invoiceStatDays(int days);

  /// No description provided for @invoiceActionResend.
  ///
  /// In en, this message translates to:
  /// **'Resend to client'**
  String get invoiceActionResend;

  /// No description provided for @invoiceActionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get invoiceActionDuplicate;

  /// No description provided for @invoiceActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete invoice'**
  String get invoiceActionDelete;

  /// No description provided for @invoiceActionCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy invoice #'**
  String get invoiceActionCopyNumber;

  /// No description provided for @invoiceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Invoice deleted'**
  String get invoiceDeleted;

  /// No description provided for @invoiceDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Draft copy created'**
  String get invoiceDuplicated;

  /// No description provided for @invoiceNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Invoice number copied'**
  String get invoiceNumberCopied;

  /// No description provided for @invoiceDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this invoice?'**
  String get invoiceDeleteConfirmTitle;

  /// No description provided for @invoiceDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the invoice. This can\'t be undone.'**
  String get invoiceDeleteConfirmBody;

  /// No description provided for @invoiceOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d overdue'**
  String invoiceOverdueDays(int days);

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortAmountHigh.
  ///
  /// In en, this message translates to:
  /// **'Amount: high to low'**
  String get sortAmountHigh;

  /// No description provided for @sortAmountLow.
  ///
  /// In en, this message translates to:
  /// **'Amount: low to high'**
  String get sortAmountLow;

  /// No description provided for @sortMilesHigh.
  ///
  /// In en, this message translates to:
  /// **'Distance: long to short'**
  String get sortMilesHigh;

  /// No description provided for @sortMilesLow.
  ///
  /// In en, this message translates to:
  /// **'Distance: short to long'**
  String get sortMilesLow;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @invoiceStep1.
  ///
  /// In en, this message translates to:
  /// **'Pick a customer and add line items'**
  String get invoiceStep1;

  /// No description provided for @invoiceStep2.
  ///
  /// In en, this message translates to:
  /// **'Send the invoice in one tap'**
  String get invoiceStep2;

  /// No description provided for @invoiceStep3.
  ///
  /// In en, this message translates to:
  /// **'Get paid and track it here'**
  String get invoiceStep3;

  /// No description provided for @invoiceEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice'**
  String get invoiceEditTitle;

  /// No description provided for @invoiceBillTo.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get invoiceBillTo;

  /// No description provided for @invoicePickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get invoicePickCustomer;

  /// No description provided for @invoiceNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer linked'**
  String get invoiceNoCustomer;

  /// No description provided for @invoiceAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\"'**
  String invoiceAddCustomer(String name);

  /// No description provided for @invoiceAddCustomerNew.
  ///
  /// In en, this message translates to:
  /// **'Add new customer'**
  String get invoiceAddCustomerNew;

  /// No description provided for @invoiceLineItems.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get invoiceLineItems;

  /// No description provided for @invoiceAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line item'**
  String get invoiceAddLine;

  /// No description provided for @invoiceAddService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get invoiceAddService;

  /// No description provided for @invoiceAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get invoiceAddProduct;

  /// No description provided for @invoiceLineDesc.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get invoiceLineDesc;

  /// No description provided for @invoiceLineQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get invoiceLineQty;

  /// No description provided for @invoiceLineUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get invoiceLineUnitPrice;

  /// No description provided for @invoiceImportEstimate.
  ///
  /// In en, this message translates to:
  /// **'Import from estimate'**
  String get invoiceImportEstimate;

  /// No description provided for @invoiceImportEstimateTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an estimate'**
  String get invoiceImportEstimateTitle;

  /// No description provided for @invoiceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get invoiceSubtotal;

  /// No description provided for @invoiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get invoiceDiscount;

  /// No description provided for @invoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get invoiceTax;

  /// No description provided for @invoiceTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax rate %'**
  String get invoiceTaxRate;

  /// No description provided for @invoiceGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceGrandTotal;

  /// No description provided for @invoiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get invoiceNotes;

  /// No description provided for @invoiceNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Payment terms, thank-you note, etc.'**
  String get invoiceNotesHint;

  /// No description provided for @invoiceDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get invoiceDueDate;

  /// No description provided for @invoiceSetDueDate.
  ///
  /// In en, this message translates to:
  /// **'Set due date'**
  String get invoiceSetDueDate;

  /// No description provided for @invoiceNoLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line item to bill.'**
  String get invoiceNoLines;

  /// No description provided for @invoiceLineKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get invoiceLineKindService;

  /// No description provided for @invoiceLineKindProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get invoiceLineKindProduct;

  /// No description provided for @invoiceNoEstimates.
  ///
  /// In en, this message translates to:
  /// **'No estimates to import yet.'**
  String get invoiceNoEstimates;

  /// No description provided for @jobsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search jobs'**
  String get jobsSearchHint;

  /// No description provided for @jobFilterActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get jobFilterActive;

  /// No description provided for @jobFilterScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get jobFilterScheduled;

  /// No description provided for @jobFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get jobFilterDone;

  /// No description provided for @listNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get listNoMatches;

  /// No description provided for @feedNoCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment'**
  String get feedNoCommentsYet;

  /// No description provided for @contractorNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get contractorNoReviews;

  /// No description provided for @projectLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this project. Pull to retry.'**
  String get projectLoadError;

  /// No description provided for @estimatesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search estimates'**
  String get estimatesSearchHint;

  /// No description provided for @projectsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search projects'**
  String get projectsSearchHint;

  /// No description provided for @receiptsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search receipts'**
  String get receiptsSearchHint;

  /// No description provided for @mileageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search mileage'**
  String get mileageSearchHint;

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get customersSearchHint;

  /// No description provided for @commonThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get commonThisMonth;

  /// No description provided for @commonAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get commonAllTime;

  /// No description provided for @filterThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get filterThisWeek;

  /// No description provided for @filterThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get filterThisYear;

  /// No description provided for @estimatorLaborOnly.
  ///
  /// In en, this message translates to:
  /// **'Labor only. No itemized materials for this job.'**
  String get estimatorLaborOnly;

  /// No description provided for @estimateApproxNote.
  ///
  /// In en, this message translates to:
  /// **'Estimated prices. Check them at your supplier.'**
  String get estimateApproxNote;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get commonSaving;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @estimateUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get estimateUnitPrice;

  /// No description provided for @estimateQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get estimateQuantity;

  /// No description provided for @estimateEditMaterial.
  ///
  /// In en, this message translates to:
  /// **'Edit material'**
  String get estimateEditMaterial;

  /// No description provided for @customerLifetimeValue.
  ///
  /// In en, this message translates to:
  /// **'Lifetime value'**
  String get customerLifetimeValue;

  /// No description provided for @customerCompletedJobs.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get customerCompletedJobs;

  /// No description provided for @customerActiveJobs.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get customerActiveJobs;

  /// No description provided for @customerMapAction.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get customerMapAction;

  /// No description provided for @feedAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get feedAllCaughtUp;

  /// No description provided for @contractorStatRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get contractorStatRating;

  /// No description provided for @contractorStatReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get contractorStatReviews;

  /// No description provided for @contractorStatProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get contractorStatProjects;

  /// No description provided for @estimateEach.
  ///
  /// In en, this message translates to:
  /// **'/ea'**
  String get estimateEach;

  /// No description provided for @estimateIncludeMaterials.
  ///
  /// In en, this message translates to:
  /// **'Include materials in quote'**
  String get estimateIncludeMaterials;

  /// No description provided for @threadAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get threadAssistant;

  /// No description provided for @threadYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get threadYou;

  /// No description provided for @threadCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get threadCustomer;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @dateNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateNextWeek;

  /// No description provided for @datePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get datePick;

  /// No description provided for @jobCardEstimatedPrice.
  ///
  /// In en, this message translates to:
  /// **'Estimated Price'**
  String get jobCardEstimatedPrice;

  /// No description provided for @jobCardTravelTime.
  ///
  /// In en, this message translates to:
  /// **'Travel Time'**
  String get jobCardTravelTime;

  /// No description provided for @jobCardLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get jobCardLocationOff;

  /// No description provided for @jobCardStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get jobCardStartTime;

  /// No description provided for @jobCardLastMessage.
  ///
  /// In en, this message translates to:
  /// **'Last Message'**
  String get jobCardLastMessage;

  /// No description provided for @jobCardJobsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} jobs'**
  String jobCardJobsCount(int count);

  /// No description provided for @threadAiAnswering.
  ///
  /// In en, this message translates to:
  /// **'AI is replying for you'**
  String get threadAiAnswering;

  /// No description provided for @invoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceNumber;

  /// No description provided for @invoiceFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get invoiceFrom;

  /// No description provided for @invoiceServiceRendered.
  ///
  /// In en, this message translates to:
  /// **'Service rendered'**
  String get invoiceServiceRendered;

  /// No description provided for @chatActionAppointmentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked'**
  String get chatActionAppointmentConfirmed;

  /// No description provided for @chatActionViewAppointment.
  ///
  /// In en, this message translates to:
  /// **'View appointment'**
  String get chatActionViewAppointment;

  /// No description provided for @chatActionProposedTime.
  ///
  /// In en, this message translates to:
  /// **'Proposed time'**
  String get chatActionProposedTime;

  /// No description provided for @chatActionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get chatActionAccept;

  /// No description provided for @chatActionPickAnother.
  ///
  /// In en, this message translates to:
  /// **'Pick another'**
  String get chatActionPickAnother;

  /// No description provided for @chatActionQuoteReady.
  ///
  /// In en, this message translates to:
  /// **'Estimate ready'**
  String get chatActionQuoteReady;

  /// No description provided for @chatActionViewQuote.
  ///
  /// In en, this message translates to:
  /// **'Review estimate'**
  String get chatActionViewQuote;

  /// No description provided for @chatActionPhotoRequested.
  ///
  /// In en, this message translates to:
  /// **'Photos needed'**
  String get chatActionPhotoRequested;

  /// No description provided for @chatActionAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get chatActionAddPhotos;

  /// No description provided for @chatActionPaymentReady.
  ///
  /// In en, this message translates to:
  /// **'Payment ready'**
  String get chatActionPaymentReady;

  /// No description provided for @chatActionPayNow.
  ///
  /// In en, this message translates to:
  /// **'View invoice'**
  String get chatActionPayNow;

  /// No description provided for @chatActionDecisionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Your input needed'**
  String get chatActionDecisionNeeded;

  /// No description provided for @threadFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get threadFilterArchived;

  /// No description provided for @threadArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get threadArchive;

  /// No description provided for @threadUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get threadUnarchive;

  /// No description provided for @threadArchived.
  ///
  /// In en, this message translates to:
  /// **'Conversation archived'**
  String get threadArchived;

  /// No description provided for @threadUnarchived.
  ///
  /// In en, this message translates to:
  /// **'Conversation restored'**
  String get threadUnarchived;

  /// No description provided for @gateSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get gateSignInTitle;

  /// No description provided for @gateSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Create a free account to use this feature and sync across devices.'**
  String get gateSignInBody;

  /// No description provided for @gateSignInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get gateSignInCta;

  /// No description provided for @gateTier1Title.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Pro'**
  String get gateTier1Title;

  /// No description provided for @gateTier1Body.
  ///
  /// In en, this message translates to:
  /// **'This is a Pro feature. Get the photo estimator, magic links and more.'**
  String get gateTier1Body;

  /// No description provided for @gateTier1Cta.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get gateTier1Cta;

  /// No description provided for @gateTier2Title.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Workforce'**
  String get gateTier2Title;

  /// No description provided for @gateTier2Body.
  ///
  /// In en, this message translates to:
  /// **'Your business line, auto-replies, and earnings tools come with Workforce (US only).'**
  String get gateTier2Body;

  /// No description provided for @gateTier2Cta.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Workforce'**
  String get gateTier2Cta;

  /// No description provided for @gateLockedBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get gateLockedBadge;

  /// No description provided for @viewingAsConsumer.
  ///
  /// In en, this message translates to:
  /// **'Viewing as a customer'**
  String get viewingAsConsumer;

  /// No description provided for @backToMyWork.
  ///
  /// In en, this message translates to:
  /// **'Back to my work'**
  String get backToMyWork;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get trackTitle;

  /// No description provided for @trackShareLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get trackShareLocation;

  /// No description provided for @trackStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get trackStopSharing;

  /// No description provided for @trackArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get trackArrived;

  /// No description provided for @trackEtaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{min} min away'**
  String trackEtaMinutes(int min);

  /// No description provided for @trackArrivingNow.
  ///
  /// In en, this message translates to:
  /// **'Arriving now'**
  String get trackArrivingNow;

  /// No description provided for @trackProOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Your pro is on the way'**
  String get trackProOnTheWay;

  /// No description provided for @trackWaitingForPro.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your pro to start sharing…'**
  String get trackWaitingForPro;

  /// No description provided for @trackNotSharingYet.
  ///
  /// In en, this message translates to:
  /// **'Your pro isn\'t sharing their location yet. It will appear here as soon as they do.'**
  String get trackNotSharingYet;

  /// No description provided for @trackGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get trackGoBack;

  /// No description provided for @trackLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to share your position.'**
  String get trackLocationDenied;

  /// No description provided for @trackEnRouteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Your pro is heading to you'**
  String get trackEnRouteCustomer;

  /// No description provided for @trackNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing your live location'**
  String get trackNotificationTitle;

  /// No description provided for @trackNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Your customer can see you on the way. Tap Arrived or Stop to end.'**
  String get trackNotificationText;

  /// No description provided for @trackNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Live trip sharing'**
  String get trackNotificationChannel;

  /// No description provided for @trackProSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing your live location'**
  String get trackProSharing;

  /// No description provided for @trackProStartHint.
  ///
  /// In en, this message translates to:
  /// **'Let your customer watch you arrive in real time.'**
  String get trackProStartHint;

  /// No description provided for @trackProSharingHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps sharing even if you lock your phone. Tap Arrived when you get there.'**
  String get trackProSharingHint;

  /// No description provided for @trackDestinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Heading to'**
  String get trackDestinationLabel;

  /// No description provided for @trackStartRoute.
  ///
  /// In en, this message translates to:
  /// **'Start route'**
  String get trackStartRoute;

  /// No description provided for @trackConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get trackConnecting;

  /// No description provided for @trackConnectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your location…'**
  String get trackConnectingLocation;

  /// No description provided for @trackInDistance.
  ///
  /// In en, this message translates to:
  /// **'In {distance}'**
  String trackInDistance(String distance);

  /// No description provided for @trackArriveAtDestination.
  ///
  /// In en, this message translates to:
  /// **'Arrive at your destination'**
  String get trackArriveAtDestination;

  /// No description provided for @trackOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Navigate in Google Maps'**
  String get trackOpenInMaps;

  /// No description provided for @trackClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get trackClose;

  /// No description provided for @paywallTier2Title.
  ///
  /// In en, this message translates to:
  /// **'Get your business line'**
  String get paywallTier2Title;

  /// No description provided for @paywallPerkBusinessLine.
  ///
  /// In en, this message translates to:
  /// **'A dedicated business number that texts customers for you'**
  String get paywallPerkBusinessLine;

  /// No description provided for @paywallPerkAutoReply.
  ///
  /// In en, this message translates to:
  /// **'Replies, books jobs and confirms on its own, 24/7'**
  String get paywallPerkAutoReply;

  /// No description provided for @paywallPerkEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings dashboard, invoicing, and payouts'**
  String get paywallPerkEarnings;

  /// No description provided for @paywallPerkReferrals.
  ///
  /// In en, this message translates to:
  /// **'Priority support for your business'**
  String get paywallPerkReferrals;

  /// No description provided for @paywallTier2UsOnly.
  ///
  /// In en, this message translates to:
  /// **'Workforce is available to US-based pros only.'**
  String get paywallTier2UsOnly;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// No description provided for @earningsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get earningsToday;

  /// No description provided for @earningsWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get earningsWeek;

  /// No description provided for @earningsMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get earningsMonth;

  /// No description provided for @earningsYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get earningsYear;

  /// No description provided for @earningsAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get earningsAllTime;

  /// No description provided for @earningsPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get earningsPaid;

  /// No description provided for @earningsOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get earningsOutstanding;

  /// No description provided for @earningsJobsPaid.
  ///
  /// In en, this message translates to:
  /// **'{count} paid invoices'**
  String earningsJobsPaid(int count);

  /// No description provided for @earningsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No earnings yet. Paid invoices show up here.'**
  String get earningsEmpty;

  /// No description provided for @earningsAvgInvoice.
  ///
  /// In en, this message translates to:
  /// **'Avg invoice'**
  String get earningsAvgInvoice;

  /// No description provided for @referralsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a pro'**
  String get referralsTitle;

  /// No description provided for @referralsBody.
  ///
  /// In en, this message translates to:
  /// **'Share your code and invite a pro you trust to Hometown Workforce.'**
  String get referralsBody;

  /// No description provided for @referralsReward.
  ///
  /// In en, this message translates to:
  /// **'They get {referredDays} days of Workforce free. You get {rewardDays} days free for each one who subscribes, up to {maxRewards}.'**
  String referralsReward(int referredDays, int rewardDays, int maxRewards);

  /// No description provided for @referralsProgress.
  ///
  /// In en, this message translates to:
  /// **'{successful} subscribed · {pending} pending'**
  String referralsProgress(int successful, int pending);

  /// No description provided for @referralsYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get referralsYourCode;

  /// No description provided for @referralsShare.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get referralsShare;

  /// No description provided for @referralsCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get referralsCopied;

  /// No description provided for @referralsScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to join'**
  String get referralsScanTitle;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navReferrals.
  ///
  /// In en, this message translates to:
  /// **'Invite a pro'**
  String get navReferrals;

  /// No description provided for @promoRedeemRow.
  ///
  /// In en, this message translates to:
  /// **'Redeem a code'**
  String get promoRedeemRow;

  /// No description provided for @promoRedeemTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem a promo code'**
  String get promoRedeemTitle;

  /// No description provided for @promoRedeemHint.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get promoRedeemHint;

  /// No description provided for @promoRedeemAction.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get promoRedeemAction;

  /// No description provided for @promoRedeemSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in first to redeem a code.'**
  String get promoRedeemSignInFirst;

  /// No description provided for @promoRedeemSuccess.
  ///
  /// In en, this message translates to:
  /// **'{days} free days of Workforce added!'**
  String promoRedeemSuccess(int days);

  /// No description provided for @feedbackRow.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackRow;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackTypeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackTypeBug;

  /// No description provided for @feedbackTypeSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get feedbackTypeSuggestion;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened or what you\'d like'**
  String get feedbackHint;

  /// No description provided for @feedbackAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach screenshot'**
  String get feedbackAttach;

  /// No description provided for @feedbackAttached.
  ///
  /// In en, this message translates to:
  /// **'Screenshot attached'**
  String get feedbackAttached;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get feedbackSend;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your feedback was sent.'**
  String get feedbackSent;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send your feedback. Please try again.'**
  String get feedbackFailed;

  /// No description provided for @leadTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum booking notice'**
  String get leadTimeLabel;

  /// No description provided for @leadTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'How far ahead customers must schedule'**
  String get leadTimeHelp;

  /// No description provided for @leadTimeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default (4 business days)'**
  String get leadTimeDefault;

  /// No description provided for @leadTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String leadTimeHours(int hours);

  /// No description provided for @leadTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String leadTimeDays(int days);

  /// No description provided for @leadTimeOneDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get leadTimeOneDay;

  /// No description provided for @magicLinkScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to upload photos'**
  String get magicLinkScan;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your work'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileBody.
  ///
  /// In en, this message translates to:
  /// **'This helps estimate jobs accurately. You can change it anytime.'**
  String get onboardingProfileBody;

  /// No description provided for @onboardingHourlyRate.
  ///
  /// In en, this message translates to:
  /// **'Your hourly rate'**
  String get onboardingHourlyRate;

  /// No description provided for @onboardingTrades.
  ///
  /// In en, this message translates to:
  /// **'What do you do?'**
  String get onboardingTrades;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @tradePainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get tradePainting;

  /// No description provided for @tradePlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get tradePlumbing;

  /// No description provided for @tradeElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get tradeElectrical;

  /// No description provided for @tradeLandscaping.
  ///
  /// In en, this message translates to:
  /// **'Landscaping'**
  String get tradeLandscaping;

  /// No description provided for @tradeHandyman.
  ///
  /// In en, this message translates to:
  /// **'Handyman'**
  String get tradeHandyman;

  /// No description provided for @tradeCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get tradeCleaning;

  /// No description provided for @tradeCarpentry.
  ///
  /// In en, this message translates to:
  /// **'Carpentry'**
  String get tradeCarpentry;

  /// No description provided for @tradeHvac.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get tradeHvac;

  /// No description provided for @tradeRoofing.
  ///
  /// In en, this message translates to:
  /// **'Roofing'**
  String get tradeRoofing;

  /// No description provided for @tradeFlooring.
  ///
  /// In en, this message translates to:
  /// **'Flooring'**
  String get tradeFlooring;

  /// No description provided for @notifSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifSettingsTitle;

  /// No description provided for @notifChannels.
  ///
  /// In en, this message translates to:
  /// **'What you\'re notified about'**
  String get notifChannels;

  /// No description provided for @notifQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifQuietHours;

  /// No description provided for @notifQuietHoursBody.
  ///
  /// In en, this message translates to:
  /// **'Hold notifications outside your hours and deliver them when your day starts. Nothing is lost. Job alarms and live job updates still come through.'**
  String get notifQuietHoursBody;

  /// No description provided for @notifQuietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get notifQuietFrom;

  /// No description provided for @notifQuietTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get notifQuietTo;

  /// No description provided for @notifQuietFollowsHours.
  ///
  /// In en, this message translates to:
  /// **'Follow my working hours'**
  String get notifQuietFollowsHours;

  /// No description provided for @notifQuietFollowsHoursBody.
  ///
  /// In en, this message translates to:
  /// **'From an hour after you finish to an hour before you start, from the hours you set in Availability.'**
  String get notifQuietFollowsHoursBody;

  /// No description provided for @notifChMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notifChMessages;

  /// No description provided for @notifChAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get notifChAppointments;

  /// No description provided for @notifChAlarms.
  ///
  /// In en, this message translates to:
  /// **'Pre-job alarms'**
  String get notifChAlarms;

  /// No description provided for @notifChAiActions.
  ///
  /// In en, this message translates to:
  /// **'Auto actions'**
  String get notifChAiActions;

  /// No description provided for @notifChSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get notifChSocial;

  /// No description provided for @notifChAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get notifChAccount;

  /// No description provided for @notifChDigest.
  ///
  /// In en, this message translates to:
  /// **'Weekly digest'**
  String get notifChDigest;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @socialTabPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get socialTabPortfolio;

  /// No description provided for @socialTabFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get socialTabFeed;

  /// No description provided for @socialTabLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get socialTabLeaderboard;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Local leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardBody.
  ///
  /// In en, this message translates to:
  /// **'Top pros in your area by completed jobs, response time, and rating.'**
  String get leaderboardBody;

  /// No description provided for @leaderboardYourRank.
  ///
  /// In en, this message translates to:
  /// **'Your standing'**
  String get leaderboardYourRank;

  /// No description provided for @leaderboardJobsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} jobs completed'**
  String leaderboardJobsDone(int count);

  /// No description provided for @leaderboardComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Rankings unlock as more pros join your area.'**
  String get leaderboardComingSoon;

  /// No description provided for @leaderboardThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get leaderboardThisMonth;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Your change was overwritten'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'Someone updated this from another device. Reapply your edit on top, or discard it.'**
  String get conflictBody;

  /// No description provided for @conflictReapply.
  ///
  /// In en, this message translates to:
  /// **'Reapply mine'**
  String get conflictReapply;

  /// No description provided for @conflictDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get conflictDiscard;

  /// No description provided for @conflictReapplied.
  ///
  /// In en, this message translates to:
  /// **'Your edit was reapplied'**
  String get conflictReapplied;

  /// No description provided for @settingsClearData.
  ///
  /// In en, this message translates to:
  /// **'Clear local data'**
  String get settingsClearData;

  /// No description provided for @settingsClearDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes all jobs, customers, messages, and other data stored on this device. Data synced to your account stays safe and re-downloads when you sign in. Continue?'**
  String get settingsClearDataConfirm;

  /// No description provided for @settingsClearDataDone.
  ///
  /// In en, this message translates to:
  /// **'Local data cleared'**
  String get settingsClearDataDone;

  /// No description provided for @settingsClearDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear local data. Please try again.'**
  String get settingsClearDataFailed;

  /// No description provided for @leaderboardStatThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get leaderboardStatThisMonth;

  /// No description provided for @leaderboardStatLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime jobs'**
  String get leaderboardStatLifetime;

  /// No description provided for @leaderboardStatRating.
  ///
  /// In en, this message translates to:
  /// **'Avg rating'**
  String get leaderboardStatRating;

  /// No description provided for @leaderboardStatResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get leaderboardStatResponse;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'The pocket toolkit for home-service pros'**
  String get splashTagline;

  /// No description provided for @invoicePdfTitle.
  ///
  /// In en, this message translates to:
  /// **'INVOICE'**
  String get invoicePdfTitle;

  /// No description provided for @invoicePdfBillTo.
  ///
  /// In en, this message translates to:
  /// **'BILL TO'**
  String get invoicePdfBillTo;

  /// No description provided for @invoicePdfIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get invoicePdfIssued;

  /// No description provided for @invoicePdfDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get invoicePdfDue;

  /// No description provided for @invoicePdfStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get invoicePdfStatus;

  /// No description provided for @invoicePdfSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get invoicePdfSubtotal;

  /// No description provided for @invoicePdfDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get invoicePdfDiscount;

  /// No description provided for @invoicePdfTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get invoicePdfTax;

  /// No description provided for @invoicePdfTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoicePdfTotal;

  /// No description provided for @invoicePdfNotes.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get invoicePdfNotes;

  /// No description provided for @invoicePdfFooterThankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business · {business}'**
  String invoicePdfFooterThankYou(String business);

  /// No description provided for @estimatePdfTitle.
  ///
  /// In en, this message translates to:
  /// **'ESTIMATE'**
  String get estimatePdfTitle;

  /// No description provided for @estimatePdfPreparedFor.
  ///
  /// In en, this message translates to:
  /// **'PREPARED FOR'**
  String get estimatePdfPreparedFor;

  /// No description provided for @estimatePdfIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get estimatePdfIssued;

  /// No description provided for @estimatePdfStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get estimatePdfStatus;

  /// No description provided for @estimatePdfScopeOfWork.
  ///
  /// In en, this message translates to:
  /// **'SCOPE OF WORK'**
  String get estimatePdfScopeOfWork;

  /// No description provided for @estimatePdfMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials & supplies'**
  String get estimatePdfMaterials;

  /// No description provided for @estimatePdfLabor.
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get estimatePdfLabor;

  /// No description provided for @estimatePdfEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get estimatePdfEstimatedTotal;

  /// No description provided for @estimatePdfDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate. Final pricing may vary with scope and site conditions. Materials, labor, and a standard service fee are included in the total above.'**
  String get estimatePdfDisclaimer;

  /// No description provided for @estimatePdfFooterPreparedBy.
  ///
  /// In en, this message translates to:
  /// **'Prepared by {business} · Hometown Workforce'**
  String estimatePdfFooterPreparedBy(String business);

  /// No description provided for @ratePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Hometown Workforce?'**
  String get ratePromptTitle;

  /// No description provided for @ratePromptBody.
  ///
  /// In en, this message translates to:
  /// **'A quick rating helps more pros find the app.'**
  String get ratePromptBody;

  /// No description provided for @ratePromptRate.
  ///
  /// In en, this message translates to:
  /// **'Rate it'**
  String get ratePromptRate;

  /// No description provided for @ratePromptNever.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get ratePromptNever;

  /// No description provided for @ratePromptLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get ratePromptLater;

  /// No description provided for @notifNudgeText.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so you could miss new texts and jobs.'**
  String get notifNudgeText;

  /// No description provided for @notifNudgeEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get notifNudgeEnable;

  /// No description provided for @threadFilterNoAppt.
  ///
  /// In en, this message translates to:
  /// **'Pending jobs'**
  String get threadFilterNoAppt;

  /// No description provided for @threadFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get threadFilterCompleted;

  /// No description provided for @threadFilterSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get threadFilterSms;

  /// No description provided for @threadFilterPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get threadFilterPinned;

  /// No description provided for @threadSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get threadSortName;

  /// No description provided for @threadSortFirstAppt.
  ///
  /// In en, this message translates to:
  /// **'First appointment'**
  String get threadSortFirstAppt;

  /// No description provided for @threadSortLastAppt.
  ///
  /// In en, this message translates to:
  /// **'Last appointment'**
  String get threadSortLastAppt;

  /// No description provided for @threadSortAsc.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get threadSortAsc;

  /// No description provided for @threadSortDesc.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get threadSortDesc;

  /// No description provided for @blockedProLabel.
  ///
  /// In en, this message translates to:
  /// **'Pro #{id}'**
  String blockedProLabel(String id);

  /// No description provided for @estimateDeleted.
  ///
  /// In en, this message translates to:
  /// **'Estimate deleted'**
  String get estimateDeleted;

  /// No description provided for @menuSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Write to us: support@wfskills.com'**
  String get menuSupportEmail;

  /// No description provided for @selfBookHint.
  ///
  /// In en, this message translates to:
  /// **'Text this number from your own phone to book jobs. The assistant knows it\'s you.'**
  String get selfBookHint;

  /// No description provided for @messengerSelfBook.
  ///
  /// In en, this message translates to:
  /// **'Book my own job by text'**
  String get messengerSelfBook;

  /// No description provided for @selfBookDraft.
  ///
  /// In en, this message translates to:
  /// **'Book [service] for [client name] on [day] at [time], \$[price]'**
  String get selfBookDraft;

  /// No description provided for @phoneSelfBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book your own jobs by text'**
  String get phoneSelfBookTitle;

  /// No description provided for @phoneSelfBookBody.
  ///
  /// In en, this message translates to:
  /// **'Text your business line from your personal phone and the assistant recognizes you: no customer questions, no minimum notice, straight onto your schedule. Try: \"Book a gutter cleaning for Anna Perez on Friday at 9am, \$150\".'**
  String get phoneSelfBookBody;

  /// No description provided for @navAgenda.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navAgenda;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @scheduleSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search jobs, address, notes'**
  String get scheduleSearchHint;

  /// No description provided for @scheduleFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get scheduleFilterAll;

  /// No description provided for @scheduleOverlapBadge.
  ///
  /// In en, this message translates to:
  /// **'Overlaps'**
  String get scheduleOverlapBadge;

  /// No description provided for @scheduleOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job overlaps another} other{{count} jobs overlap}}'**
  String scheduleOverlapWarning(int count);

  /// No description provided for @scheduleEndsAt.
  ///
  /// In en, this message translates to:
  /// **'ends {time}'**
  String scheduleEndsAt(String time);

  /// No description provided for @jobDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get jobDuration;

  /// No description provided for @jobDuration1h.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get jobDuration1h;

  /// No description provided for @jobDuration2h.
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get jobDuration2h;

  /// No description provided for @jobDurationHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Half day'**
  String get jobDurationHalfDay;

  /// No description provided for @jobDurationFullDay.
  ///
  /// In en, this message translates to:
  /// **'Full day'**
  String get jobDurationFullDay;

  /// No description provided for @jobDurationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get jobDurationCustom;

  /// No description provided for @scheduleOverlapView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get scheduleOverlapView;

  /// No description provided for @scheduleOverlapShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get scheduleOverlapShowAll;

  /// No description provided for @clientSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer & jobs'**
  String get clientSheetTitle;

  /// No description provided for @clientSheetViewCustomer.
  ///
  /// In en, this message translates to:
  /// **'View customer'**
  String get clientSheetViewCustomer;

  /// No description provided for @clientSheetNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number on this conversation'**
  String get clientSheetNoPhone;

  /// No description provided for @clientSheetNoJobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs on this conversation yet'**
  String get clientSheetNoJobs;

  /// No description provided for @clientSheetNoTime.
  ///
  /// In en, this message translates to:
  /// **'No time set'**
  String get clientSheetNoTime;

  /// No description provided for @clientSheetNotSynced.
  ///
  /// In en, this message translates to:
  /// **'This job hasn\'t reached this phone yet. It becomes editable here once it syncs.'**
  String get clientSheetNotSynced;

  /// No description provided for @customerViewTitle.
  ///
  /// In en, this message translates to:
  /// **'What the customer sees'**
  String get customerViewTitle;

  /// No description provided for @customerViewLaborOnly.
  ///
  /// In en, this message translates to:
  /// **'They buy the materials'**
  String get customerViewLaborOnly;

  /// No description provided for @customerViewWithMaterials.
  ///
  /// In en, this message translates to:
  /// **'We pick up the materials'**
  String get customerViewWithMaterials;

  /// No description provided for @customerViewPickupNote.
  ///
  /// In en, this message translates to:
  /// **'The difference is the materials plus {pct}% for the trip.'**
  String customerViewPickupNote(int pct);

  /// No description provided for @howToGuideButton.
  ///
  /// In en, this message translates to:
  /// **'How To Guide'**
  String get howToGuideButton;

  /// No description provided for @howToGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How this job gets done'**
  String get howToGuideTitle;

  /// No description provided for @howToGuideEmpty.
  ///
  /// In en, this message translates to:
  /// **'Fill in the job, then tap How To Guide.'**
  String get howToGuideEmpty;

  /// No description provided for @howToGuideBreakdown.
  ///
  /// In en, this message translates to:
  /// **'How the price was worked out'**
  String get howToGuideBreakdown;

  /// No description provided for @howToGuidePriceApplied.
  ///
  /// In en, this message translates to:
  /// **'Estimate updated'**
  String get howToGuidePriceApplied;

  /// No description provided for @howToGuideNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Add a bit more detail and try again.'**
  String get howToGuideNeedMore;

  /// No description provided for @howToGuideFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t write the guide. Try again in a moment.'**
  String get howToGuideFailed;

  /// No description provided for @addOnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get addOnsTitle;

  /// No description provided for @addOnsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on what your business needs.'**
  String get addOnsSubtitle;

  /// No description provided for @addOnsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No add-ons are available yet.'**
  String get addOnsEmpty;

  /// No description provided for @addOnsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the add-ons. Pull to try again.'**
  String get addOnsLoadFailed;

  /// No description provided for @addOnsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get addOnsFree;

  /// No description provided for @addOnsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} a month'**
  String addOnsPerMonth(String price);

  /// No description provided for @addOnsCreditsIncluded.
  ///
  /// In en, this message translates to:
  /// **'{credits} credits a month included'**
  String addOnsCreditsIncluded(String credits);

  /// No description provided for @addOnsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get addOnsTurnOn;

  /// No description provided for @addOnsTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get addOnsTurnOff;

  /// No description provided for @addOnsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get addOnsOn;

  /// No description provided for @addOnsSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get addOnsSubscribe;

  /// No description provided for @addOnsIncludedInPlan.
  ///
  /// In en, this message translates to:
  /// **'Included in your plan'**
  String get addOnsIncludedInPlan;

  /// No description provided for @addOnsEveryAccount.
  ///
  /// In en, this message translates to:
  /// **'Every account'**
  String get addOnsEveryAccount;

  /// No description provided for @addOnsPartOfPro.
  ///
  /// In en, this message translates to:
  /// **'Part of Pro'**
  String get addOnsPartOfPro;

  /// No description provided for @addOnsPartOfWorkforce.
  ///
  /// In en, this message translates to:
  /// **'Part of Workforce'**
  String get addOnsPartOfWorkforce;

  /// No description provided for @addOnsSeePlans.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get addOnsSeePlans;

  /// No description provided for @addOnsTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'{name} is on.'**
  String addOnsTurnedOn(String name);

  /// No description provided for @addOnsTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'{name} is off.'**
  String addOnsTurnedOff(String name);

  /// No description provided for @addOnsActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again in a moment.'**
  String get addOnsActionFailed;

  /// No description provided for @addOnsNeedsSubscription.
  ///
  /// In en, this message translates to:
  /// **'{name} needs a subscription. You can subscribe on the web.'**
  String addOnsNeedsSubscription(String name);

  /// No description provided for @settingsAddOns.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get settingsAddOns;

  /// No description provided for @forcedUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Hometown'**
  String get forcedUpdateTitle;

  /// No description provided for @forcedUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'This version of the app no longer works. Update it to keep going.'**
  String get forcedUpdateBody;

  /// No description provided for @forcedUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get forcedUpdateAction;

  /// No description provided for @assistantUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The assistant is off'**
  String get assistantUnavailableTitle;

  /// No description provided for @assistantUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This install has no assistant. You can still do this by hand.'**
  String get assistantUnavailableBody;

  /// No description provided for @featureLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not included in your plan'**
  String get featureLockedTitle;

  /// No description provided for @featureLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Open the Add-ons to see what turns this on.'**
  String get featureLockedBody;

  /// No description provided for @featureLockedAction.
  ///
  /// In en, this message translates to:
  /// **'See add-ons'**
  String get featureLockedAction;

  /// No description provided for @referJobCommission.
  ///
  /// In en, this message translates to:
  /// **'Your commission'**
  String get referJobCommission;

  /// No description provided for @referJobCommissionValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the job'**
  String referJobCommissionValue(String percent);

  /// No description provided for @referJobCommissionHint.
  ///
  /// In en, this message translates to:
  /// **'The pro who takes the job pays you this once their invoice is paid.'**
  String get referJobCommissionHint;

  /// No description provided for @referralInboxCommission.
  ///
  /// In en, this message translates to:
  /// **'Asks {percent}% of what you\'re paid'**
  String referralInboxCommission(String percent);

  /// No description provided for @referralInboxNoCommission.
  ///
  /// In en, this message translates to:
  /// **'No commission'**
  String get referralInboxNoCommission;

  /// No description provided for @settlementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Referral payments'**
  String get settlementsTitle;

  /// No description provided for @settlementsYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String settlementsYouOwe(String amount);

  /// No description provided for @settlementsOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'You\'re owed {amount}'**
  String settlementsOwedToYou(String amount);

  /// No description provided for @settlementsDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String settlementsDue(String date);

  /// No description provided for @settlementsSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled {date}'**
  String settlementsSettled(String date);

  /// No description provided for @settlementsPay.
  ///
  /// In en, this message translates to:
  /// **'Pay in the portal'**
  String get settlementsPay;

  /// No description provided for @settlementsOpenPortal.
  ///
  /// In en, this message translates to:
  /// **'Open in the portal'**
  String get settlementsOpenPortal;

  /// No description provided for @settingsProposeService.
  ///
  /// In en, this message translates to:
  /// **'Propose a service'**
  String get settingsProposeService;

  /// No description provided for @settingsProposeServiceHint.
  ///
  /// In en, this message translates to:
  /// **'A service we don\'t price yet'**
  String get settingsProposeServiceHint;

  /// No description provided for @settingsApiKey.
  ///
  /// In en, this message translates to:
  /// **'Personal API key'**
  String get settingsApiKey;

  /// No description provided for @settingsApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Create and revoke it in the portal'**
  String get settingsApiKeyHint;

  /// No description provided for @proposeServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Propose a service'**
  String get proposeServiceTitle;

  /// No description provided for @proposeServiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us a service you offer that we don\'t price yet. We set its price for your area and email you when it\'s live.'**
  String get proposeServiceIntro;

  /// No description provided for @proposeServiceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the form. Check your connection and try again.'**
  String get proposeServiceLoadFailed;

  /// No description provided for @proposeServiceName.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get proposeServiceName;

  /// No description provided for @proposeServiceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Gutter guard install'**
  String get proposeServiceNameHint;

  /// No description provided for @proposeServiceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name the service.'**
  String get proposeServiceNameRequired;

  /// No description provided for @proposeServiceTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get proposeServiceTrade;

  /// No description provided for @proposeServiceTradeRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the trade it belongs to.'**
  String get proposeServiceTradeRequired;

  /// No description provided for @proposeServiceUnit.
  ///
  /// In en, this message translates to:
  /// **'Priced by'**
  String get proposeServiceUnit;

  /// No description provided for @proposeServiceUnitJob.
  ///
  /// In en, this message translates to:
  /// **'The job'**
  String get proposeServiceUnitJob;

  /// No description provided for @proposeServiceUnitHour.
  ///
  /// In en, this message translates to:
  /// **'The hour'**
  String get proposeServiceUnitHour;

  /// No description provided for @proposeServiceUnitEach.
  ///
  /// In en, this message translates to:
  /// **'Each one'**
  String get proposeServiceUnitEach;

  /// No description provided for @proposeServiceUnitRoom.
  ///
  /// In en, this message translates to:
  /// **'The room'**
  String get proposeServiceUnitRoom;

  /// No description provided for @proposeServiceUnitSqFt.
  ///
  /// In en, this message translates to:
  /// **'Square foot'**
  String get proposeServiceUnitSqFt;

  /// No description provided for @proposeServiceUnitLinearFoot.
  ///
  /// In en, this message translates to:
  /// **'Linear foot'**
  String get proposeServiceUnitLinearFoot;

  /// No description provided for @proposeServiceRegions.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get proposeServiceRegions;

  /// No description provided for @proposeServiceRegionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one place.'**
  String get proposeServiceRegionsRequired;

  /// No description provided for @proposeServiceSend.
  ///
  /// In en, this message translates to:
  /// **'Send proposal'**
  String get proposeServiceSend;

  /// No description provided for @proposeServiceSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. We\'ll email you when it\'s priced.'**
  String get proposeServiceSent;

  /// No description provided for @proposeServiceMine.
  ///
  /// In en, this message translates to:
  /// **'Your proposals'**
  String get proposeServiceMine;

  /// No description provided for @proposeServicePending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get proposeServicePending;

  /// No description provided for @proposeServiceApproved.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get proposeServiceApproved;

  /// No description provided for @proposeServiceDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get proposeServiceDeclined;

  /// No description provided for @estimateEditLabor.
  ///
  /// In en, this message translates to:
  /// **'Edit labor'**
  String get estimateEditLabor;

  /// No description provided for @estimateEditMarkup.
  ///
  /// In en, this message translates to:
  /// **'Edit markup'**
  String get estimateEditMarkup;

  /// No description provided for @estimateLaborAmount.
  ///
  /// In en, this message translates to:
  /// **'Labor total'**
  String get estimateLaborAmount;

  /// No description provided for @estimateMarkupOnMaterials.
  ///
  /// In en, this message translates to:
  /// **'Markup on materials'**
  String get estimateMarkupOnMaterials;

  /// No description provided for @estimateMarketRange.
  ///
  /// In en, this message translates to:
  /// **'Market range {range}'**
  String estimateMarketRange(String range);

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @qaHowTo.
  ///
  /// In en, this message translates to:
  /// **'How To'**
  String get qaHowTo;

  /// No description provided for @homeHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold any tool to arrange your home'**
  String get homeHoldHint;

  /// No description provided for @homeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrange your home'**
  String get homeEditTitle;

  /// No description provided for @homeEditHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order. New job and the store always stay.'**
  String get homeEditHint;

  /// No description provided for @homeEditAddBack.
  ///
  /// In en, this message translates to:
  /// **'Add back'**
  String get homeEditAddBack;

  /// No description provided for @homeEditRemove.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off the home'**
  String homeEditRemove(String name);

  /// No description provided for @homeEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Your home is saved'**
  String get homeEditSaved;

  /// No description provided for @homeEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your home. Check your connection and try again.'**
  String get homeEditFailed;

  /// No description provided for @gateAddOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Get it in the store'**
  String get gateAddOnTitle;

  /// No description provided for @gateAddOnBody.
  ///
  /// In en, this message translates to:
  /// **'Buy this tool once and keep it, or get it with a plan.'**
  String get gateAddOnBody;

  /// No description provided for @gateAddOnCta.
  ///
  /// In en, this message translates to:
  /// **'Open the store'**
  String get gateAddOnCta;

  /// No description provided for @addOnsOnce.
  ///
  /// In en, this message translates to:
  /// **'{price} once'**
  String addOnsOnce(String price);

  /// No description provided for @addOnsAiPerMonth.
  ///
  /// In en, this message translates to:
  /// **'AI {price} a month'**
  String addOnsAiPerMonth(String price);

  /// No description provided for @addOnsBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String addOnsBuy(String price);

  /// No description provided for @addOnsAddAi.
  ///
  /// In en, this message translates to:
  /// **'Add the AI'**
  String get addOnsAddAi;

  /// No description provided for @addOnsAiOn.
  ///
  /// In en, this message translates to:
  /// **'AI on'**
  String get addOnsAiOn;

  /// No description provided for @addOnsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get addOnsComingSoon;

  /// No description provided for @addOnsOwned.
  ///
  /// In en, this message translates to:
  /// **'Paid once, yours to keep'**
  String get addOnsOwned;

  /// No description provided for @addOnsCheckoutHint.
  ///
  /// In en, this message translates to:
  /// **'You pay on the Hometown website. Come back here when you\'re done.'**
  String get addOnsCheckoutHint;

  /// No description provided for @textsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open texts'**
  String get textsOpen;

  /// No description provided for @textsPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Which conversation is it?'**
  String get textsPickTitle;

  /// No description provided for @textsPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the conversation once and this button opens it from now on.'**
  String get textsPickHint;

  /// No description provided for @textsPickHintFor.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t match {name}\'s number to a conversation. Pick it once and this button opens it from now on.'**
  String textsPickHintFor(String name);

  /// No description provided for @textsPickLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely'**
  String get textsPickLikely;

  /// No description provided for @textsPickAll.
  ///
  /// In en, this message translates to:
  /// **'All texts'**
  String get textsPickAll;

  /// No description provided for @textsPickNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new text'**
  String get textsPickNew;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
