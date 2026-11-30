// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hometown Workforce';

  @override
  String get threadAcceptTimeGeneric => 'Yes, that works.';

  @override
  String threadAcceptTimeAt(String time) {
    return 'Yes, $time works for me.';
  }

  @override
  String get invoicePdfColDescription => 'Description';

  @override
  String get invoicePdfColQty => 'Qty';

  @override
  String get invoicePdfColUnit => 'Unit';

  @override
  String get invoicePdfColAmount => 'Amount';

  @override
  String discoverBookPrompt(String service) {
    return 'I want to book: $service';
  }

  @override
  String contractorBookPrompt(String name) {
    return 'I want to book $name for a service';
  }

  @override
  String searchSeedHelpWith(String category) {
    return 'I need help with $category';
  }

  @override
  String get navToday => 'Today';

  @override
  String get navMessages => 'Messages';

  @override
  String get navSocial => 'Social';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navProjects => 'Projects';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get calendarPersonalEvent => 'Personal';

  @override
  String get calendarPersonalTitle => 'Personal appointment';

  @override
  String get calendarPersonalHint => 'Dentist, kid\'s game, lunch...';

  @override
  String get calendarAddPersonal => 'Add to calendar';

  @override
  String get calendarBlockTimeOff => 'Block this time off';

  @override
  String get calendarPersonalAdded => 'Added to your calendar';

  @override
  String get calendarPersonalRemoved => 'Removed';

  @override
  String get calendarLegendActive => 'Booked';

  @override
  String get calendarLegendDone => 'Done';

  @override
  String get calendarLegendPersonal => 'Personal';

  @override
  String get calendarLegendUnavailable => 'Unavailable';

  @override
  String get prospectsTitle => 'Find contractors';

  @override
  String get prospectsFind => 'Search';

  @override
  String get prospectsMyList => 'My list';

  @override
  String get prospectsTrade => 'Trade';

  @override
  String get prospectsTradeHint => 'Roofer, plumber...';

  @override
  String get prospectsWhere => 'City or ZIP';

  @override
  String get prospectsWhereHint => '39501';

  @override
  String get prospectsSearch => 'Search';

  @override
  String get prospectsIntroTitle => 'Find pros near you';

  @override
  String get prospectsIntroBody =>
      'Search a trade and a place to see local businesses, then work the list: who you called, who said yes, who said no.';

  @override
  String get prospectsNoResults => 'Nothing found there';

  @override
  String get prospectsNoResultsBody =>
      'Try a different trade or a nearby city.';

  @override
  String get prospectsAll => 'All';

  @override
  String get prospectsEmptyTitle => 'Your list is empty';

  @override
  String get prospectsEmptyBody =>
      'Save businesses from a search and they show up here.';

  @override
  String get prospectSaved => 'Added to your list';

  @override
  String get prospectOnList => 'On your list';

  @override
  String get prospectAddToList => 'Add';

  @override
  String get prospectAddNote => 'Add a note';

  @override
  String get prospectNoteLabel => 'Note';

  @override
  String get prospectNoteHint => 'Left a voicemail, call back Tuesday...';

  @override
  String get prospectWebsite => 'Website';

  @override
  String get prospectAlreadyKnown => 'Already a contact';

  @override
  String get prospectStatusToContact => 'To contact';

  @override
  String get prospectStatusContacted => 'Contacted';

  @override
  String get prospectStatusYes => 'Said yes';

  @override
  String get prospectStatusNo => 'Said no';

  @override
  String get commonSave => 'Save';

  @override
  String get commonShow => 'Show';

  @override
  String get commonHide => 'Hide';

  @override
  String get fieldRequired => 'Required';

  @override
  String get fieldInvalidEmail => 'Enter a valid email';

  @override
  String get fieldInvalidPhone => 'Enter a valid phone number';

  @override
  String get fieldMustBePositive => 'Enter an amount greater than 0';

  @override
  String get fieldPriceRange => 'High must be more than low';

  @override
  String get fieldTooShort => 'Too short';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSkip => 'Skip for now';

  @override
  String get commonClose => 'Close';

  @override
  String get notifPermissionOffBanner =>
      'Notifications are off. You won\'t hear about new jobs or replies.';

  @override
  String get notifPermissionOffAction => 'Turn on';

  @override
  String get offlineBanner => 'Offline. Changes will sync when you reconnect.';

  @override
  String get syncQueued => 'Queued. Will send when you reconnect.';

  @override
  String get syncSynced => 'All changes saved';

  @override
  String get syncSheetTitlePending => 'Saving your changes';

  @override
  String get syncSheetBodySynced =>
      'Everything is backed up to the cloud. You can work offline, and changes sync on their own when you\'re back online.';

  @override
  String syncSheetBodyPending(int count) {
    return 'You have $count change(s) waiting to upload. They\'ll sync automatically, or you can sync now.';
  }

  @override
  String get syncSheetSyncNow => 'Sync now';

  @override
  String get syncSheetTitleFailed => 'Some changes need attention';

  @override
  String syncSheetBodyFailed(int count) {
    return '$count change(s) couldn\'t reach the cloud. They\'re kept on this phone. Retry to send them again.';
  }

  @override
  String get syncSheetRetryFailed => 'Retry failed changes';

  @override
  String syncFailed(int count) {
    return '$count failed';
  }

  @override
  String syncPending(int count) {
    return '$count pending';
  }

  @override
  String get onboardingTitle => 'The pocket toolkit for home services.';

  @override
  String get onboardingSubtitle =>
      'Quote with a photo. Manage clients offline. Get more jobs.';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get availabilityTitle => 'Availability';

  @override
  String get availabilitySubtitle =>
      'Set the days and hours you work. Customers can only book inside these.';

  @override
  String get availabilityWorkDays => 'Work days';

  @override
  String get availabilityHours => 'Work hours';

  @override
  String get availabilityAddHours => 'Add hours';

  @override
  String get availabilityVacation => 'Days off';

  @override
  String get availabilityAddVacation => 'Add a day off';

  @override
  String get availabilityNoVacation => 'No days off scheduled';

  @override
  String get availabilitySaved => 'Availability saved';

  @override
  String get availabilityOutsideHours => 'Off hours';

  @override
  String get availabilityWeekly => 'Weekly hours';

  @override
  String get availabilityWeeklyHint =>
      'Tap a day to set its hours. Each day can be different.';

  @override
  String get availabilityDayOff => 'Off';

  @override
  String get availabilityAddRange => 'Add a time range';

  @override
  String get availabilityTimeOff => 'Time off';

  @override
  String get availabilityTimeOffHint =>
      'Block specific dates or hours without taking the whole day off.';

  @override
  String get availabilityAddTimeOff => 'Block time off';

  @override
  String get availabilityAllDay => 'All day';

  @override
  String get availabilityNoTimeOff => 'No time blocked off';

  @override
  String get availabilityCopyToAll => 'Copy to all work days';

  @override
  String get availabilityVacationHint =>
      'Block whole days off, like a trip from one date to another.';

  @override
  String get availabilityAddVacationRange => 'Add days off';

  @override
  String availabilityVacationRange(Object from, Object to) {
    return '$from – $to';
  }

  @override
  String availabilityHoursSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count time ranges',
      one: '1 time range',
      zero: 'Off',
    );
    return '$_temp0';
  }

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarDay => 'Day';

  @override
  String get availabilityFrom => 'From';

  @override
  String get availabilityTo => 'To';

  @override
  String get availabilitySetupTitle => 'Set your availability';

  @override
  String get availabilitySetupBody =>
      'Tell customers when you work so bookings land at the right times.';

  @override
  String get availabilitySetupCta => 'Set it up';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get onboardingAddTrade => 'Add another trade';

  @override
  String get onboardingTradeHint => 'e.g. Pressure washing';

  @override
  String get commonAdd => 'Add';

  @override
  String get tourSeeFeatures => 'See what it does';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Let\'s go';

  @override
  String get tourPhotoTitle => 'Estimate from a photo';

  @override
  String get tourPhotoBody =>
      'Snap a job, get a labor estimate and a priced material list in seconds.';

  @override
  String get tourSmsTitle => 'Texts customers for you';

  @override
  String get tourSmsBody =>
      'Your business line replies to customers automatically, books jobs, and keeps every conversation in one inbox.';

  @override
  String get tourMaterialsTitle => 'Live material pricing';

  @override
  String get tourMaterialsBody =>
      'Real prices from local suppliers, added to your quote with your markup applied.';

  @override
  String get tourScheduleTitle => 'Your week, organized';

  @override
  String get tourScheduleBody =>
      'A smart calendar that fills itself, with reminders and on-my-way alerts.';

  @override
  String get tourProMessengerTitle =>
      'It\'s a messenger that runs your business';

  @override
  String get tourProMessengerBody =>
      'It looks like the texting app you already use, but every conversation becomes an organized job and customer. Your whole book of business in one familiar inbox, with no data entry.';

  @override
  String get tourProScheduleTitle => 'Your hours, your rate';

  @override
  String get tourProScheduleBody =>
      'Set the days you work and what you charge once. After that, jobs book themselves inside your rules and never outside them.';

  @override
  String get tourProTextToJobTitle => 'A text becomes a priced job';

  @override
  String get tourProTextToJobBody =>
      'Paste a customer\'s message and it fills in the service, name, address, phone and date. Then it suggests a fair price and can build a full quote with materials. The job lands on your calendar while you\'re still on the ladder.';

  @override
  String get tourProBusinessLineTitle => 'Your own business line';

  @override
  String get tourProBusinessLineBody =>
      'Get a real phone number customers can text. It answers like you, follows up and books the job, even while you work. Jump in anytime and it steps aside.';

  @override
  String get tourProEstimateTitle => 'Photo to quote, quote to invoice';

  @override
  String get tourProEstimateBody =>
      'Snap the job for an organized material list with live store prices, labor and a fair AI price. The customer sees one clean total; turn the quote into an invoice in a tap. Jobs, quotes, invoices and customers all stay linked.';

  @override
  String get tourProReferTitle => 'Pass jobs to a nearby pro';

  @override
  String get tourProReferBody =>
      'Can\'t take a job? Hand it to a trusted pro in your area with one tap. You\'re part of a local crew that has each other\'s back, not going it alone.';

  @override
  String get tourConsumerEstimateTitle => 'Snap it, get a price';

  @override
  String get tourConsumerEstimateBody =>
      'Send a photo or a few words about what you need and get a fair estimate back, plus times you can actually pick from. No phone tag, no waiting on callbacks.';

  @override
  String get tourConsumerBrowseTitle => 'See it done, book it';

  @override
  String get tourConsumerBrowseBody =>
      'Browse real before-and-after work from pros near you, point at one and say \'this is what I want\', and book it in a single tap.';

  @override
  String get referJobAction => 'Refer this job';

  @override
  String get referJobSearchHint => 'Search any pro on Hometown by name';

  @override
  String get referJobSearchNone => 'No pro by that name yet.';

  @override
  String get referJobFavorite => 'Add to favorites';

  @override
  String get referJobUnfavorite => 'Remove from favorites';

  @override
  String get referJobTitle => 'Refer to a nearby pro';

  @override
  String get referJobSubtitle =>
      'Can\'t take it? Hand it to a trusted pro in your area.';

  @override
  String get referJobButton => 'Refer job';

  @override
  String get referJobEmpty => 'No pros signed up near you yet.';

  @override
  String get referToStaff => 'Have the Hometown team find someone';

  @override
  String get referToStaffDone =>
      'Sent. The team will find someone and get back to you.';

  @override
  String referJobDone(String name) {
    return 'Referred to $name.';
  }

  @override
  String referJobRating(String rating) {
    return '$rating★';
  }

  @override
  String get discoverTitle => 'Before & after';

  @override
  String get discoverSubtitle =>
      'Real work from pros near you and across the country.';

  @override
  String get discoverAllCategories => 'All categories';

  @override
  String get discoverScopeNational => 'Nationwide';

  @override
  String get discoverScopeLocal => 'Near me';

  @override
  String get discoverBefore => 'Before';

  @override
  String get discoverAfter => 'After';

  @override
  String get discoverBookNow => 'Book now';

  @override
  String get discoverEmpty =>
      'No before & after work here yet. Try another category or switch to nationwide.';

  @override
  String get discoverBookingStarted => 'Booking started. Pick a time in chat.';

  @override
  String get discoverDragToCompare => 'Drag to compare';

  @override
  String get discoverGallery => 'Gallery';

  @override
  String get discoverViewPro => 'View pro';

  @override
  String discoverPhotoCount(int index, int total) {
    return '$index of $total';
  }

  @override
  String discoverByPro(String name) {
    return 'by $name';
  }

  @override
  String get onboardingAvailabilityTitle => 'Set your availability';

  @override
  String get onboardingAvailabilityBody =>
      'Tell customers when you work so bookings land at the right times. You can change this anytime.';

  @override
  String get onboardingAvailabilitySet => 'Set my hours';

  @override
  String get onboardingAvailabilityDone => 'Hours saved';

  @override
  String get onboardingSkipForNow => 'Skip for now';

  @override
  String get onboardingHaveAccount => 'I already have an account';

  @override
  String get onboardingRoleQuestion => 'What brings you here?';

  @override
  String get onboardingRoleContractor => 'I work in home services';

  @override
  String get onboardingRoleContractorSub =>
      'Plumbing, cleaning, lawn care, and more';

  @override
  String get onboardingRoleConsumer => 'I want to hire someone';

  @override
  String get onboardingRoleConsumerSub => 'Find a verified pro near you';

  @override
  String get onboardingSwitchLater => 'You can switch later.';

  @override
  String get onboardingHourlyTitle => 'What do you charge?';

  @override
  String get onboardingHourlySub =>
      'This powers labor cost in your estimates. Change it any time.';

  @override
  String get onboardingHourlyPerHour => 'per hour';

  @override
  String get onboardingFinishTitle => 'You\'re set up.';

  @override
  String get onboardingFinishSub =>
      'Everything saves on this phone. Sign in any time to sync across devices.';

  @override
  String get onboardingOpenApp => 'Open the app';

  @override
  String get onboardingValuePhoto => 'Quote with a photo in seconds';

  @override
  String get onboardingValueOffline => 'Works offline, no account needed';

  @override
  String get onboardingValueScheduling =>
      'Smart scheduling that fills your calendar';

  @override
  String dashGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashHelloThere => 'Hello there';

  @override
  String get dashQuickActions => 'Quick actions';

  @override
  String get dashSendText => 'Send a text';

  @override
  String get qaSendText => 'Send text';

  @override
  String get welcomeActionsTitle => 'Let\'s finish setting up';

  @override
  String get welcomeActionsSubtitle =>
      'A couple quick things so customers can find and book you.';

  @override
  String get welcomeActionsDoNow => 'Do it now';

  @override
  String get welcomeActionsRemindLater => 'Remind me later';

  @override
  String get welcomeActionsNotNow => 'Not now';

  @override
  String get pendingVerificationTitle => 'Get approved';

  @override
  String get pendingVerificationBody =>
      'Verify your account so customers can hire you and pros can send you work.';

  @override
  String get pendingProfileTitle => 'Finish your profile';

  @override
  String get pendingProfileBody =>
      'Add the missing details so your profile is public and you can get paid.';

  @override
  String get pendingAvailabilityTitle => 'Set your availability';

  @override
  String get pendingAvailabilityBody =>
      'Tell us the days and hours you work so customers can book the right time.';

  @override
  String get dashTextToJobTitle => 'Turn a message into a job';

  @override
  String get dashTextToJobHint =>
      'Paste a customer\'s text and the job and price fill themselves.';

  @override
  String get dashTextToJobCta => 'Create job';

  @override
  String get dashFinishSetup => 'Finish setting up';

  @override
  String get dashWeekAhead => 'Week ahead';

  @override
  String get dashThisWeek => 'This week';

  @override
  String get dashNearYou => 'Near you';

  @override
  String get dashSignInToSync => 'Sign in to sync across devices';

  @override
  String get dashFocusTitle => 'Today\'s focus';

  @override
  String get dashHeroEstimated => 'Estimated pipeline';

  @override
  String get dashHeroJobsToday => 'Jobs today';

  @override
  String get dashHeroJobsUpcoming => 'Upcoming jobs';

  @override
  String get dashHeroApproved => 'Approved';

  @override
  String dashHeroApprovedJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs scheduled',
      one: '1 job scheduled',
      zero: 'No jobs scheduled',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroPending => 'Pending';

  @override
  String dashHeroPendingJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting on a date',
      one: '1 waiting on a date',
      zero: 'Nothing waiting',
    );
    return '$_temp0';
  }

  @override
  String get qaNewJobLong => 'New job';

  @override
  String get qaSendTextSub => 'Message a customer';

  @override
  String get qaNewJobSub => 'Log work + price it';

  @override
  String get qaMileageShort => 'Mileage';

  @override
  String get dashHeroNext => 'Next up';

  @override
  String get dashHeroNoNext => 'All clear';

  @override
  String get dashHeroToCloseOut => 'To close out';

  @override
  String dashHeroToCloseOutCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs past their date',
      one: '1 job past its date',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroNoNextHint => 'No jobs scheduled yet';

  @override
  String get dashHeroNow => 'Right now';

  @override
  String get dashHeroNowHint => 'Job in progress';

  @override
  String get dashHeroLater => 'Later today';

  @override
  String get dashHeroDoneToday => 'Done today';

  @override
  String dashHeroDoneTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs finished today',
      one: '1 job finished today',
    );
    return '$_temp0';
  }

  @override
  String get dashHeroAllDone => 'Day\'s done';

  @override
  String get dashHeroAllDoneHint => 'All of today\'s work is finished';

  @override
  String get dashHeroOverdue => 'Past its time';

  @override
  String dashFocusJobsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs today',
      one: '1 job today',
      zero: 'Nothing scheduled today',
    );
    return '$_temp0';
  }

  @override
  String dashFocusEstimated(String amount) {
    return '$amount estimated across upcoming work';
  }

  @override
  String get dashOpenJobs => 'Open jobs';

  @override
  String get dashAllJobs => 'All jobs';

  @override
  String get dashCompleteProfileTitle => 'Finish your profile';

  @override
  String get completenessWhyFirstName =>
      'Customers see your name on quotes, invoices and messages.';

  @override
  String get completenessWhyLastName =>
      'Customers see your full name on quotes, invoices and messages.';

  @override
  String get completenessWhyPhone =>
      'So customers can reach you and your business line can be set up.';

  @override
  String get completenessWhyServiceAddress =>
      'Helps us show you for jobs near where you\'re based.';

  @override
  String get completenessWhyZipcode =>
      'Sets your local phone number and shows you to nearby customers. Without it you get a non-local number and never appear in search.';

  @override
  String get completenessWhyBusinessName =>
      'Customers can\'t find or hire you until your business has a name.';

  @override
  String get completenessWhyServiceArea =>
      'Sets your local phone number and shows you to nearby customers. Without it you get a non-local number and never appear in search.';

  @override
  String get completenessWhyPrimarySpecialty =>
      'Customers search by trade. Pick yours or they won\'t see you for those jobs.';

  @override
  String get completenessWhyVerification =>
      'Get verified so customers can book you. Upload an ID to unlock public jobs.';

  @override
  String get qaSnap => 'Snap';

  @override
  String get qaNewJob => 'New job';

  @override
  String get qaTextToJob => 'Text → Job';

  @override
  String get qaSchedule => 'Schedule';

  @override
  String get qaQuote => 'Quote';

  @override
  String get qaMarkDone => 'Mark done';

  @override
  String get qaTrack => 'Track';

  @override
  String get qaReceipt => 'Receipt';

  @override
  String get qaTimer => 'Timer';

  @override
  String get qaMileage => 'Mileage';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customerDelete => 'Delete customer';

  @override
  String get customerDeleteConfirmTitle => 'Delete this customer?';

  @override
  String get customerDeleteConfirmBody =>
      'This removes the customer and their local record. This can\'t be undone.';

  @override
  String get customerDeleted => 'Customer deleted';

  @override
  String get customersEmpty =>
      'No customers yet. Add your first one to start tracking jobs.';

  @override
  String get customersAdd => 'Add customer';

  @override
  String get customerNew => 'New customer';

  @override
  String get customerFirstName => 'First name';

  @override
  String get customerLastName => 'Last name';

  @override
  String get customerName => 'Name';

  @override
  String get customerPhone => 'Phone';

  @override
  String get customerEmail => 'Email';

  @override
  String get customerAddress => 'Address';

  @override
  String get customerNotes => 'Notes';

  @override
  String get customerSaved => 'Customer saved';

  @override
  String customerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
      zero: 'No customers',
    );
    return '$_temp0';
  }

  @override
  String get jobsTitle => 'Jobs';

  @override
  String get jobsEmpty => 'No jobs yet. Create one to get started.';

  @override
  String get jobStatActive => 'In progress';

  @override
  String get jobStatScheduled => 'Scheduled';

  @override
  String get jobStatPipeline => 'Pipeline';

  @override
  String get jobStatCompleted => 'Completed';

  @override
  String get jobStep1 => 'Add a job from a lead, an estimate, or by hand.';

  @override
  String get jobStep2 => 'Schedule it and we\'ll put it on your calendar.';

  @override
  String get jobStep3 => 'Swipe to mark it done, then invoice in one tap.';

  @override
  String get sortScheduledSoon => 'Scheduled: soonest';

  @override
  String get jobNew => 'New job';

  @override
  String get jobService => 'Service';

  @override
  String get jobServiceHint => 'What\'s the work? e.g. Pool deep clean';

  @override
  String get jobPhotos => 'Photos';

  @override
  String get showcaseTitle => 'Show this work';

  @override
  String get showcaseBody =>
      'Put it on our public page with the before and after, what you charged, and the state. No address, no customer name.';

  @override
  String get showcasePublish => 'Show it';

  @override
  String get showcaseLive => 'On the public page';

  @override
  String get showcaseLiveBody =>
      'Anyone can see the photos, the price and the state. Nothing else.';

  @override
  String get showcaseWithdraw => 'Take it down';

  @override
  String get showcaseWithdrawn => 'Taken down.';

  @override
  String get showcasePublished => 'It\'s on the public page.';

  @override
  String get showcaseView => 'View';

  @override
  String get showcaseNeeds => 'To show this job';

  @override
  String get jobAddPhotos => 'Add';

  @override
  String get jobScheduledFor => 'Scheduled for';

  @override
  String get driveNavigate => 'Navigate';

  @override
  String get driveShowTime => 'See drive time';

  @override
  String get jobTasks => 'Punch list';

  @override
  String get jobTasksEmpty => 'No tasks yet';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskTitleHint => 'What needs doing?';

  @override
  String get taskRoomHint => 'Room';

  @override
  String get taskAddPhoto => 'Add photo';

  @override
  String get taskAiFromText => 'Paste a list';

  @override
  String get taskAiFromPhoto => 'Scan a photo';

  @override
  String get punchListParsing => 'Reading your list…';

  @override
  String get punchListFailed =>
      'Couldn\'t read that list. Try again or add tasks by hand.';

  @override
  String get jobStatus => 'Status';

  @override
  String get jobNotes => 'Notes';

  @override
  String get jobNotesEmpty => 'Add notes about this job';

  @override
  String get jobPriceLow => 'Price low';

  @override
  String get jobPriceHigh => 'Price high';

  @override
  String get jobSaved => 'Job saved';

  @override
  String get jobContactName => 'Contact';

  @override
  String get jobContactPhone => 'Phone';

  @override
  String get jobPasteMessage => 'Paste the customer\'s message';

  @override
  String get jobPasteHint =>
      'e.g. \"Friday at 12pm, fix a roof leak at 1295 Warwick, call John 555-1234\"';

  @override
  String get jobAutofill => 'Auto-fill from message';

  @override
  String get jobConvertFromMessage => 'Turn into a job';

  @override
  String get msgCopy => 'Copy';

  @override
  String get msgCopied => 'Copied';

  @override
  String get msgReply => 'Reply';

  @override
  String get msgForward => 'Forward';

  @override
  String get msgDelete => 'Delete';

  @override
  String get msgDeleted => 'Message deleted';

  @override
  String get msgDeleteConfirm => 'Delete this message?';

  @override
  String get msgForwardPick => 'Forward to…';

  @override
  String get msgForwarded => 'Forwarded';

  @override
  String get msgSelectMode => 'Select messages';

  @override
  String msgSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String msgNewBelow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String get msgReplyingTo => 'Replying to';

  @override
  String get chatDelete => 'Delete chat';

  @override
  String get chatDeleteConfirm =>
      'Delete this entire conversation? This can\'t be undone.';

  @override
  String get chatDeleted => 'Conversation deleted';

  @override
  String get chatPin => 'Pin';

  @override
  String get chatUnpin => 'Unpin';

  @override
  String get chatMute => 'Mute';

  @override
  String get chatUnmute => 'Unmute';

  @override
  String get chatMarkRead => 'Mark as read';

  @override
  String get chatMarkUnread => 'Mark as unread';

  @override
  String get chatMore => 'More';

  @override
  String get chatPhotos => 'Photos';

  @override
  String get chatNoPhotos => 'No photos in this conversation yet';

  @override
  String get actionShare => 'Share';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get jobParsing => 'Reading the message…';

  @override
  String get jobParseFilled => 'Filled from the message. Review and save';

  @override
  String get jobParseNothing => 'Couldn\'t find a job in that message';

  @override
  String get jobSuggestPrice => 'Suggest price';

  @override
  String get jobGenerateQuote => 'Quote + materials';

  @override
  String get jobPriceSuggested => 'Suggested price. Adjust it if needed';

  @override
  String get jobPricingThinking => 'Pricing…';

  @override
  String get jobMarkedDone => 'Marked done';

  @override
  String get swipeDone => 'Complete';

  @override
  String get swipeReschedule => 'Reschedule';

  @override
  String get swipeArchive => 'Archive';

  @override
  String get jobRescheduled => 'Rescheduled';

  @override
  String get jobNoSchedule => 'No date set';

  @override
  String jobUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count upcoming jobs',
      one: '1 upcoming job',
      zero: 'No upcoming jobs',
    );
    return '$_temp0';
  }

  @override
  String get jobPickCustomer => 'Customer (optional)';

  @override
  String get jobNoCustomer => 'No customer';

  @override
  String get jobEdit => 'Edit job';

  @override
  String get jobDelete => 'Delete job';

  @override
  String get jobDeleteConfirm => 'Delete this job? This can\'t be undone.';

  @override
  String get jobLinkedCustomer => 'Customer';

  @override
  String get jobLinkedEstimates => 'Estimates';

  @override
  String get jobNoLinkedCustomer => 'No customer linked';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String get customerMessage => 'Message';

  @override
  String get customerLinkedJobs => 'Jobs';

  @override
  String get customerCall => 'Call';

  @override
  String get customerNotFound => 'Customer not found';

  @override
  String get jobNotFound => 'Job not found';

  @override
  String get magicLinkTitle => 'Send the customer a link to upload photos';

  @override
  String get magicLinkGenerate => 'Generate link';

  @override
  String get magicLinkGenerating => 'Generating...';

  @override
  String get magicLinkCopy => 'Copy';

  @override
  String get magicLinkCopied => 'Link copied';

  @override
  String get magicLinkShare => 'Share';

  @override
  String get magicLinkNoteHint =>
      'What should they send? e.g. photos of the deck';

  @override
  String get magicLinkFailed => 'Could not create the link. Try again.';

  @override
  String get estimatorTitle => 'New estimate';

  @override
  String get estimatorTabPhoto => 'Photo';

  @override
  String get estimatorTabText => 'Describe';

  @override
  String get estimatorTabLink => 'Magic link';

  @override
  String get estimatorAddPhotos => 'Add photos';

  @override
  String get estimatorNoteHint => 'Add a note (optional)';

  @override
  String get estimatorDescribeHint =>
      'Describe the job, e.g. paint a 12x14 bedroom';

  @override
  String get estimatorAnalyze => 'Get estimate';

  @override
  String get estimatorAnalyzing => 'Analyzing...';

  @override
  String get estimatorConfidenceMedium => 'Smart estimate';

  @override
  String get estimatorConfidenceLow => 'Rough estimate. Review it carefully';

  @override
  String get estimatorClarifyTitle => 'A few quick questions';

  @override
  String get estimatorSaveDraft => 'Save draft';

  @override
  String get estimatorOfflineSaved =>
      'Saved. We\'ll process the estimate when you\'re back online.';

  @override
  String get estimatorNoPhotos => 'Add at least one photo first.';

  @override
  String get estimatesTitle => 'Estimates';

  @override
  String get estimatesEmpty =>
      'No estimates yet. Snap a photo to create your first quote.';

  @override
  String get estimateStatPipeline => 'Pipeline';

  @override
  String get estimateStatWon => 'Won';

  @override
  String get estimateStatWinRate => 'Win rate';

  @override
  String get estimateStatCount => 'Estimates';

  @override
  String get estimateStep1 =>
      'Snap a photo and get a drafted scope and a price range.';

  @override
  String get estimateStep2 => 'Tweak it, then send it to the customer.';

  @override
  String get estimateStep3 =>
      'Turn an accepted estimate into a job in one tap.';

  @override
  String get estimateStatusDraft => 'Draft';

  @override
  String get estimateStatusSent => 'Sent';

  @override
  String get estimateStatusAccepted => 'Accepted';

  @override
  String get estimateStatusExpired => 'Expired';

  @override
  String get estimateLabor => 'Labor';

  @override
  String get estimateMaterials => 'Materials';

  @override
  String get estimateMarkup => 'Markup';

  @override
  String get estimateRange => 'Estimate';

  @override
  String get estimateSend => 'Send to client';

  @override
  String get estimateConvert => 'Convert to job';

  @override
  String get estimateDelete => 'Delete estimate';

  @override
  String get estimateSent => 'Estimate sent';

  @override
  String get estimateSharePdf => 'Share PDF';

  @override
  String get estimatePrint => 'Print';

  @override
  String get estimateConverted => 'Converted to a job';

  @override
  String get estimateNotFound => 'Estimate not found';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoicesEmpty =>
      'No invoices yet. Create one from a completed job.';

  @override
  String get invoiceNew => 'New invoice';

  @override
  String get invoiceTotal => 'Total';

  @override
  String get invoiceStatusDraft => 'Draft';

  @override
  String get invoiceStatusSent => 'Sent';

  @override
  String get invoiceStatusPaid => 'Paid';

  @override
  String get invoiceStatusOverdue => 'Overdue';

  @override
  String get invoiceSend => 'Send to client';

  @override
  String get invoiceViewPdf => 'View PDF';

  @override
  String get invoiceMarkPaid => 'Mark paid';

  @override
  String get invoiceSent => 'Invoice sent';

  @override
  String get invoicePaid => 'Marked paid';

  @override
  String get invoiceAmount => 'Amount';

  @override
  String get invoiceNotFound => 'Invoice not found';

  @override
  String get receiptsTitle => 'Receipts';

  @override
  String get receiptsEmpty =>
      'No receipts yet. Snap one to track your expenses.';

  @override
  String get receiptStatMonth => 'This month';

  @override
  String get receiptStatYear => 'This year';

  @override
  String get receiptStatCount => 'Receipts';

  @override
  String get receiptStatTopVendor => 'Top vendor';

  @override
  String get receiptStep1 =>
      'Scan a receipt and we read the vendor and total for you.';

  @override
  String get receiptStep2 => 'Tag it to a job and a category.';

  @override
  String get receiptStep3 => 'Export a clean CSV at tax time.';

  @override
  String get receiptDetailTitle => 'Receipt';

  @override
  String get receiptEdit => 'Edit receipt';

  @override
  String get receiptEditTotal => 'Total';

  @override
  String get receiptEditNotes => 'Notes';

  @override
  String get receiptSaved => 'Receipt updated';

  @override
  String get receiptCategory => 'Category';

  @override
  String get receiptItems => 'Items';

  @override
  String get receiptDeleteConfirmTitle => 'Delete this receipt?';

  @override
  String get receiptDeleteConfirmBody =>
      'This removes the receipt and its photo from your records.';

  @override
  String get receiptDeleted => 'Receipt deleted';

  @override
  String get receiptViewPhoto => 'View photo';

  @override
  String get receiptFromGallery => 'Gallery';

  @override
  String get receiptReadingAi => 'Reading the receipt…';

  @override
  String get expenseMaterials => 'Materials';

  @override
  String get expenseTools => 'Tools';

  @override
  String get expenseFuel => 'Fuel';

  @override
  String get expenseEquipmentRental => 'Equipment rental';

  @override
  String get expenseSubcontractor => 'Subcontractor';

  @override
  String get expensePermits => 'Permits & fees';

  @override
  String get expenseOffice => 'Office';

  @override
  String get expenseMeals => 'Meals';

  @override
  String get expenseOther => 'Other';

  @override
  String get receiptCapture => 'Scan a receipt';

  @override
  String get receiptVendor => 'Vendor';

  @override
  String get receiptTotal => 'Total';

  @override
  String get receiptScanning => 'Reading the receipt...';

  @override
  String get receiptScanFailed =>
      'Couldn\'t read that. Enter the details by hand.';

  @override
  String get receiptSave => 'Save receipt';

  @override
  String get receiptDelete => 'Delete receipt';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptNotFound => 'Receipt not found';

  @override
  String get mileageTitle => 'Mileage';

  @override
  String get mileageEmpty => 'No trips logged yet.';

  @override
  String get mileageStatDeduction => 'Deduction (YTD)';

  @override
  String get mileageStatYearMiles => 'Miles this year';

  @override
  String get mileageStatTrips => 'Trips';

  @override
  String get mileageStatAvg => 'Avg trip';

  @override
  String get mileageStep1 => 'Log a trip, or start one to track it live.';

  @override
  String get mileageStep2 => 'Add the purpose so it\'s IRS-ready at tax time.';

  @override
  String get mileageStep3 => 'We total your deductible miles automatically.';

  @override
  String get mileageDeductionLabel => 'Deduction';

  @override
  String get mileageDuration => 'Duration';

  @override
  String get mileagePurpose => 'Purpose';

  @override
  String get mileagePurposeHint => 'e.g. Drive to job site, supply run';

  @override
  String get mileageDate => 'Date';

  @override
  String get mileageDetailTitle => 'Trip';

  @override
  String get mileageRouteLabel => 'Route';

  @override
  String get mileageDeleteConfirmTitle => 'Delete this trip?';

  @override
  String get mileageDeleteConfirmBody =>
      'This removes the trip and its deduction from your log.';

  @override
  String get mileageDeleted => 'Trip deleted';

  @override
  String get mileageStart => 'Start trip';

  @override
  String get mileageEnd => 'End trip';

  @override
  String get mileageMiles => 'Miles';

  @override
  String get mileageNew => 'Log a trip';

  @override
  String get mileageTripOpen => 'Trip in progress';

  @override
  String get mileageNotes => 'Notes';

  @override
  String get mileageSave => 'Save trip';

  @override
  String get mileageStarted => 'Started';

  @override
  String get mileageEnded => 'Ended';

  @override
  String get messengerTitle => 'Messages';

  @override
  String get messengerNewSms => 'New message';

  @override
  String get messengerCompose => 'Compose';

  @override
  String get newSmsToLabel => 'To';

  @override
  String get newSmsToHint => 'Name or phone number';

  @override
  String get newSmsSearchCustomer => 'Search customers';

  @override
  String get newSmsCustomerNoPhone =>
      'This customer has no phone number yet. Add one first.';

  @override
  String get newSmsMessageHint => 'Message';

  @override
  String newSmsIntroWithBusiness(Object name, Object business) {
    return '$name with $business. Please reply with your name, service address, a short description of the work, and any related pictures.';
  }

  @override
  String newSmsIntroName(Object name) {
    return '$name here. Please reply with your name, service address, a short description of the work, and any related pictures.';
  }

  @override
  String get newSmsIntroGeneric =>
      'Hi! Please reply with your name, service address, a short description of the work, and any related pictures.';

  @override
  String get newSmsSend => 'Send text';

  @override
  String get newSmsNoBusinessLine =>
      'Set up your business line first to text customers.';

  @override
  String get threadsEmpty =>
      'No conversations yet. New customer messages show up here.';

  @override
  String get threadFilterAll => 'All';

  @override
  String get threadFilterUnread => 'Unread';

  @override
  String get threadFilterAi => 'Auto';

  @override
  String get threadAiActive => 'AI is replying';

  @override
  String get threadAiPaused => 'Manual';

  @override
  String get threadTakeOver => 'Take over';

  @override
  String get threadAiOn => 'Turn AI On';

  @override
  String get threadAiOff => 'Turn AI Off';

  @override
  String get threadAiPausedByReply =>
      'You replied, so the AI paused in this chat. Tap \"Turn AI On\" when you want it to answer again.';

  @override
  String get threadForceBook => 'Force Booking';

  @override
  String get threadForceBookTip => 'Build the job from this conversation';

  @override
  String get threadForceBookReading => 'Reading the conversation...';

  @override
  String get threadForceBookNothing =>
      'Not enough in this conversation yet. Add the service, the address or a time and try again.';

  @override
  String get threadForceBookTitle => 'Force Booking';

  @override
  String get threadLetAi => 'Let it auto-reply';

  @override
  String get threadViewJob => 'View job';

  @override
  String threadJobsCount(int current, int total) {
    return '$current of $total jobs';
  }

  @override
  String get threadSwipeJobs => 'Swipe';

  @override
  String get threadJobDone => 'Done';

  @override
  String get threadProvider => 'Provider';

  @override
  String get threadInputHint => 'Type a message';

  @override
  String get threadAttachPhoto => 'Attach a photo';

  @override
  String get threadAssist => 'Suggest a reply';

  @override
  String get threadAssistIntro =>
      'Thanks for reaching out! Here are my next openings:';

  @override
  String get threadAssistOutro =>
      'Let me know which works and I\'ll send a price.';

  @override
  String get threadAssistNoSlots =>
      'Thanks for reaching out! Let me check my schedule and get right back to you with times and a price.';

  @override
  String get threadAssistReady => 'Reply drafted. Review and send';

  @override
  String threadWelcomeTitle(String name) {
    return 'Say hello to $name';
  }

  @override
  String get threadWelcomeBody =>
      'This is the start of your conversation. Keep it friendly and professional.';

  @override
  String get threadGreetingHi => 'Hi! 👋';

  @override
  String get threadGreetingAvailability =>
      'Hi! Do you have availability this week?';

  @override
  String get threadGreetingQuote => 'Hi! Could you share a quote?';

  @override
  String get threadEmpty => 'Start the conversation.';

  @override
  String get threadNotFound => 'Conversation not found';

  @override
  String get threadAskAi => 'Ask AI';

  @override
  String get threadTextCustomer => 'Text customer';

  @override
  String get threadPrivateBanner => 'Only you. The customer won\'t see this.';

  @override
  String get threadPrivateHint => 'Tell the assistant what to do…';

  @override
  String get threadPrivateBadge => 'Only you';

  @override
  String referralInboxTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pros passed you jobs',
      one: 'A pro passed you a job',
    );
    return '$_temp0';
  }

  @override
  String get referralAccept => 'Take it';

  @override
  String get referralDecline => 'Pass';

  @override
  String get referralAccepted => 'It\'s yours. The job moved to your calendar.';

  @override
  String get referralDeclined => 'Passed. They can offer it to someone else.';

  @override
  String get feedTitle => 'Real work';

  @override
  String get feedEmptyTitle => 'No work posted yet';

  @override
  String get feedEmptyBody =>
      'Before-and-after jobs from pros around the country show up here.';

  @override
  String get feedBookThis => 'Book this';

  @override
  String get feedBookAgain => 'Book again';

  @override
  String get feedYourPost => 'Your post';

  @override
  String get profileFollow => 'Follow';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileConnect => 'Connect';

  @override
  String get profileConnectPending => 'Requested';

  @override
  String get profileBlock => 'Block';

  @override
  String get profileUnblock => 'Unblock';

  @override
  String get profileReport => 'Report';

  @override
  String get profileFollowersLabel => 'Followers';

  @override
  String get profileFollowingLabel => 'Following';

  @override
  String profileFollowersCount(int count) {
    return '$count followers';
  }

  @override
  String profileFollowingCount(int count) {
    return '$count following';
  }

  @override
  String get profileConnectSent => 'Connection request sent';

  @override
  String get profileBlocked => 'User blocked';

  @override
  String get profileAvailableForCollab => 'Open to collaborate';

  @override
  String profileYearsExperience(int years) {
    return '$years yrs experience';
  }

  @override
  String get connectionsTitle => 'Connections';

  @override
  String get connectionsTabAll => 'Connections';

  @override
  String get connectionsTabRequests => 'Requests';

  @override
  String get connectionsAccept => 'Accept';

  @override
  String get connectionsDecline => 'Decline';

  @override
  String get connectionsEmpty => 'No connections yet';

  @override
  String get connectionsRequestsEmpty => 'No pending requests';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedEmpty => 'Posts you save appear here';

  @override
  String get feedSave => 'Save';

  @override
  String get postDelete => 'Delete post';

  @override
  String get postDeleteConfirmTitle => 'Delete this post?';

  @override
  String get postDeleteConfirmBody =>
      'This permanently removes your post. This can\'t be undone.';

  @override
  String get postDeleted => 'Post deleted';

  @override
  String get postNotPosted =>
      'This post didn\'t upload, so nobody else can see it yet.';

  @override
  String get postNotPostedTile => 'Not posted';

  @override
  String get postPostingTile => 'Posting…';

  @override
  String get postPosting => 'Still uploading. It will show here when it\'s up.';

  @override
  String get postNotPublished =>
      'This post wasn\'t published: one of its photos didn\'t pass review, for example because it shows a customer\'s name, address or phone. Delete it and post the job again with other photos.';

  @override
  String get postNotPublishedTile => 'Not published';

  @override
  String get feedSaved => 'Saved';

  @override
  String get feedShowMore => 'more';

  @override
  String get feedShowLess => 'less';

  @override
  String get feedVideoEncoding => 'Encoding…';

  @override
  String get feedVideoFailed => 'Video couldn\'t be processed';

  @override
  String get feedCommentsTitle => 'Comments';

  @override
  String get feedAddCommentHint => 'Add a comment…';

  @override
  String get feedTabFollowing => 'Following';

  @override
  String get feedTabDiscover => 'Discover';

  @override
  String get feedTabTrending => 'Trending';

  @override
  String get blockedTitle => 'Blocked users';

  @override
  String get blockedEmpty => 'You haven\'t blocked anyone';

  @override
  String get feedLike => 'Like';

  @override
  String get feedComment => 'Comment';

  @override
  String get feedShare => 'Share';

  @override
  String get feedCostLabor => 'Labor';

  @override
  String get feedCostMaterials => 'Materials';

  @override
  String get feedCostTotal => 'Total';

  @override
  String get postNewTitle => 'Share a completed job';

  @override
  String get postPickJob => 'Pick a completed job';

  @override
  String get postMediaSection => 'Photos & video';

  @override
  String get postAddVideo => 'Add a video (max 1 min)';

  @override
  String get postVideoReady => 'Video ready';

  @override
  String get postVideoProcessing => 'Preparing video…';

  @override
  String get postVideoTooLarge =>
      'That video is too large even after compression. Try a shorter clip.';

  @override
  String postVideoTooLargeMb(int mb) {
    return 'That video is too large ($mb MB). The maximum is 200 MB, so try a shorter clip.';
  }

  @override
  String get postVideoCompressFailed =>
      'Couldn\'t process that video. Try another one.';

  @override
  String get postPickJobHint =>
      'Pick a finished job to show off, or add one you did before.';

  @override
  String get postCreateJob => 'Add a past job';

  @override
  String get postCaption => 'Caption';

  @override
  String get postCaptionHint => 'Say a little about the work';

  @override
  String get postPriceVisibility => 'Show pricing';

  @override
  String get postPublic => 'Show total';

  @override
  String get postRanged => 'Show a range';

  @override
  String get postHidden => 'Hide pricing';

  @override
  String get postAudience => 'Audience';

  @override
  String get postAudienceLocal => 'Local feed';

  @override
  String get postAudienceFollowers => 'Followers';

  @override
  String get postAudiencePrivate => 'Customer only';

  @override
  String get postPublish => 'Post';

  @override
  String get postPublished => 'Posted';

  @override
  String get postReviewRequestTitle => 'Send a review request?';

  @override
  String get postReviewRequestSend => 'Send request';

  @override
  String get portfolioTitle => 'Portfolio';

  @override
  String get portfolioEmpty =>
      'Share your first completed job to start your portfolio.';

  @override
  String get contractorProfileVerified => 'Verified';

  @override
  String get contractorProfileReviews => 'Reviews';

  @override
  String get contractorProfilePortfolio => 'Recent work';

  @override
  String get contractorProfileMessage => 'Message';

  @override
  String get contractorProfileBook => 'Book a service';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleToday => 'Today';

  @override
  String get scheduleUpcoming => 'Upcoming';

  @override
  String get scheduleEmpty => 'No appointments yet. Find a pro to book one.';

  @override
  String get scheduleOnTheWay => 'On the way';

  @override
  String get apptStatusScheduled => 'Scheduled';

  @override
  String get apptStatusEnRoute => 'On the way';

  @override
  String get apptStatusInProgress => 'In progress';

  @override
  String get apptStatusCompleted => 'Completed';

  @override
  String get apptStatusCancelled => 'Cancelled';

  @override
  String get apptMessage => 'Message';

  @override
  String get apptReschedule => 'Reschedule';

  @override
  String get apptCancel => 'Cancel';

  @override
  String get apptCancelConfirmTitle => 'Cancel this appointment?';

  @override
  String get apptCancelConfirmBody =>
      'Your pro will be notified that this appointment was cancelled.';

  @override
  String get apptCancelKeep => 'Keep appointment';

  @override
  String get apptMessageNoThread => 'No conversation with this pro yet.';

  @override
  String get apptNotFound => 'Appointment not found';

  @override
  String get searchPrompt => 'What do you need done?';

  @override
  String get searchHint => 'e.g. clean my deck, fix a sink';

  @override
  String get searchCategories => 'Browse by category';

  @override
  String get searchNearbyPros => 'Pros near you';

  @override
  String get searchOffline =>
      'Search needs a connection. Browse your saved work meanwhile.';

  @override
  String get searchBooked => 'Booked. See it under Schedule.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifEmpty => 'You\'re all caught up.';

  @override
  String get notifMarkAllRead => 'Mark all read';

  @override
  String get notifEnable => 'Turn on notifications';

  @override
  String get notifActionReply => 'Reply';

  @override
  String get notifActionMarkRead => 'Mark read';

  @override
  String get notifReplyFailed => 'Couldn\'t send. Tap to open the chat.';

  @override
  String get alarmOnMyWay => 'I\'m on my way';

  @override
  String get alarmSnooze => 'Snooze 10 min';

  @override
  String get alarmOpen => 'Open';

  @override
  String get dashEmptyTitle => 'Let\'s get you set up';

  @override
  String get dashEmptyBody =>
      'Add your first job and customer. Everything saves right here on your phone.';

  @override
  String get dashAddFirstJob => 'Add your first job';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusEstimated => 'Estimated';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authWelcomeBack => 'Welcome back.';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authContinueApple => 'Continue with Apple';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Create a password';

  @override
  String get authPasswordRule => 'At least 8 characters.';

  @override
  String get authForgot => 'Forgot password?';

  @override
  String get authInvalidCredentials => 'That email or password is incorrect.';

  @override
  String get authNoAccount => 'Don\'t have an account? Sign up';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authName => 'Name';

  @override
  String get authFirstName => 'First name';

  @override
  String get authLastName => 'Last name';

  @override
  String get authPhone => 'Phone';

  @override
  String get authBusinessName => 'Business name';

  @override
  String get authProProfileTitle => 'Complete your pro profile';

  @override
  String get authProProfileBody =>
      'This account isn\'t set up as a contractor yet. Add your business name to activate your pro tools.';

  @override
  String get authProProfileConfirm => 'Activate pro profile';

  @override
  String get authProProfileSkip => 'Continue as customer';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authCreateAccountTitle => 'Create your account';

  @override
  String get authCreateAccountSub =>
      'Sync across devices and back up everything you\'ve added.';

  @override
  String get authOr => 'or';

  @override
  String get authWhyAccount =>
      'You can keep using the app without one. An account just syncs your work to the cloud.';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String authSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get authSignInToSync => 'Sign in to sync';

  @override
  String get authAnonymous => 'You\'re using the app without an account';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsDarkMode => 'Dark mode';

  @override
  String get settingsSync => 'Sync';

  @override
  String get settingsSyncNow => 'Sync now';

  @override
  String settingsPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
      zero: 'All changes saved',
    );
    return '$_temp0';
  }

  @override
  String get settingsSubscription => 'Subscription';

  @override
  String get settingsManagePlan => 'Manage plan';

  @override
  String get settingsFreePlan => 'Free plan';

  @override
  String get settingsTier1Plan => 'Pro plan';

  @override
  String get settingsTier2Plan => 'Workforce plan';

  @override
  String get settingsFullAccessPlan => 'Full access';

  @override
  String settingsFreeUntil(String date) {
    return 'Free until $date';
  }

  @override
  String get settingsUpgradeToPro => 'Upgrade to Pro';

  @override
  String get settingsUpgradeToWorkforce => 'Upgrade to Workforce';

  @override
  String get settingsManageSubscription => 'Manage subscription';

  @override
  String get paywallTitle => 'Make every quote your best one.';

  @override
  String get paywallTrial => '7-day free trial';

  @override
  String get paywallStartTrial => 'Start free trial';

  @override
  String get paywallRestore => 'Restore';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallComingSoon =>
      'In-app purchases open soon. Everything you\'ve added stays free in the meantime.';

  @override
  String get paywallPlanProTitle => 'Pro';

  @override
  String get paywallPlanWorkforceTitle => 'Workforce';

  @override
  String get paywallPlanLengthMonthly => 'Auto-renewing monthly subscription';

  @override
  String get lockedTitle => 'A premium feature';

  @override
  String get lockedUnlock => 'Unlock';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorOffline => 'You\'re offline. Connect to do this.';

  @override
  String get errorOfflineEstimate =>
      'Estimates need a connection. We saved your photo and will process it when you\'re back online.';

  @override
  String get profileTitle => 'Edit profile';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteConfirm =>
      'This permanently deletes your account and cannot be undone. Are you sure?';

  @override
  String get profileHourlyRate => 'Hourly rate';

  @override
  String get profileBusinessName => 'Business name';

  @override
  String get profileServiceZip => 'Service-area ZIP';

  @override
  String get profileServiceZipHint => 'e.g. 39631';

  @override
  String get profileServiceZipDesc =>
      'Where you work. We use it to give you a local phone number and to show you to nearby customers.';

  @override
  String get profileServiceRadius => 'How far you travel (miles)';

  @override
  String get profileServiceRadiusHint => 'e.g. 25';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailLocked =>
      'Your email is your sign-in and can\'t be changed here.';

  @override
  String get profilePublicSection => 'Public profile';

  @override
  String get profileTrades => 'Trades you work';

  @override
  String get profileHeadline => 'Headline';

  @override
  String get profileHeadlineHint => 'e.g. Licensed painter · 10 yrs';

  @override
  String get profileBio => 'About';

  @override
  String get profileBioHint =>
      'Tell clients about your work and what you specialize in.';

  @override
  String get profileYearsExpLabel => 'Years of experience';

  @override
  String get profileCollabHint =>
      'Let other pros know you\'re open to teaming up.';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileDangerZone => 'Danger zone';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordCurrent => 'Current password';

  @override
  String get changePasswordNew => 'New password';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotEmail => 'Email';

  @override
  String get forgotSendCode => 'Send code';

  @override
  String get forgotCode => 'Verification code';

  @override
  String get forgotNewPassword => 'New password';

  @override
  String get forgotReset => 'Reset password';

  @override
  String get forgotCodeSent => 'We sent a code to your email';

  @override
  String get forgotIntro =>
      'Enter your email and we will send a code to reset your password.';

  @override
  String get forgotSuccess => 'Password reset. Please sign in.';

  @override
  String get verifyTitle => 'Get verified';

  @override
  String get verifyTier1Required =>
      'Verification is a Pro feature. Upgrade to submit your business for review.';

  @override
  String get verifyUpgrade => 'See plans';

  @override
  String get verifyStep1Title => 'Business info';

  @override
  String get verifyBusinessName => 'Business name';

  @override
  String get verifyEin => 'EIN (optional)';

  @override
  String get verifyZip => 'Service area ZIP';

  @override
  String get verifyRadius => 'Service radius';

  @override
  String verifyRadiusMiles(int miles) {
    return '$miles mi';
  }

  @override
  String get verifyStep2Title => 'Identity';

  @override
  String get verifyIdFront => 'ID front';

  @override
  String get verifyIdBack => 'ID back';

  @override
  String get verifySelfie => 'Selfie';

  @override
  String get verifyStep3Title => 'Portfolio';

  @override
  String get verifyPortfolio =>
      'Add a few photos of your best work. You can skip this for now.';

  @override
  String get verifyStep4Title => 'Agreement';

  @override
  String get verifyAgreeTerms =>
      'I agree to the terms of service and verification policy.';

  @override
  String get verifyAgree10dlc =>
      'By providing my phone number, I agree to receive SMS account, appointment and customer-messaging notifications from Hometown Workforce. Message frequency may vary. Standard Message and Data Rates may apply. Reply STOP to opt out. Reply HELP for help. We will not share mobile information with third parties for promotional or marketing purposes.';

  @override
  String get smsOptInTitle => 'SMS notifications';

  @override
  String get smsOptInIntro =>
      'Enter your personal mobile number to get account, appointment and customer-messaging text alerts from Hometown Workforce. This is where you receive alerts, not your business line.';

  @override
  String get smsOptInPhoneLabel => 'Your mobile phone number';

  @override
  String get smsOptInPhoneHint => '(555) 123-4567';

  @override
  String get smsOptInConsent =>
      'By providing your phone number, you agree to receive SMS account, appointment and customer-messaging notifications from Hometown Workforce. Message frequency may vary. Standard Message and Data Rates may apply. Reply STOP to opt out. Reply HELP for help. We will not share mobile information with third parties for promotional or marketing purposes.';

  @override
  String get smsOptInTerms => 'Terms of Service';

  @override
  String get smsOptInPrivacy => 'Privacy Policy';

  @override
  String smsOptInPolicyLine(Object privacy, Object terms) {
    return 'See our $terms and $privacy.';
  }

  @override
  String get smsOptInSubmit => 'Sign up for SMS updates';

  @override
  String get smsOptInDone => 'You\'re signed up for SMS updates.';

  @override
  String get smsOptInError =>
      'We couldn\'t save your SMS sign-up. Check your connection and try again.';

  @override
  String get verifySubmit => 'Submit application';

  @override
  String get verifySubmitFailed =>
      'We couldn\'t submit your application. Check your connection and try again.';

  @override
  String get verifySubmittedTitle => 'Application submitted';

  @override
  String get verifySubmittedBody =>
      'Thanks. We review applications within 48 hours and will let you know once you are verified.';

  @override
  String get verifyComingSoon =>
      'We will review your application and follow up by email.';

  @override
  String get trustChipUnverifiedTitle => 'Get approved to take clients';

  @override
  String get trustChipUnverifiedBody =>
      'Use every tool now. To be hired by customers and accept referred jobs, get approved by an admin. It\'s free.';

  @override
  String get trustChipUnverifiedCta => 'Get approved';

  @override
  String get trustChipReviewTitle => 'Application under review';

  @override
  String get trustChipReviewBody =>
      'We\'re reviewing your details. You\'ll be hireable as soon as you\'re approved. Keep using your tools meanwhile.';

  @override
  String get trustChipRejectedTitle => 'Approval needs attention';

  @override
  String get trustChipRejectedBody =>
      'Your application wasn\'t approved. Review the reason and resubmit.';

  @override
  String get trustChipRejectedCta => 'Review & resubmit';

  @override
  String get trustChipApprovedTitle => 'Approved Pro';

  @override
  String get trustChipApprovedBody =>
      'You\'re verified. Customers can hire you and pros can refer you work.';

  @override
  String get trustGateTitle => 'Approval required';

  @override
  String trustGateBody(Object action) {
    return 'An admin needs to approve you before you can $action. It\'s free: just add a few details so customers can trust you.';
  }

  @override
  String get trustGateActionReceiveClients => 'be hired by customers';

  @override
  String get trustGateActionReceiveReferrals => 'accept referred jobs';

  @override
  String get trustGateActionPublicProfile => 'publish your public profile';

  @override
  String get trustGateCta => 'Get approved';

  @override
  String get approvedProBadge => 'Approved Pro';

  @override
  String get phoneTitle => 'Business line';

  @override
  String get phoneActivating => 'Activating your business line...';

  @override
  String get phoneActivatingBody =>
      'Your number is being provisioned. Check back shortly.';

  @override
  String get phoneNeedsZipTitle => 'Where do you work?';

  @override
  String get phoneNeedsZipBody =>
      'Add your service-area ZIP code so we can give you a phone number that\'s local to your customers. People are far more likely to answer a local number.';

  @override
  String get phoneNeedsZipAction => 'Add your service area';

  @override
  String get phoneNumber => 'Your business number';

  @override
  String get phoneCopy => 'Copy';

  @override
  String get phoneCopied => 'Number copied';

  @override
  String get phoneUsage => 'Usage this month';

  @override
  String phoneCalls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calls',
      one: '1 call',
    );
    return '$_temp0';
  }

  @override
  String phoneTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count texts',
      one: '1 text',
    );
    return '$_temp0';
  }

  @override
  String get phoneBehavior => 'Line behavior';

  @override
  String get phoneGreeting => 'Greeting';

  @override
  String get phoneGreetingHint =>
      'The first thing the assistant says to a new customer who texts this number.';

  @override
  String get phoneAutoReply => 'AI auto-reply';

  @override
  String get phoneAutoReplyDesc =>
      'The assistant answers new texts and follows up until a job is booked. Turn off to handle every text yourself.';

  @override
  String get phoneBusinessHours => 'Business hours only';

  @override
  String get phoneBusinessHoursDesc =>
      'Outside your set hours, the assistant lets customers know you\'ll reply the next working day.';

  @override
  String get phoneVacation => 'Vacation mode';

  @override
  String get phoneVacationDesc =>
      'Pause new bookings. The assistant still replies politely and saves the lead for later.';

  @override
  String get phoneForwarding => 'Forward calls to my phone';

  @override
  String get phoneForwardingDesc =>
      'Incoming calls to your business number ring your personal phone.';

  @override
  String get phoneForwardNumber => 'Forward to this number';

  @override
  String get phoneForwardNumberHint => 'e.g. (555) 123-4567';

  @override
  String get phoneSave => 'Save settings';

  @override
  String get phoneSaved => 'Settings saved';

  @override
  String get phoneTier2Required =>
      'The business line is a Workforce feature. Upgrade to claim your number.';

  @override
  String get phoneUpgrade => 'See plans';

  @override
  String get phoneActiveLabel => 'Active';

  @override
  String get phoneHowTitle => 'How your line works';

  @override
  String get phoneHowStep1 =>
      'Share this number with customers, or put it on your truck, cards and listings.';

  @override
  String get phoneHowStep2 =>
      'When they text, your assistant replies right away: it answers questions, quotes and books jobs.';

  @override
  String get phoneHowStep3 =>
      'Every conversation lands in your inbox. Jump in any time and the assistant steps aside.';

  @override
  String get phoneUsageCalls => 'Calls';

  @override
  String get phoneUsageTexts => 'Texts';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsBusinessLine => 'Business line';

  @override
  String get menuViewAsConsumer => 'View as consumer';

  @override
  String get menuViewAsContractor => 'Back to contractor view';

  @override
  String get menuGetVerified => 'Get verified';

  @override
  String get menuVerificationPending => 'Verification pending';

  @override
  String get menuVerifiedBadge => 'Verified pro';

  @override
  String get menuHelpSupport => 'Help & support';

  @override
  String get menuPlanFree => 'Free plan';

  @override
  String get menuPlanTier1 => 'Pro toolkit';

  @override
  String get menuPlanTier2 => 'Workforce pro';

  @override
  String get menuGuestTitle => 'Guest';

  @override
  String get menuGuestSubtitle => 'Sign in to sync across devices';

  @override
  String get menuOpenProfile => 'Account menu';

  @override
  String get authSignOutConfirmBody =>
      'You can sign back in anytime. Your data stays safe on this device.';

  @override
  String get reportPostAction => 'Report post';

  @override
  String get reportPostTitle => 'Why are you reporting this?';

  @override
  String get reportReasonSpam => 'Spam or misleading';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonScam => 'Scam or fraud';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportSubmitted => 'Thanks. Our team will review this post.';

  @override
  String get blockUserAction => 'Block this pro';

  @override
  String get blockUserConfirmTitle => 'Block this pro?';

  @override
  String get blockUserConfirmBody =>
      'You won\'t see their posts in your feed anymore. You can unblock them from Settings.';

  @override
  String get blockUserDone => 'Pro blocked';

  @override
  String get blockedUsersTitle => 'Blocked users';

  @override
  String get blockedUsersEmpty => 'You haven\'t blocked anyone.';

  @override
  String get commonUnblock => 'Unblock';

  @override
  String get commonBlock => 'Block';

  @override
  String get settingsPrivacySection => 'Privacy & security';

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get legalTerms => 'Terms of Service';

  @override
  String get settingsAbout => 'About this app';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get authAgreeNotice => 'By continuing you agree to our';

  @override
  String get paywallPerkSnap => 'Quote from a photo in seconds';

  @override
  String get paywallPerkMagicLink => 'Send a magic link to collect photos';

  @override
  String get paywallPerkUnlimited => 'Unlimited jobs, photos, and receipts';

  @override
  String get paywallPerkSync => 'Sync across all your devices';

  @override
  String get paywallHeadline => 'Choose the plan that grows your business';

  @override
  String get paywallSubhead => 'Start with a 7-day free trial. Cancel anytime.';

  @override
  String get paywallPerMonth => '/mo';

  @override
  String get paywallAutoRenew => 'Auto-renewable monthly subscription';

  @override
  String get paywallPerYear => '/yr';

  @override
  String paywallYearlyPerMonth(String price) {
    return 'About $price/mo';
  }

  @override
  String paywallYearlySave(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallAutoRenewYearly => 'Auto-renewable yearly subscription';

  @override
  String get paywallPlanLengthYearly => 'Auto-renewing yearly subscription';

  @override
  String get paywallProTagline => 'Run your jobs like a pro';

  @override
  String get paywallWorkforceTagline => 'Let AI run your phone line';

  @override
  String get paywallEverythingInPro => 'Everything in Pro, plus:';

  @override
  String get paywallMostPopular => 'Most popular';

  @override
  String get paywallContinue => 'Start free trial';

  @override
  String get paywallSelectPlan => 'Select';

  @override
  String get paywallSelected => 'Selected';

  @override
  String get paywallRestored => 'Purchases restored';

  @override
  String get paywallNothingToRestore => 'No previous purchases found';

  @override
  String get postGuidelinesNotice =>
      'By posting you agree to our Community Guidelines';

  @override
  String get profileDeleteLocalDone =>
      'Your account and local data were deleted.';

  @override
  String get paywallChoosePlan => 'Choose your plan';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallYearly => 'Yearly';

  @override
  String get paywallTierPro => 'Pro';

  @override
  String get paywallTierWorkforce => 'Workforce';

  @override
  String get paywallBestValue => 'Best value';

  @override
  String get paywallPurchaseFailed =>
      'The purchase didn\'t go through. You were not charged.';

  @override
  String get paywallLegalDisclosure =>
      'Subscriptions renew automatically for the same price and length unless canceled at least 24 hours before the current period ends. Payment is charged to your store account on confirmation, and your account is charged for renewal within 24 hours before the period ends. Manage or cancel anytime in your account settings.';

  @override
  String get paywallHaveCode => 'Have a code?';

  @override
  String get settingsRestorePurchases => 'Restore purchases';

  @override
  String get jobAddress => 'Address';

  @override
  String get jobMarkDone => 'Mark done';

  @override
  String get jobCreateInvoice => 'Create invoice';

  @override
  String get jobViewInvoice => 'View invoice';

  @override
  String get jobViewEstimate => 'View estimate';

  @override
  String get jobDraftInvoiceTitle => 'This job already has a draft invoice';

  @override
  String jobDraftInvoiceBody(String amount) {
    return '$amount, not sent yet. Open it to finish it, or create another if this is a separate bill.';
  }

  @override
  String get jobDraftInvoiceOpen => 'Open the draft';

  @override
  String get jobDraftInvoiceNew => 'Create another invoice';

  @override
  String jobInvoiceRow(String number) {
    return 'Invoice $number';
  }

  @override
  String get customerText => 'Text';

  @override
  String get estimateDeleteConfirm =>
      'Delete this estimate? This can\'t be undone.';

  @override
  String get estimateViewJob => 'View linked job';

  @override
  String get estimateSaved => 'Estimate saved';

  @override
  String get commonShare => 'Share';

  @override
  String get invoiceSaved => 'Invoice saved';

  @override
  String get invoiceCreatedOn => 'Created';

  @override
  String get invoiceSentOn => 'Sent';

  @override
  String get invoicePaidOn => 'Paid';

  @override
  String get commonExportCsv => 'Export CSV';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonSearchHint => 'Search';

  @override
  String get apptRescheduled => 'Appointment rescheduled';

  @override
  String get threadFallbackName => 'Customer';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get errorNetwork => 'Connection problem. Please try again.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorServer =>
      'Something went wrong on our end. Please try again.';

  @override
  String get errorUnauthorized => 'Please sign in again.';

  @override
  String get errorForbidden => 'You don\'t have access to that.';

  @override
  String get errorConflict =>
      'That was changed somewhere else. Pull to refresh.';

  @override
  String get errorSlotTaken => 'That time is already booked. Pick another one.';

  @override
  String get errorStorage => 'Couldn\'t save on this device. Please try again.';

  @override
  String get feedBefore => 'Before';

  @override
  String get feedAfter => 'After';

  @override
  String get feedSending => 'Sending';

  @override
  String get feedLocalPro => 'Local pro';

  @override
  String feedProNumber(String id) {
    return 'Pro #$id';
  }

  @override
  String get commentYou => 'You';

  @override
  String get commentDeleteTitle => 'Delete comment?';

  @override
  String get commentDeleteBody => 'This comment will be removed for everyone.';

  @override
  String get scheduleYourPro => 'Your pro';

  @override
  String get jobCapReached =>
      'You\'ve reached the free limit of 50 jobs. Create an account to keep going.';

  @override
  String get feedShareFallback => 'Check out this local work';

  @override
  String get categoryCleaning => 'Cleaning';

  @override
  String get categoryPlumbing => 'Plumbing';

  @override
  String get categoryElectrical => 'Electrical';

  @override
  String get categoryPainting => 'Painting';

  @override
  String get categoryLandscaping => 'Landscaping';

  @override
  String get categoryHandyman => 'Handyman';

  @override
  String get categoryMoving => 'Moving';

  @override
  String get categoryHvac => 'HVAC';

  @override
  String get categoryRoofing => 'Roofing';

  @override
  String get categoryFlooring => 'Flooring';

  @override
  String get categoryAppliances => 'Appliances';

  @override
  String get categoryPestControl => 'Pest control';

  @override
  String get calendarTitle => 'Schedule';

  @override
  String get calendarEmpty =>
      'Nothing scheduled yet. Add a date to a job and it shows up here.';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarThisWeek => 'This week';

  @override
  String get calendarLater => 'Later';

  @override
  String get calendarUnscheduled => 'No date yet';

  @override
  String get scheduleStatToday => 'Today';

  @override
  String get scheduleTimeBlocked => 'Time blocked off';

  @override
  String get scheduleTimeUnblocked => 'Time freed up';

  @override
  String get scheduleSelectJobs => 'Select jobs';

  @override
  String get scheduleMarkDone => 'Mark done';

  @override
  String scheduleSelected(int count) {
    return '$count selected';
  }

  @override
  String get scheduleStatWeek => 'This week';

  @override
  String get scheduleStatUnscheduled => 'Unscheduled';

  @override
  String get scheduleStatNext => 'Next up';

  @override
  String get scheduleEmptyTitle => 'This day is open';

  @override
  String get scheduleEmptyMessage =>
      'No jobs or appointments scheduled. Add one or set your availability so customers can book.';

  @override
  String get scheduleAddJob => 'New job';

  @override
  String get scheduleSetAvailability => 'Set availability';

  @override
  String get apptRate => 'Rate your pro';

  @override
  String get apptYourRating => 'Your rating';

  @override
  String get apptRateTitle => 'How did it go?';

  @override
  String get apptRateComment => 'Add a comment (optional)';

  @override
  String get apptRateSubmit => 'Submit review';

  @override
  String get apptRated => 'Thanks for your review!';

  @override
  String get dashPaidWeek => 'Paid this week';

  @override
  String get dashOutstanding => 'Outstanding';

  @override
  String get dashGetStarted => 'Get started';

  @override
  String get dashStepCustomer => 'Add your first customer';

  @override
  String get dashStepJob => 'Create your first job';

  @override
  String get dashStepEstimate => 'Snap a photo estimate';

  @override
  String get commonUndo => 'Undo';

  @override
  String get lockTitle => 'Hometown Workforce is locked';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get settingsAppLock => 'Biometric unlock';

  @override
  String get settingsAppLockFailed => 'Couldn\'t verify. App lock unchanged.';

  @override
  String get bookingConfirmedTitle => 'You\'re booked!';

  @override
  String get bookingConfirmedBody => 'Your appointment is confirmed.';

  @override
  String bookingConfirmedWith(String name) {
    return 'Your appointment with $name is confirmed.';
  }

  @override
  String get bookingViewAppointment => 'View appointment';

  @override
  String get bookingKeepChatting => 'Keep chatting';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsEmptyTitle => 'No projects yet';

  @override
  String get projectsEmptyBody =>
      'Group work that takes several visits, like a backyard refresh, into one plan you can book step by step.';

  @override
  String get projectsNew => 'New project';

  @override
  String get projectsActive => 'Active';

  @override
  String get projectsClosed => 'Closed';

  @override
  String projectsJobsProgress(int done, int total) {
    return '$done of $total jobs';
  }

  @override
  String projectsNextVisit(String label) {
    return 'Next: $label';
  }

  @override
  String get projectStepBook => 'Book';

  @override
  String get projectStepMarkDone => 'Mark done';

  @override
  String get projectStepReopen => 'Mark as planned';

  @override
  String get projectStepRemove => 'Remove step';

  @override
  String get projectAddStep => 'Add step';

  @override
  String get projectStepHint => 'Step title';

  @override
  String get projectClose => 'Close project';

  @override
  String get projectReopen => 'Reopen project';

  @override
  String get projectDelete => 'Delete project';

  @override
  String get projectDeleteConfirm =>
      'Delete this project? Booked appointments stay on your schedule.';

  @override
  String get projectStepLinked => 'Appointment linked to your project.';

  @override
  String get projectDescribeLabel => 'What do you want to get done?';

  @override
  String get projectDescribeHint => 'e.g. refresh my backyard before summer';

  @override
  String get projectGeneratePlan => 'Generate plan';

  @override
  String get projectPlanSteps => 'Plan';

  @override
  String get projectTitleLabel => 'Project name';

  @override
  String get projectCreate => 'Create project';

  @override
  String get jobOnMyWay => 'On my way';

  @override
  String jobOnMyWayMessage(String name) {
    return 'Hi $name! I\'m on my way to your place now. See you soon. (Sent from Hometown Workforce)';
  }

  @override
  String get messagesAnonTitle => 'Sign in to message customers';

  @override
  String get messagesAnonBody =>
      'Customer conversations need an account so replies reach you anywhere.';

  @override
  String get socialAnonTitle => 'Sign in to share your work';

  @override
  String get socialAnonBody =>
      'Create a free account to post finished jobs and build your local reputation.';

  @override
  String get authSignInCta => 'Sign in or create account';

  @override
  String get feedEmptyCta => 'Find a pro';

  @override
  String get threadSearchHint => 'Search conversations';

  @override
  String get threadSortLabel => 'Sort';

  @override
  String get threadSortRecent => 'Recent activity';

  @override
  String get threadSortCreated => 'Newest first';

  @override
  String get threadSortAppointment => 'Next appointment';

  @override
  String get threadFilterAppointments => 'Active jobs';

  @override
  String get threadYouPrefix => 'You: ';

  @override
  String get threadNoMessages => 'No messages yet';

  @override
  String threadApptOn(String date) {
    return 'Appointment $date';
  }

  @override
  String threadSearchEmpty(String query) {
    return 'No conversations match “$query”';
  }

  @override
  String get estimatorTakePhoto => 'Take a photo';

  @override
  String get estimatorFromGallery => 'Choose from gallery';

  @override
  String get estimateLivePrices => 'Live prices';

  @override
  String get estimateApproxPrice => 'Est.';

  @override
  String get calendarDayEmpty => 'Nothing scheduled for this day.';

  @override
  String get scheduleDayEmpty =>
      'No appointments this day. Tap search to book a pro.';

  @override
  String get estimatorConvertToJob => 'Convert to job';

  @override
  String get estimatorUseInJob => 'Use in this job';

  @override
  String get estimatorConvertedToJob => 'Saved as a job';

  @override
  String get estimatorMarkupHint => 'Materials pickup fee';

  @override
  String get estimatorRefine => 'Refine estimate';

  @override
  String get estimatorYourAnswer => 'Your answer';

  @override
  String get commonAll => 'All';

  @override
  String get invoiceFilterOutstanding => 'Outstanding';

  @override
  String get invoiceFilterPaid => 'Paid';

  @override
  String get invoiceFilterDraft => 'Draft';

  @override
  String get invoiceSearchHint => 'Search by client, job, or amount';

  @override
  String get invoiceStatOverdue => 'Overdue';

  @override
  String get invoiceStatAvgDays => 'Avg days to pay';

  @override
  String invoiceStatDays(int days) {
    return '${days}d';
  }

  @override
  String get invoiceActionResend => 'Resend to client';

  @override
  String get invoiceActionDuplicate => 'Duplicate';

  @override
  String get invoiceActionDelete => 'Delete invoice';

  @override
  String get invoiceActionCopyNumber => 'Copy invoice #';

  @override
  String get invoiceDeleted => 'Invoice deleted';

  @override
  String get invoiceDuplicated => 'Draft copy created';

  @override
  String get invoiceNumberCopied => 'Invoice number copied';

  @override
  String get invoiceDeleteConfirmTitle => 'Delete this invoice?';

  @override
  String get invoiceDeleteConfirmBody =>
      'This permanently removes the invoice. This can\'t be undone.';

  @override
  String invoiceOverdueDays(int days) {
    return '${days}d overdue';
  }

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortAmountHigh => 'Amount: high to low';

  @override
  String get sortAmountLow => 'Amount: low to high';

  @override
  String get sortMilesHigh => 'Distance: long to short';

  @override
  String get sortMilesLow => 'Distance: short to long';

  @override
  String get sortBy => 'Sort by';

  @override
  String get commonDelete => 'Delete';

  @override
  String get invoiceStep1 => 'Pick a customer and add line items';

  @override
  String get invoiceStep2 => 'Send the invoice in one tap';

  @override
  String get invoiceStep3 => 'Get paid and track it here';

  @override
  String get invoiceEditTitle => 'Edit invoice';

  @override
  String get invoiceBillTo => 'Bill to';

  @override
  String get invoicePickCustomer => 'Choose a customer';

  @override
  String get invoiceNoCustomer => 'No customer linked';

  @override
  String invoiceAddCustomer(String name) {
    return 'Add \"$name\"';
  }

  @override
  String get invoiceAddCustomerNew => 'Add new customer';

  @override
  String get invoiceLineItems => 'Details';

  @override
  String get invoiceAddLine => 'Add line item';

  @override
  String get invoiceAddService => 'Service';

  @override
  String get invoiceAddProduct => 'Product';

  @override
  String get invoiceLineDesc => 'Description';

  @override
  String get invoiceLineQty => 'Qty';

  @override
  String get invoiceLineUnitPrice => 'Unit price';

  @override
  String get invoiceImportEstimate => 'Import from estimate';

  @override
  String get invoiceImportEstimateTitle => 'Choose an estimate';

  @override
  String get invoiceSubtotal => 'Subtotal';

  @override
  String get invoiceDiscount => 'Discount';

  @override
  String get invoiceTax => 'Tax';

  @override
  String get invoiceTaxRate => 'Tax rate %';

  @override
  String get invoiceGrandTotal => 'Total';

  @override
  String get invoiceNotes => 'Notes';

  @override
  String get invoiceNotesHint => 'Payment terms, thank-you note, etc.';

  @override
  String get invoiceDueDate => 'Due date';

  @override
  String get invoiceSetDueDate => 'Set due date';

  @override
  String get invoiceNoLines => 'Add at least one line item to bill.';

  @override
  String get invoiceLineKindService => 'Service';

  @override
  String get invoiceLineKindProduct => 'Product';

  @override
  String get invoiceNoEstimates => 'No estimates to import yet.';

  @override
  String get jobsSearchHint => 'Search jobs';

  @override
  String get jobFilterActive => 'In progress';

  @override
  String get jobFilterScheduled => 'Scheduled';

  @override
  String get jobFilterDone => 'Completed';

  @override
  String get listNoMatches => 'No matches';

  @override
  String get feedNoCommentsYet => 'Be the first to comment';

  @override
  String get contractorNoReviews => 'No reviews yet';

  @override
  String get projectLoadError => 'Couldn\'t load this project. Pull to retry.';

  @override
  String get estimatesSearchHint => 'Search estimates';

  @override
  String get projectsSearchHint => 'Search projects';

  @override
  String get receiptsSearchHint => 'Search receipts';

  @override
  String get mileageSearchHint => 'Search mileage';

  @override
  String get customersSearchHint => 'Search customers';

  @override
  String get commonThisMonth => 'This month';

  @override
  String get commonAllTime => 'All time';

  @override
  String get filterThisWeek => 'This week';

  @override
  String get filterThisYear => 'This year';

  @override
  String get estimatorLaborOnly =>
      'Labor only. No itemized materials for this job.';

  @override
  String get estimateApproxNote =>
      'Estimated prices. Check them at your supplier.';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get commonEdit => 'Edit';

  @override
  String get estimateUnitPrice => 'Unit price';

  @override
  String get estimateQuantity => 'Quantity';

  @override
  String get estimateEditMaterial => 'Edit material';

  @override
  String get customerLifetimeValue => 'Lifetime value';

  @override
  String get customerCompletedJobs => 'Completed';

  @override
  String get customerActiveJobs => 'Active';

  @override
  String get customerMapAction => 'Map';

  @override
  String get feedAllCaughtUp => 'You\'re all caught up';

  @override
  String get contractorStatRating => 'Rating';

  @override
  String get contractorStatReviews => 'Reviews';

  @override
  String get contractorStatProjects => 'Projects';

  @override
  String get estimateEach => '/ea';

  @override
  String get estimateIncludeMaterials => 'Include materials in quote';

  @override
  String get threadAssistant => 'Assistant';

  @override
  String get threadYou => 'You';

  @override
  String get threadCustomer => 'Customer';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get dateNextWeek => 'Next week';

  @override
  String get datePick => 'Pick a date';

  @override
  String get jobCardEstimatedPrice => 'Estimated Price';

  @override
  String get jobCardTravelTime => 'Travel Time';

  @override
  String get jobCardLocationOff => 'Turn on location';

  @override
  String get jobCardStartTime => 'Start Time';

  @override
  String get jobCardLastMessage => 'Last Message';

  @override
  String jobCardJobsCount(int count) {
    return '$count jobs';
  }

  @override
  String get threadAiAnswering => 'AI is replying for you';

  @override
  String get invoiceNumber => 'Invoice';

  @override
  String get invoiceFrom => 'From';

  @override
  String get invoiceServiceRendered => 'Service rendered';

  @override
  String get chatActionAppointmentConfirmed => 'Appointment booked';

  @override
  String get chatActionViewAppointment => 'View appointment';

  @override
  String get chatActionProposedTime => 'Proposed time';

  @override
  String get chatActionAccept => 'Accept';

  @override
  String get chatActionPickAnother => 'Pick another';

  @override
  String get chatActionQuoteReady => 'Estimate ready';

  @override
  String get chatActionViewQuote => 'Review estimate';

  @override
  String get chatActionPhotoRequested => 'Photos needed';

  @override
  String get chatActionAddPhotos => 'Add photos';

  @override
  String get chatActionPaymentReady => 'Payment ready';

  @override
  String get chatActionPayNow => 'View invoice';

  @override
  String get chatActionDecisionNeeded => 'Your input needed';

  @override
  String get threadFilterArchived => 'Archived';

  @override
  String get threadArchive => 'Archive';

  @override
  String get threadUnarchive => 'Unarchive';

  @override
  String get threadArchived => 'Conversation archived';

  @override
  String get threadUnarchived => 'Conversation restored';

  @override
  String get gateSignInTitle => 'Sign in to continue';

  @override
  String get gateSignInBody =>
      'Create a free account to use this feature and sync across devices.';

  @override
  String get gateSignInCta => 'Sign in';

  @override
  String get gateTier1Title => 'Unlock with Pro';

  @override
  String get gateTier1Body =>
      'This is a Pro feature. Get the photo estimator, magic links and more.';

  @override
  String get gateTier1Cta => 'See plans';

  @override
  String get gateTier2Title => 'Unlock with Workforce';

  @override
  String get gateTier2Body =>
      'Your business line, auto-replies, and earnings tools come with Workforce (US only).';

  @override
  String get gateTier2Cta => 'Upgrade to Workforce';

  @override
  String get gateLockedBadge => 'Premium';

  @override
  String get viewingAsConsumer => 'Viewing as a customer';

  @override
  String get backToMyWork => 'Back to my work';

  @override
  String get trackTitle => 'On the way';

  @override
  String get trackShareLocation => 'Share my location';

  @override
  String get trackStopSharing => 'Stop sharing';

  @override
  String get trackArrived => 'Arrived';

  @override
  String trackEtaMinutes(int min) {
    return '$min min away';
  }

  @override
  String get trackArrivingNow => 'Arriving now';

  @override
  String get trackProOnTheWay => 'Your pro is on the way';

  @override
  String get trackWaitingForPro => 'Waiting for your pro to start sharing…';

  @override
  String get trackNotSharingYet =>
      'Your pro isn\'t sharing their location yet. It will appear here as soon as they do.';

  @override
  String get trackGoBack => 'Go back';

  @override
  String get trackLocationDenied =>
      'Location permission is needed to share your position.';

  @override
  String get trackEnRouteCustomer => 'Your pro is heading to you';

  @override
  String get trackNotificationTitle => 'Sharing your live location';

  @override
  String get trackNotificationText =>
      'Your customer can see you on the way. Tap Arrived or Stop to end.';

  @override
  String get trackNotificationChannel => 'Live trip sharing';

  @override
  String get trackProSharing => 'Sharing your live location';

  @override
  String get trackProStartHint =>
      'Let your customer watch you arrive in real time.';

  @override
  String get trackProSharingHint =>
      'Keeps sharing even if you lock your phone. Tap Arrived when you get there.';

  @override
  String get trackDestinationLabel => 'Heading to';

  @override
  String get trackStartRoute => 'Start route';

  @override
  String get trackConnecting => 'Connecting…';

  @override
  String get trackConnectingLocation => 'Connecting to your location…';

  @override
  String trackInDistance(String distance) {
    return 'In $distance';
  }

  @override
  String get trackArriveAtDestination => 'Arrive at your destination';

  @override
  String get trackOpenInMaps => 'Navigate in Google Maps';

  @override
  String get trackClose => 'Close';

  @override
  String get paywallTier2Title => 'Get your business line';

  @override
  String get paywallPerkBusinessLine =>
      'A dedicated business number that texts customers for you';

  @override
  String get paywallPerkAutoReply =>
      'Replies, books jobs and confirms on its own, 24/7';

  @override
  String get paywallPerkEarnings =>
      'Earnings dashboard, invoicing, and payouts';

  @override
  String get paywallPerkReferrals => 'Priority support for your business';

  @override
  String get paywallTier2UsOnly =>
      'Workforce is available to US-based pros only.';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsToday => 'Today';

  @override
  String get earningsWeek => 'This week';

  @override
  String get earningsMonth => 'This month';

  @override
  String get earningsYear => 'This year';

  @override
  String get earningsAllTime => 'All time';

  @override
  String get earningsPaid => 'Paid';

  @override
  String get earningsOutstanding => 'Outstanding';

  @override
  String earningsJobsPaid(int count) {
    return '$count paid invoices';
  }

  @override
  String get earningsEmpty => 'No earnings yet. Paid invoices show up here.';

  @override
  String get earningsAvgInvoice => 'Avg invoice';

  @override
  String get referralsTitle => 'Invite a pro';

  @override
  String get referralsBody =>
      'Share your code and invite a pro you trust to Hometown Workforce.';

  @override
  String referralsReward(int referredDays, int rewardDays, int maxRewards) {
    return 'They get $referredDays days of Workforce free. You get $rewardDays days free for each one who subscribes, up to $maxRewards.';
  }

  @override
  String referralsProgress(int successful, int pending) {
    return '$successful subscribed · $pending pending';
  }

  @override
  String get referralsYourCode => 'Your code';

  @override
  String get referralsShare => 'Share invite';

  @override
  String get referralsCopied => 'Code copied';

  @override
  String get referralsScanTitle => 'Scan to join';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navReferrals => 'Invite a pro';

  @override
  String get promoRedeemRow => 'Redeem a code';

  @override
  String get promoRedeemTitle => 'Redeem a promo code';

  @override
  String get promoRedeemHint => 'Enter code';

  @override
  String get promoRedeemAction => 'Redeem';

  @override
  String get promoRedeemSignInFirst => 'Sign in first to redeem a code.';

  @override
  String promoRedeemSuccess(int days) {
    return '$days free days of Workforce added!';
  }

  @override
  String get feedbackRow => 'Send feedback';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackTypeBug => 'Bug';

  @override
  String get feedbackTypeSuggestion => 'Suggestion';

  @override
  String get feedbackHint => 'Describe what happened or what you\'d like';

  @override
  String get feedbackAttach => 'Attach screenshot';

  @override
  String get feedbackAttached => 'Screenshot attached';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Thanks! Your feedback was sent.';

  @override
  String get feedbackFailed =>
      'Could not send your feedback. Please try again.';

  @override
  String get leadTimeLabel => 'Minimum booking notice';

  @override
  String get leadTimeHelp => 'How far ahead customers must schedule';

  @override
  String get leadTimeDefault => 'Default (4 business days)';

  @override
  String leadTimeHours(int hours) {
    return '$hours hours';
  }

  @override
  String leadTimeDays(int days) {
    return '$days days';
  }

  @override
  String get leadTimeOneDay => '1 day';

  @override
  String get magicLinkScan => 'Scan to upload photos';

  @override
  String get onboardingProfileTitle => 'Set up your work';

  @override
  String get onboardingProfileBody =>
      'This helps estimate jobs accurately. You can change it anytime.';

  @override
  String get onboardingHourlyRate => 'Your hourly rate';

  @override
  String get onboardingTrades => 'What do you do?';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get tradePainting => 'Painting';

  @override
  String get tradePlumbing => 'Plumbing';

  @override
  String get tradeElectrical => 'Electrical';

  @override
  String get tradeLandscaping => 'Landscaping';

  @override
  String get tradeHandyman => 'Handyman';

  @override
  String get tradeCleaning => 'Cleaning';

  @override
  String get tradeCarpentry => 'Carpentry';

  @override
  String get tradeHvac => 'HVAC';

  @override
  String get tradeRoofing => 'Roofing';

  @override
  String get tradeFlooring => 'Flooring';

  @override
  String get notifSettingsTitle => 'Notifications';

  @override
  String get notifChannels => 'What you\'re notified about';

  @override
  String get notifQuietHours => 'Quiet hours';

  @override
  String get notifQuietHoursBody =>
      'Hold notifications outside your hours and deliver them when your day starts. Nothing is lost. Job alarms and live job updates still come through.';

  @override
  String get notifQuietFrom => 'From';

  @override
  String get notifQuietTo => 'To';

  @override
  String get notifQuietFollowsHours => 'Follow my working hours';

  @override
  String get notifQuietFollowsHoursBody =>
      'From an hour after you finish to an hour before you start, from the hours you set in Availability.';

  @override
  String get notifChMessages => 'Messages';

  @override
  String get notifChAppointments => 'Appointments';

  @override
  String get notifChAlarms => 'Pre-job alarms';

  @override
  String get notifChAiActions => 'Auto actions';

  @override
  String get notifChSocial => 'Social';

  @override
  String get notifChAccount => 'Account';

  @override
  String get notifChDigest => 'Weekly digest';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get socialTabPortfolio => 'Portfolio';

  @override
  String get socialTabFeed => 'Feed';

  @override
  String get socialTabLeaderboard => 'Leaderboard';

  @override
  String get leaderboardTitle => 'Local leaderboard';

  @override
  String get leaderboardBody =>
      'Top pros in your area by completed jobs, response time, and rating.';

  @override
  String get leaderboardYourRank => 'Your standing';

  @override
  String leaderboardJobsDone(int count) {
    return '$count jobs completed';
  }

  @override
  String get leaderboardComingSoon =>
      'Rankings unlock as more pros join your area.';

  @override
  String get leaderboardThisMonth => 'This month';

  @override
  String get conflictTitle => 'Your change was overwritten';

  @override
  String get conflictBody =>
      'Someone updated this from another device. Reapply your edit on top, or discard it.';

  @override
  String get conflictReapply => 'Reapply mine';

  @override
  String get conflictDiscard => 'Discard';

  @override
  String get conflictReapplied => 'Your edit was reapplied';

  @override
  String get settingsClearData => 'Clear local data';

  @override
  String get settingsClearDataConfirm =>
      'This removes all jobs, customers, messages, and other data stored on this device. Data synced to your account stays safe and re-downloads when you sign in. Continue?';

  @override
  String get settingsClearDataDone => 'Local data cleared';

  @override
  String get settingsClearDataFailed =>
      'Couldn\'t clear local data. Please try again.';

  @override
  String get leaderboardStatThisMonth => 'This month';

  @override
  String get leaderboardStatLifetime => 'Lifetime jobs';

  @override
  String get leaderboardStatRating => 'Avg rating';

  @override
  String get leaderboardStatResponse => 'Response';

  @override
  String get splashTagline => 'The pocket toolkit for home-service pros';

  @override
  String get invoicePdfTitle => 'INVOICE';

  @override
  String get invoicePdfBillTo => 'BILL TO';

  @override
  String get invoicePdfIssued => 'Issued';

  @override
  String get invoicePdfDue => 'Due';

  @override
  String get invoicePdfStatus => 'Status';

  @override
  String get invoicePdfSubtotal => 'Subtotal';

  @override
  String get invoicePdfDiscount => 'Discount';

  @override
  String get invoicePdfTax => 'Tax';

  @override
  String get invoicePdfTotal => 'Total';

  @override
  String get invoicePdfNotes => 'NOTES';

  @override
  String invoicePdfFooterThankYou(String business) {
    return 'Thank you for your business · $business';
  }

  @override
  String get estimatePdfTitle => 'ESTIMATE';

  @override
  String get estimatePdfPreparedFor => 'PREPARED FOR';

  @override
  String get estimatePdfIssued => 'Issued';

  @override
  String get estimatePdfStatus => 'Status';

  @override
  String get estimatePdfScopeOfWork => 'SCOPE OF WORK';

  @override
  String get estimatePdfMaterials => 'Materials & supplies';

  @override
  String get estimatePdfLabor => 'Labor';

  @override
  String get estimatePdfEstimatedTotal => 'Estimated total';

  @override
  String get estimatePdfDisclaimer =>
      'This is an estimate. Final pricing may vary with scope and site conditions. Materials, labor, and a standard service fee are included in the total above.';

  @override
  String estimatePdfFooterPreparedBy(String business) {
    return 'Prepared by $business · Hometown Workforce';
  }

  @override
  String get ratePromptTitle => 'Enjoying Hometown Workforce?';

  @override
  String get ratePromptBody => 'A quick rating helps more pros find the app.';

  @override
  String get ratePromptRate => 'Rate it';

  @override
  String get ratePromptNever => 'Don\'t show again';

  @override
  String get ratePromptLater => 'Later';

  @override
  String get notifNudgeText =>
      'Notifications are off, so you could miss new texts and jobs.';

  @override
  String get notifNudgeEnable => 'Turn on';

  @override
  String get threadFilterNoAppt => 'Pending jobs';

  @override
  String get threadFilterCompleted => 'Completed';

  @override
  String get threadFilterSms => 'SMS';

  @override
  String get threadFilterPinned => 'Pinned';

  @override
  String get threadSortName => 'Name';

  @override
  String get threadSortFirstAppt => 'First appointment';

  @override
  String get threadSortLastAppt => 'Last appointment';

  @override
  String get threadSortAsc => 'Ascending';

  @override
  String get threadSortDesc => 'Descending';

  @override
  String blockedProLabel(String id) {
    return 'Pro #$id';
  }

  @override
  String get estimateDeleted => 'Estimate deleted';

  @override
  String get menuSupportEmail => 'Write to us: support@wfskills.com';

  @override
  String get selfBookHint =>
      'Text this number from your own phone to book jobs. The assistant knows it\'s you.';

  @override
  String get messengerSelfBook => 'Book my own job by text';

  @override
  String get selfBookDraft =>
      'Book [service] for [client name] on [day] at [time], \$[price]';

  @override
  String get phoneSelfBookTitle => 'Book your own jobs by text';

  @override
  String get phoneSelfBookBody =>
      'Text your business line from your personal phone and the assistant recognizes you: no customer questions, no minimum notice, straight onto your schedule. Try: \"Book a gutter cleaning for Anna Perez on Friday at 9am, \$150\".';

  @override
  String get navAgenda => 'Schedule';

  @override
  String get commonSearch => 'Search';

  @override
  String get scheduleSearchHint => 'Search jobs, address, notes';

  @override
  String get scheduleFilterAll => 'All';

  @override
  String get scheduleOverlapBadge => 'Overlaps';

  @override
  String scheduleOverlapWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs overlap',
      one: '1 job overlaps another',
    );
    return '$_temp0';
  }

  @override
  String scheduleEndsAt(String time) {
    return 'ends $time';
  }

  @override
  String get jobDuration => 'Duration';

  @override
  String get jobDuration1h => '1 hour';

  @override
  String get jobDuration2h => '2 hours';

  @override
  String get jobDurationHalfDay => 'Half day';

  @override
  String get jobDurationFullDay => 'Full day';

  @override
  String get jobDurationCustom => 'Custom';

  @override
  String get scheduleOverlapView => 'View';

  @override
  String get scheduleOverlapShowAll => 'Show all';

  @override
  String get clientSheetTitle => 'Customer & jobs';

  @override
  String get clientSheetViewCustomer => 'View customer';

  @override
  String get clientSheetNoPhone => 'No phone number on this conversation';

  @override
  String get clientSheetNoJobs => 'No jobs on this conversation yet';

  @override
  String get clientSheetNoTime => 'No time set';

  @override
  String get clientSheetNotSynced =>
      'This job hasn\'t reached this phone yet. It becomes editable here once it syncs.';

  @override
  String get customerViewTitle => 'What the customer sees';

  @override
  String get customerViewLaborOnly => 'They buy the materials';

  @override
  String get customerViewWithMaterials => 'We pick up the materials';

  @override
  String customerViewPickupNote(int pct) {
    return 'The difference is the materials plus $pct% for the trip.';
  }

  @override
  String get howToGuideButton => 'How To Guide';

  @override
  String get howToGuideTitle => 'How this job gets done';

  @override
  String get howToGuideEmpty => 'Fill in the job, then tap How To Guide.';

  @override
  String get howToGuideBreakdown => 'How the price was worked out';

  @override
  String get howToGuidePriceApplied => 'Estimate updated';

  @override
  String get howToGuideNeedMore => 'Add a bit more detail and try again.';

  @override
  String get howToGuideFailed =>
      'Couldn\'t write the guide. Try again in a moment.';

  @override
  String get addOnsTitle => 'Add-ons';

  @override
  String get addOnsSubtitle => 'Turn on what your business needs.';

  @override
  String get addOnsEmpty => 'No add-ons are available yet.';

  @override
  String get addOnsLoadFailed =>
      'Couldn\'t load the add-ons. Pull to try again.';

  @override
  String get addOnsFree => 'Free';

  @override
  String addOnsPerMonth(String price) {
    return '$price a month';
  }

  @override
  String addOnsCreditsIncluded(String credits) {
    return '$credits credits a month included';
  }

  @override
  String get addOnsTurnOn => 'Turn on';

  @override
  String get addOnsTurnOff => 'Turn off';

  @override
  String get addOnsOn => 'On';

  @override
  String get addOnsSubscribe => 'Subscribe';

  @override
  String get addOnsIncludedInPlan => 'Included in your plan';

  @override
  String get addOnsEveryAccount => 'Every account';

  @override
  String get addOnsPartOfPro => 'Part of Pro';

  @override
  String get addOnsPartOfWorkforce => 'Part of Workforce';

  @override
  String get addOnsSeePlans => 'See plans';

  @override
  String addOnsTurnedOn(String name) {
    return '$name is on.';
  }

  @override
  String addOnsTurnedOff(String name) {
    return '$name is off.';
  }

  @override
  String get addOnsActionFailed => 'That didn\'t work. Try again in a moment.';

  @override
  String addOnsNeedsSubscription(String name) {
    return '$name needs a subscription. You can subscribe on the web.';
  }

  @override
  String get settingsAddOns => 'Add-ons';

  @override
  String get forcedUpdateTitle => 'Update Hometown';

  @override
  String get forcedUpdateBody =>
      'This version of the app no longer works. Update it to keep going.';

  @override
  String get forcedUpdateAction => 'Update';

  @override
  String get assistantUnavailableTitle => 'The assistant is off';

  @override
  String get assistantUnavailableBody =>
      'This install has no assistant. You can still do this by hand.';

  @override
  String get featureLockedTitle => 'Not included in your plan';

  @override
  String get featureLockedBody => 'Open the Add-ons to see what turns this on.';

  @override
  String get featureLockedAction => 'See add-ons';

  @override
  String get referJobCommission => 'Your commission';

  @override
  String referJobCommissionValue(String percent) {
    return '$percent% of the job';
  }

  @override
  String get referJobCommissionHint =>
      'The pro who takes the job pays you this once their invoice is paid.';

  @override
  String referralInboxCommission(String percent) {
    return 'Asks $percent% of what you\'re paid';
  }

  @override
  String get referralInboxNoCommission => 'No commission';

  @override
  String get settlementsTitle => 'Referral payments';

  @override
  String settlementsYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String settlementsOwedToYou(String amount) {
    return 'You\'re owed $amount';
  }

  @override
  String settlementsDue(String date) {
    return 'Due $date';
  }

  @override
  String settlementsSettled(String date) {
    return 'Settled $date';
  }

  @override
  String get settlementsPay => 'Pay in the portal';

  @override
  String get settlementsOpenPortal => 'Open in the portal';

  @override
  String get settingsProposeService => 'Propose a service';

  @override
  String get settingsProposeServiceHint => 'A service we don\'t price yet';

  @override
  String get settingsApiKey => 'Personal API key';

  @override
  String get settingsApiKeyHint => 'Create and revoke it in the portal';

  @override
  String get proposeServiceTitle => 'Propose a service';

  @override
  String get proposeServiceIntro =>
      'Tell us a service you offer that we don\'t price yet. We set its price for your area and email you when it\'s live.';

  @override
  String get proposeServiceLoadFailed =>
      'We couldn\'t load the form. Check your connection and try again.';

  @override
  String get proposeServiceName => 'Service name';

  @override
  String get proposeServiceNameHint => 'Gutter guard install';

  @override
  String get proposeServiceNameRequired => 'Name the service.';

  @override
  String get proposeServiceTrade => 'Trade';

  @override
  String get proposeServiceTradeRequired => 'Pick the trade it belongs to.';

  @override
  String get proposeServiceUnit => 'Priced by';

  @override
  String get proposeServiceUnitJob => 'The job';

  @override
  String get proposeServiceUnitHour => 'The hour';

  @override
  String get proposeServiceUnitEach => 'Each one';

  @override
  String get proposeServiceUnitRoom => 'The room';

  @override
  String get proposeServiceUnitSqFt => 'Square foot';

  @override
  String get proposeServiceUnitLinearFoot => 'Linear foot';

  @override
  String get proposeServiceRegions => 'Where';

  @override
  String get proposeServiceRegionsRequired => 'Pick at least one place.';

  @override
  String get proposeServiceSend => 'Send proposal';

  @override
  String get proposeServiceSent => 'Sent. We\'ll email you when it\'s priced.';

  @override
  String get proposeServiceMine => 'Your proposals';

  @override
  String get proposeServicePending => 'In review';

  @override
  String get proposeServiceApproved => 'Live';

  @override
  String get proposeServiceDeclined => 'Not added';

  @override
  String get estimateEditLabor => 'Edit labor';

  @override
  String get estimateEditMarkup => 'Edit markup';

  @override
  String get estimateLaborAmount => 'Labor total';

  @override
  String get estimateMarkupOnMaterials => 'Markup on materials';

  @override
  String estimateMarketRange(String range) {
    return 'Market range $range';
  }

  @override
  String get navStore => 'Store';

  @override
  String get qaHowTo => 'How To';

  @override
  String get homeHoldHint => 'Hold any tool to arrange your home';

  @override
  String get homeEditTitle => 'Arrange your home';

  @override
  String get homeEditHint =>
      'Drag to change the order. New job and the store always stay.';

  @override
  String get homeEditAddBack => 'Add back';

  @override
  String homeEditRemove(String name) {
    return 'Take $name off the home';
  }

  @override
  String get homeEditSaved => 'Your home is saved';

  @override
  String get homeEditFailed =>
      'Couldn\'t save your home. Check your connection and try again.';

  @override
  String get gateAddOnTitle => 'Get it in the store';

  @override
  String get gateAddOnBody =>
      'Buy this tool once and keep it, or get it with a plan.';

  @override
  String get gateAddOnCta => 'Open the store';

  @override
  String addOnsOnce(String price) {
    return '$price once';
  }

  @override
  String addOnsAiPerMonth(String price) {
    return 'AI $price a month';
  }

  @override
  String addOnsBuy(String price) {
    return 'Buy for $price';
  }

  @override
  String get addOnsAddAi => 'Add the AI';

  @override
  String get addOnsAiOn => 'AI on';

  @override
  String get addOnsComingSoon => 'Coming soon';

  @override
  String get addOnsOwned => 'Paid once, yours to keep';

  @override
  String get addOnsCheckoutHint =>
      'You pay on the Hometown website. Come back here when you\'re done.';

  @override
  String get textsOpen => 'Open texts';

  @override
  String get textsPickTitle => 'Which conversation is it?';

  @override
  String get textsPickHint =>
      'Pick the conversation once and this button opens it from now on.';

  @override
  String textsPickHintFor(String name) {
    return 'We couldn\'t match $name\'s number to a conversation. Pick it once and this button opens it from now on.';
  }

  @override
  String get textsPickLikely => 'Likely';

  @override
  String get textsPickAll => 'All texts';

  @override
  String get textsPickNew => 'Start a new text';
}
