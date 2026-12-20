// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get refresh => 'Refresh';

  @override
  String get appName => 'Bedug';

  @override
  String get appTagline =>
      'Your prayer reminder, rooted in Nusantara tradition.';

  @override
  String get prayerTimes => 'Prayer Times';

  @override
  String get hijriCalendar => 'Hijri Calendar';

  @override
  String get calendar => 'Calendar';

  @override
  String get settings => 'Settings';

  @override
  String get hijriAfterMaghrib => 'After Maghrib';

  @override
  String get nextPrayer => 'Next Prayer';

  @override
  String get upNext => 'Up next';

  @override
  String get recommended => 'Recommended';

  @override
  String get prayerCategoryObligatory => 'Obligatory prayer';

  @override
  String get prayerCategorySunnah => 'Sunnah prayer';

  @override
  String get prayerCategoryOther => 'Other time';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get imsak => 'Imsak';

  @override
  String get dhuha => 'Dhuha';

  @override
  String get lastThirdOfNight => 'Last third of night';

  @override
  String get imsakDescription =>
      '10-minute reminder before Fajr. Fasting begins at Fajr.';

  @override
  String get sunriseDescription => 'End of Fajr time.';

  @override
  String get dhuhaDescription => 'Estimated start: 20 minutes after sunrise.';

  @override
  String get lastThirdOfNightDescription =>
      'For tahajud before this day’s Fajr, using the previous sunset.';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get jumuah => 'Jumu\'ah';

  @override
  String get jumuahDescription =>
      'Dhuhr time. Those who don\'t attend Jumu\'ah pray Dhuhr.';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get calculationMethod => 'Calculation Method';

  @override
  String get calculationMethodDesc => 'Choose prayer time calculation method';

  @override
  String get methodKemenag => 'Ministry of Religious Affairs (Indonesia)';

  @override
  String get methodMWL => 'Muslim World League';

  @override
  String get methodISNA => 'ISNA (North America)';

  @override
  String get methodEgyptian => 'Egyptian General Authority';

  @override
  String get methodUmmAlQura => 'Umm Al-Qura (Saudi Arabia)';

  @override
  String get methodKarachi => 'University of Karachi';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkey => 'Turkey';

  @override
  String get madhab => 'Madhab';

  @override
  String get madhabShafi => 'Shafi\'i';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get madhabMaliki => 'Maliki';

  @override
  String get madhabHanbali => 'Hanbali';

  @override
  String get hijriAdjustment => 'Hijri date';

  @override
  String get hijriAdjustmentSubtitle =>
      'Move it to match your local announcement';

  @override
  String get hijriAdjustmentNone => 'As calculated';

  @override
  String hijriAdjustmentLater(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '+$count $_temp0';
  }

  @override
  String hijriAdjustmentEarlier(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '−$count $_temp0';
  }

  @override
  String get prayerAdjustment => 'Prayer time adjustment';

  @override
  String get prayerAdjustmentSubtitle =>
      'Move each time by minutes to match a local timetable';

  @override
  String get prayerAdjustmentNone => 'As calculated';

  @override
  String prayerAdjustmentLater(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '+$count $_temp0';
  }

  @override
  String prayerAdjustmentEarlier(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '−$count $_temp0';
  }

  @override
  String get prayerAdjustmentDecrease => 'One minute earlier';

  @override
  String get prayerAdjustmentIncrease => 'One minute later';

  @override
  String get prayerAdjustmentReset => 'Reset adjustments';

  @override
  String get hijriSource => 'Hijri calendar';

  @override
  String get hijriSourceUmmAlQura => 'Umm al-Qura';

  @override
  String get hijriSourceMabims => 'MABIMS';

  @override
  String get hijriSourceKhgt => 'KHGT';

  @override
  String get hijriSourceDiyanet => 'Diyanet';

  @override
  String get hijriSourceUmmAlQuraSubtitle =>
      'Saudi Arabia\'s official calendar';

  @override
  String get hijriSourceMabimsSubtitle =>
      'Calculated with the MABIMS criteria of Indonesia\'s Ministry of Religious Affairs, also used in Malaysia, Brunei and Singapore';

  @override
  String get hijriSourceKhgtSubtitle =>
      'Muhammadiyah\'s global Hijri calendar (Turkey 2016 criteria)';

  @override
  String get hijriSourceDiyanetSubtitle =>
      'Türkiye\'s unified Hijri calendar (Turkey 2016 criteria)';

  @override
  String get notifications => 'Notifications';

  @override
  String get allNotifications => 'All notifications';

  @override
  String get notificationTimes => 'Times';

  @override
  String get notificationSystemSection => 'System';

  @override
  String get allPrayers => 'All Prayers';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System Default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get widgetStyle => 'Widget Style';

  @override
  String get widgetCompact => 'Compact';

  @override
  String get about => 'About';

  @override
  String version(Object version) {
    return 'Version $version';
  }

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkForUpdatesSubtitle => 'Tap to check for the latest version';

  @override
  String get checkingForUpdates => 'Checking for updates…';

  @override
  String updateAvailable(Object version) {
    return 'Version $version is available. Tap to update.';
  }

  @override
  String get upToDate => 'You\'re using the latest version.';

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Tap to try again.';

  @override
  String get checkUpdatesOnLaunch => 'Check on launch';

  @override
  String get checkUpdatesOnLaunchSubtitle =>
      'Look for a new version each time Bedug opens';

  @override
  String get updateDialogTitle => 'Update available';

  @override
  String updateDialogBody(Object version) {
    return 'Bedug $version is available. Download and install it now? Bedug will restart.';
  }

  @override
  String updateDialogBodyStore(Object version) {
    return 'Bedug $version is available in the App Store.';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateNow => 'Update';

  @override
  String get updateDownloading => 'Downloading the update…';

  @override
  String get updateFailedTitle => 'Couldn\'t update';

  @override
  String get updateDownloadFailed =>
      'The download failed. Check your connection and try again, or download it from the release page.';

  @override
  String get updateChecksumFailed =>
      'The downloaded file didn\'t match its checksum, so it wasn\'t installed.';

  @override
  String get updateInstallFailed =>
      'Bedug couldn\'t install the update in its folder. You can download it from the release page instead.';

  @override
  String get updateNeedsInstallPermission =>
      'Allow Bedug to install apps in the settings that just opened, then tap Update again.';

  @override
  String get openReleasePage => 'Open release page';

  @override
  String get locationError => 'Failed to get location. Please enable GPS.';

  @override
  String get locationGuide =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideApple =>
      'System Settings → Privacy & Security → Location Services → bedug → Allow';

  @override
  String get locationGuideAndroid =>
      'Settings → Apps → bedug → Permissions → Location → Allow';

  @override
  String get locationModeAuto => 'Auto-detect location';

  @override
  String get locationModeAutoDescOn => 'Using device GPS';

  @override
  String get locationModeAutoDescOff => 'Use manual city';

  @override
  String get city => 'City';

  @override
  String get selectCity => 'Select city';

  @override
  String get locationServiceDisabled =>
      'Location service is disabled. Please enable it in System Settings.';

  @override
  String get locationServiceDisabledApple =>
      'Location service is disabled. Please enable it in System Settings.';

  @override
  String get locationServiceDisabledAndroid =>
      'Location service is disabled. Please enable Location (GPS) in Android Settings.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permission permanently denied.\nOpen System Settings → Privacy & Security → Location Services → bedug → Allow, then try again.';

  @override
  String get locationPermissionDeniedForeverApple =>
      'Location permission permanently denied.\nOpen System Settings → Privacy & Security → Location Services → bedug → Allow, then try again.';

  @override
  String get locationPermissionDeniedForeverAndroid =>
      'Location permission permanently denied.\nOpen Settings → Apps → bedug → Permissions → Location → Allow, then try again.';

  @override
  String get notificationChannelName => 'Prayer Times';

  @override
  String get notificationChannelDescription => 'Alerts for prayer times';

  @override
  String get openAction => 'Open';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get today => 'Today';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get hijriToday => 'Today\'s Hijri Date';

  @override
  String get gregorianDate => 'Gregorian Date';

  @override
  String get sun => 'Sun';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get muharram => 'Muharram';

  @override
  String get safar => 'Safar';

  @override
  String get rabiAlAwwal => 'Rabi\' al-Awwal';

  @override
  String get rabiAlThani => 'Rabi\' al-Thani';

  @override
  String get jumadaAlUla => 'Jumada al-Ula';

  @override
  String get jumadaAlAkhirah => 'Jumada al-Akhirah';

  @override
  String get rajab => 'Rajab';

  @override
  String get shaban => 'Sha\'ban';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get shawwal => 'Shawwal';

  @override
  String get dhuAlQidah => 'Dhu al-Qi\'dah';

  @override
  String get dhuAlHijjah => 'Dhu al-Hijjah';

  @override
  String get notifSubuh => 'Fajr prayer time has arrived';

  @override
  String get notifDzuhur => 'Dhuhr prayer time has arrived';

  @override
  String get notifJumuah => 'Jumu\'ah prayer time has arrived';

  @override
  String get notifAshar => 'Asr prayer time has arrived';

  @override
  String get notifMaghrib => 'Maghrib prayer time has arrived';

  @override
  String get notifIsya => 'Isha prayer time has arrived';

  @override
  String get notifLastThirdOfNight =>
      'The last third of the night has begun, a time for tahajud';

  @override
  String notifImsak(int minutes) {
    return 'Imsak: Fajr is in $minutes minutes';
  }

  @override
  String get notifSunrise => 'The sun has risen. Fajr time has ended';

  @override
  String get notifDhuha => 'Dhuha prayer time has started';

  @override
  String get worship => 'Worship';

  @override
  String get qibla => 'Qibla';

  @override
  String qiblaBearingEast(String degrees) {
    return '$degrees° from north toward east';
  }

  @override
  String qiblaBearingWest(String bearing, String degrees) {
    return '$bearing° ($degrees° from north toward west)';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km to the Kaaba';
  }

  @override
  String get qiblaFaceNorthHint =>
      'Point the top of the screen north, then follow the arrow.';

  @override
  String get qiblaFindNorthHint =>
      'Find north with a phone compass, a map app, or the sun.';

  @override
  String get qiblaRotateHint =>
      'Turn the device until the Kaaba icon is straight up.';

  @override
  String get qiblaFacing => 'You are facing the Qibla';

  @override
  String get qiblaCalibrate =>
      'Compass accuracy is low. Move the device in a figure 8.';

  @override
  String qiblaSunLeft(String degrees) {
    return 'The Qibla is $degrees° to the left of the sun.';
  }

  @override
  String qiblaSunRight(String degrees) {
    return 'The Qibla is $degrees° to the right of the sun.';
  }

  @override
  String get qiblaSunAhead => 'The Qibla is toward the sun.';

  @override
  String get qiblaSunBehind => 'The Qibla is directly away from the sun.';

  @override
  String get qiblaNoLocation =>
      'Location isn\'t available yet. Set it in Settings.';

  @override
  String get whatsNew => 'What\'s New';

  @override
  String get whatsNewSubtitle => 'This version and updates';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How Bedug handles your data';

  @override
  String get backup => 'Backup';

  @override
  String get backupSubtitle =>
      'Export or restore bookmarks and reading progress';

  @override
  String get backupIntro =>
      'Export a JSON file of your Quran bookmarks, last-read position and khatam plan, then import it on another device. Bedug keeps no account; the file stays with you.';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportConfirmTitle => 'Replace worship data?';

  @override
  String get backupImportConfirm =>
      'Importing replaces bookmarks, last-read position and the khatam plan on this device. Text size and page mode stay as they are.';

  @override
  String get backupImportAction => 'Replace';

  @override
  String get backupExportDone => 'Backup ready to share.';

  @override
  String get backupImportDone => 'Worship data restored.';

  @override
  String get backupImportFailed => 'That file isn\'t a Bedug worship backup.';

  @override
  String get changelogUnreleased => 'Not released yet';

  @override
  String get changelogNew => 'New';

  @override
  String get changelogImproved => 'Improved';

  @override
  String get changelogFixed => 'Fixed';

  @override
  String get changelogLoadError => 'The changelog couldn\'t be loaded.';

  @override
  String get countryIndonesia => 'Indonesia';

  @override
  String get countryMalaysia => 'Malaysia';

  @override
  String get countrySingapore => 'Singapore';

  @override
  String get countryBrunei => 'Brunei';

  @override
  String get countryThailand => 'Thailand';

  @override
  String get countryPhilippines => 'Philippines';

  @override
  String get countrySaudiArabia => 'Saudi Arabia';

  @override
  String get countryUnitedArabEmirates => 'United Arab Emirates';

  @override
  String get countryQatar => 'Qatar';

  @override
  String get countryKuwait => 'Kuwait';

  @override
  String get countryBahrain => 'Bahrain';

  @override
  String get countryOman => 'Oman';

  @override
  String get countryJordan => 'Jordan';

  @override
  String get countryPalestine => 'Palestine';

  @override
  String get countryEgypt => 'Egypt';

  @override
  String get countryMorocco => 'Morocco';

  @override
  String get countryTurkey => 'Türkiye';

  @override
  String get countryPakistan => 'Pakistan';

  @override
  String get countryIndia => 'India';

  @override
  String get countryBangladesh => 'Bangladesh';

  @override
  String get countryUnitedKingdom => 'United Kingdom';

  @override
  String get countryFrance => 'France';

  @override
  String get countryGermany => 'Germany';

  @override
  String get countryNetherlands => 'Netherlands';

  @override
  String get countryUnitedStates => 'United States';

  @override
  String get countryCanada => 'Canada';

  @override
  String get countryAustralia => 'Australia';

  @override
  String get countryJapan => 'Japan';

  @override
  String get countrySouthKorea => 'South Korea';

  @override
  String get countryNigeria => 'Nigeria';

  @override
  String get countrySouthAfrica => 'South Africa';

  @override
  String get searchCity => 'Search city or country';

  @override
  String get noCityFound => 'No matching city';

  @override
  String get cityAutoDetectHint => 'Turn off auto-detect to pick a city';

  @override
  String get sheetHandle => 'Sheet handle';

  @override
  String get sheetExpand => 'Expand sheet';

  @override
  String get sheetCollapse => 'Collapse sheet';

  @override
  String get sheetDismiss => 'Dismiss sheet';

  @override
  String get sheetPreview => 'Preview';

  @override
  String get sheetCollapsed => 'Collapsed';

  @override
  String get sheetExpanded => 'Expanded';

  @override
  String get sheetFullScreen => 'Full screen';

  @override
  String get notificationPreferences => 'Reminder';

  @override
  String get notificationsOff => 'Notifications off';

  @override
  String get beforePrayerReminder => 'Early reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String minutesBeforePrayer(int minutes) {
    return '$minutes minutes before';
  }

  @override
  String get notificationSound => 'Sound';

  @override
  String get systemNotificationSound => 'System sound';

  @override
  String get silentNotificationSound => 'Silent';

  @override
  String get bedugNotificationSound => 'Bedug';

  @override
  String get sirenNotificationSound => 'Siren';

  @override
  String get makkahNotificationSound => 'Makkah adhan';

  @override
  String get madinahNotificationSound => 'Madinah adhan';

  @override
  String get playFullAzanAction => 'Play full adhan';

  @override
  String get fullAzanAppleHint =>
      'On Apple devices the notification plays a short opening. Open the alert or tap Play full adhan for the complete recording while Bedug can run.';

  @override
  String get fullAzanAndroidHint =>
      'At prayer time Bedug plays the full adhan automatically, with lock-screen controls to stop it.';

  @override
  String get phoneNotificationSound => 'Phone sound…';

  @override
  String soundPrayerChannel(String sound) {
    return 'Prayer Times ($sound)';
  }

  @override
  String prayerReminderBody(String prayer, int minutes) {
    return '$prayer in $minutes minutes';
  }

  @override
  String get silentPrayerChannel => 'Prayer Times (silent)';

  @override
  String get notificationDeliveryInfo =>
      'Alerts are scheduled up to six days ahead and refreshed when you open the app. Delivery and sound follow system permissions and settings. Silent mode also disables vibration.';

  @override
  String get notificationPlatformUnavailable =>
      'Scheduled notifications are available on Android, iOS and macOS. Your preferences are still saved on this device.';

  @override
  String get notificationSchedulingError =>
      'Alerts could not be scheduled. Check system notification settings, then try changing the reminder settings again.';

  @override
  String get notificationSystemSettings => 'System notification settings';

  @override
  String get precisePrayerAlerts => 'Allow precise alerts';

  @override
  String get precisePrayerAlertsDescription =>
      'Android may delay alerts without exact alarm permission.';

  @override
  String get widgetRefresh => 'Open Bedug to refresh prayer times';

  @override
  String get widgetAnalogCountdown => 'Analog countdown';

  @override
  String get widgetAnalogDescription =>
      'Show a circular timer alongside the digital countdown.';

  @override
  String get widgetSchedule => 'Upcoming prayer times';

  @override
  String get widgetScheduleDescription =>
      'Show the four prayers after the featured next prayer on medium and large iPhone widgets and wide Android widgets.';

  @override
  String get widgetTransparent => 'Transparent background';

  @override
  String get widgetTransparentDescription =>
      'Let the home screen wallpaper show through the prayer and Ramadan widgets.';

  @override
  String get widgetAppearanceHelp =>
      'Applies to home screen widgets on iPhone and Android. Choose or resize the widget on your home screen.';

  @override
  String get widgetPreview => 'Preview';

  @override
  String get widgetPreviewHelp =>
      'Sample times illustrate the layout. Native widgets may look slightly different. Changes are saved automatically.';

  @override
  String get widgetSmall => 'Small';

  @override
  String get widgetMedium => 'Medium / wide';

  @override
  String get widgetLarge => 'Large';

  @override
  String get widgetAnalogAndDigital => 'Analog + digital';

  @override
  String get widgetDigitalOnly => 'Digital only';

  @override
  String get widgetPreviewCountdown => '01:30:00';

  @override
  String get infaq => 'Infaq';

  @override
  String get infaqSubtitle => 'Support Bedug\'s development';

  @override
  String get infaqThanksSubtitle => 'Thank you for your infaq';

  @override
  String get infaqIntro =>
      'Bedug is free. Your infaq supports Bedug\'s development. It does not go to a charity or anyone else.';

  @override
  String get infaqSmall => 'Small infaq';

  @override
  String get infaqMedium => 'Medium infaq';

  @override
  String get infaqLarge => 'Large infaq';

  @override
  String get infaqRestoreNote =>
      'Your infaq comes back after reinstalling or on a new device: tap Restore purchases.';

  @override
  String get infaqRestore => 'Restore purchases';

  @override
  String get infaqThanks => 'Thank you for your infaq. Jazakallahu khairan!';

  @override
  String get infaqPending => 'Waiting for the payment to finish…';

  @override
  String get infaqUnavailable =>
      'The store can\'t be reached. Check your connection and try again.';

  @override
  String get infaqFailed => 'The infaq didn\'t go through. Please try again.';

  @override
  String get infaqRetry => 'Try again';

  @override
  String get infaqTrakteer => 'Trakteer';

  @override
  String get infaqTrakteerMethods => 'QRIS, e-wallets and bank transfer';

  @override
  String get infaqKofi => 'Ko-fi';

  @override
  String get infaqKofiMethods => 'PayPal and cards';

  @override
  String get infaqDahlunas => 'Dahlunas';

  @override
  String get infaqDahlunasMethods => 'QRIS via Midtrans';

  @override
  String get infaqHaveCode => 'Have a code?';

  @override
  String get infaqCodeHint => 'Paste your DL1. code';

  @override
  String get infaqCodeSubmit => 'Activate';

  @override
  String get infaqCodePending => 'Activating your code…';

  @override
  String get infaqCodeInvalid => 'That code isn\'t valid for Bedug.';

  @override
  String get infaqCodeRejected =>
      'That code couldn\'t be activated. Check it and try again.';

  @override
  String get infaqCodeBusy =>
      'The shop is busy. Keep your code and try again later.';

  @override
  String infaqCodeMoveLimit(String email) {
    return 'This code has moved too often. Contact $email.';
  }

  @override
  String get infaqCodeMoved =>
      'This code is active on another device. Enter it again here to move it back.';

  @override
  String infaqCodeMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count device moves left',
      one: '1 device move left',
      zero: 'No device moves left',
    );
    return '$_temp0';
  }

  @override
  String get infaqCodePrivacy =>
      'Entering a code sends it and a random install ID to Dahlunas, which keeps a hash of the ID so the code stays on one device at a time.';

  @override
  String get widgetShowCurrent => 'Show current prayer';

  @override
  String get widgetShowCurrentDescription =>
      'Headline the current prayer on iPhone and iPad; the countdown still leads to the next prayer. Individual widget settings can override this.';

  @override
  String get widgetNow => 'Now';

  @override
  String get dzikir => 'Dzikir';

  @override
  String get dzikirMorning => 'Morning';

  @override
  String get dzikirEvening => 'Evening';

  @override
  String get dzikirLoadError => 'Couldn\'t load the dzikir.';

  @override
  String dzikirSource(String source) {
    return 'Source: $source';
  }

  @override
  String dzikirRepeat(int count) {
    return '$count×';
  }

  @override
  String dzikirProgress(int count, int total) {
    return '$count/$total';
  }

  @override
  String get dzikirCounterHint => 'Tap a card to count, long-press to reset.';

  @override
  String get dzikirCountAction => 'Count';

  @override
  String get dzikirResetAction => 'Reset count';

  @override
  String get dzikirCollection => 'Dzikir collection';

  @override
  String get afterPrayerDzikir => 'After-prayer dzikir';

  @override
  String get afterPrayerDzikirSubtitle =>
      'Istighfar, tasbih, Ayat al-Kursi and more';

  @override
  String get duas => 'Daily duas';

  @override
  String get duasSubtitle => 'Waking, eating, travel and more';

  @override
  String get duasLoadError => 'Couldn\'t load the duas.';

  @override
  String get wuduGuide => 'Wudu guide';

  @override
  String get wuduGuideSubtitle => 'Steps, sources and madhhab notes';

  @override
  String get salatGuide => 'Prayer guide';

  @override
  String get salatGuideSubtitle =>
      'The obligatory prayer, with sources and madhhab notes';

  @override
  String get guideLoadError => 'Couldn\'t load the guide.';

  @override
  String get guideMadhhabHint =>
      'Choose your madhhab. The other schools stay visible so people can understand one another.';

  @override
  String get guideRulingWajib => 'Obligatory';

  @override
  String get guideRulingSunnah => 'Sunnah';

  @override
  String get guideRulingNotDone => 'Not done';

  @override
  String get guideOtherMadhhabs => 'Madhhab notes';

  @override
  String get asmaulHusna => 'Asmaul Husna';

  @override
  String get asmaulHusnaSubtitle => 'The 99 names of Allah';

  @override
  String get asmaulHusnaLoadError => 'Couldn\'t load the Asmaul Husna.';

  @override
  String get recitationPlay => 'Play recitation';

  @override
  String get recitationPause => 'Pause recitation';

  @override
  String get recitationSlow => 'Slow recitation';

  @override
  String get recitationRepeat => 'Repeat recitation';

  @override
  String get quranShowTransliteration => 'Show how to read';

  @override
  String get quranHideTransliteration => 'Hide how to read';

  @override
  String get recitationAudioCredit =>
      'Recitation audio: Muhammad Jumah for OpenDua, CC BY 4.0. Quran passages use the reader\'s murattal.';

  @override
  String get recitationAsmaAudioCredit =>
      'Pronunciation: Mohammed Sadiq, Wikimedia Commons, CC BY-SA 4.0.';

  @override
  String get debugBuildBanner => 'DEBUG';

  @override
  String get dzikirMorningReminder => 'Morning dzikir';

  @override
  String get dzikirEveningReminder => 'Evening dzikir';

  @override
  String dzikirReminderAfter(int minutes, String prayer) {
    return '$minutes minutes after $prayer';
  }

  @override
  String get notifDzikirMorning => 'Time for the morning dzikir';

  @override
  String get notifDzikirEvening => 'Time for the evening dzikir';

  @override
  String get quran => 'Quran';

  @override
  String get quranSurahs => 'Surahs';

  @override
  String get quranJuz => 'Juz';

  @override
  String get quranBookmarks => 'Bookmarks';

  @override
  String get quranLoadError => 'Couldn\'t load the Quran.';

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String quranAyahCount(int count) {
    return '$count verses';
  }

  @override
  String quranAyah(int number) {
    return 'Verse $number';
  }

  @override
  String quranJuzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String get quranContinueReading => 'Continue reading';

  @override
  String get quranNoBookmarks =>
      'No bookmarks yet. Tap the bookmark icon on a verse to save it.';

  @override
  String get quranAddBookmark => 'Bookmark verse';

  @override
  String get quranRemoveBookmark => 'Remove bookmark';

  @override
  String get quranTextSmaller => 'Smaller text';

  @override
  String get quranTextLarger => 'Larger text';

  @override
  String get quranPageView => 'Page view';

  @override
  String get quranListView => 'List view';

  @override
  String quranPageNumber(Object number) {
    return 'Page $number';
  }

  @override
  String quranNextSurah(String name) {
    return 'Next surah: $name';
  }

  @override
  String get dailyAyah => 'Verse of the day';

  @override
  String get dailyAyahOpen => 'Open in the Quran reader';

  @override
  String get dailyAyahWidgetRefresh =>
      'Open Bedug to load the verse of the day';

  @override
  String quranReference(String surah, int number, int ayah) {
    return '$surah $number:$ayah';
  }

  @override
  String get murattalReciter => 'Reciter';

  @override
  String get murattalPlay => 'Play murattal';

  @override
  String get murattalPause => 'Pause murattal';

  @override
  String get murattalStorage => 'Murattal downloads';

  @override
  String get murattalStorageEmpty =>
      'No downloaded murattal yet. Download a verse or surah from the ayah sheet.';

  @override
  String get murattalDownloadAyah => 'Download verse';

  @override
  String get murattalRemoveAyah => 'Remove download';

  @override
  String get murattalDownloadSurah => 'Download this surah';

  @override
  String murattalDownloading(int done, int total) {
    return 'Downloading $done/$total';
  }

  @override
  String get murattalDeleteDownloads => 'Delete downloads';

  @override
  String murattalDeleteDownloadsConfirm(String name) {
    return 'Remove all downloaded audio for $name?';
  }

  @override
  String get murattalRepeat => 'Repeat';

  @override
  String get murattalRepeatOff => 'Off';

  @override
  String get murattalRepeatAyah => 'Verse';

  @override
  String get murattalRepeatRange => 'Range';

  @override
  String get murattalRangeFrom => 'From';

  @override
  String get murattalRangeTo => 'To';

  @override
  String get khatamPlanner => 'Khatam planner';

  @override
  String get khatamSetupHint =>
      'Choose how many days to finish reading the whole Quran in.';

  @override
  String khatamDays(int count) {
    return '$count days';
  }

  @override
  String khatamFinishBy(String date) {
    return 'Finish by $date';
  }

  @override
  String get khatamStart => 'Start';

  @override
  String get khatamChange => 'Change';

  @override
  String get khatamEnd => 'End plan';

  @override
  String get cancel => 'Cancel';

  @override
  String khatamTodayTarget(String surah, int ayah) {
    return 'Today: read up to $surah, verse $ayah';
  }

  @override
  String get khatamTodayDone => 'Today\'s reading is done';

  @override
  String khatamPercentRead(int percent) {
    return '$percent% read';
  }

  @override
  String khatamDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Finish date passed',
    );
    return '$_temp0';
  }

  @override
  String get khatamComplete => 'Khatam! Alhamdulillah.';

  @override
  String get khatamNewPlan => 'New plan';

  @override
  String get khatamMarkRead => 'Mark as read up to here';

  @override
  String get hijriEvents => 'Islamic events';

  @override
  String get hijriEventsSubtitle =>
      'Eids, holy days and the white days for the year ahead';

  @override
  String get hijriEventsLoadError => 'Couldn\'t load the Islamic events.';

  @override
  String hijriEventsWhen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String hijriEventsNote(Object calendar) {
    return 'Dates follow the calculated $calendar calendar, moved by the Hijri date setting, and can be a day off local announcements.';
  }

  @override
  String get hijriEventReminder => 'Event reminders';

  @override
  String get hijriEventReminderSubtitle =>
      'At Maghrib, the evening before holy days and the white days';

  @override
  String get notifHijriEventTomorrow =>
      'Tomorrow. Its Hijri day begins this evening.';

  @override
  String get sunnahFasting => 'Sunnah fasting';

  @override
  String get sunnahFastReminder => 'Fasting reminders';

  @override
  String get sunnahFastReminderSubtitle =>
      'At Maghrib, the evening before the white days, Arafah, Tasu\'a and Ashura';

  @override
  String get sunnahFastWeekly => 'Mondays and Thursdays';

  @override
  String get sunnahFastWeeklySubtitle =>
      'Also remind me the evening before every Monday and Thursday';

  @override
  String get sunnahFastTomorrow => 'Sunnah fast tomorrow';

  @override
  String notifSunnahFast(String fasts) {
    return '$fasts. Set your intention tonight and plan your sahur.';
  }

  @override
  String get sunnahFastMonday => 'Monday fast';

  @override
  String get sunnahFastThursday => 'Thursday fast';

  @override
  String get sunnahFastWhiteDays => 'White days fast';

  @override
  String get sunnahFastArafah => 'Arafah fast';

  @override
  String get sunnahFastTasua => 'Tasu\'a fast';

  @override
  String get sunnahFastAshura => 'Ashura fast';

  @override
  String ramadanTitle(Object day) {
    return 'Ramadan $day';
  }

  @override
  String get ramadanUntilImsak => 'Until imsak';

  @override
  String get ramadanUntilIftar => 'Until iftar';

  @override
  String get ramadanOpenLog => 'Open the fasting log';

  @override
  String get fastingLog => 'Fasting log';

  @override
  String get fastingLogSubtitle => 'Ramadan fasts and make-up fasts';

  @override
  String fastingLogRamadan(Object year) {
    return 'Ramadan $year AH';
  }

  @override
  String fastingLogBegins(Object date, Object year) {
    return 'Ramadan $year AH begins on $date.';
  }

  @override
  String fastingLogFasted(Object count, Object total) {
    return '$count of $total days fasted';
  }

  @override
  String get fastingLogHint =>
      'Tap a day to log it. Missed and excused days are added to the fasts to make up.';

  @override
  String get fastStatusFasted => 'Fasted';

  @override
  String get fastStatusMissed => 'Missed';

  @override
  String get fastStatusExcused => 'Excused';

  @override
  String get fastStatusExcusedNote => 'Illness, travel, menstruation';

  @override
  String get fastStatusQada => 'Make-up fast';

  @override
  String get fastStatusNone => 'Not logged';

  @override
  String get qadaTitle => 'Make-up fasts';

  @override
  String qadaOwed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fasts to make up',
      one: '1 fast to make up',
      zero: 'No fasts to make up',
    );
    return '$_temp0';
  }

  @override
  String get qadaLogToday => 'Log a make-up fast today';

  @override
  String get qadaUndoToday => 'Remove today\'s make-up fast';

  @override
  String get sahurReminder => 'Sahur reminder';

  @override
  String get sahurReminderSubtitle =>
      'On each day of Ramadan, before imsak, with the imsak sound';

  @override
  String get notifSahurTitle => 'Time for sahur';

  @override
  String notifSahur(Object day, Object time) {
    return 'Ramadan $day. Imsak is at $time.';
  }

  @override
  String get zakat => 'Zakat calculator';

  @override
  String get zakatSubtitle => 'Zakat maal and zakat fitrah';

  @override
  String get zakatMaal => 'Maal';

  @override
  String get zakatFitrah => 'Fitrah';

  @override
  String get zakatMaalHint =>
      'Enter what you own today. Zakat maal is due when your wealth reaches the nisab and has been held for one Hijri year (haul).';

  @override
  String get zakatGoldPrice => 'Gold price per gram';

  @override
  String zakatNisab(Object amount, Object grams) {
    return 'Nisab ($grams g of gold): $amount';
  }

  @override
  String get zakatWealth => 'Wealth';

  @override
  String get zakatCash => 'Cash and savings';

  @override
  String get zakatGold => 'Gold and silver';

  @override
  String get zakatInvestments => 'Investments and shares';

  @override
  String get zakatTradeGoods => 'Trade goods';

  @override
  String get zakatReceivables => 'Money owed to you';

  @override
  String get zakatDebtsTitle => 'Debts';

  @override
  String get zakatDebts => 'Debts due now';

  @override
  String zakatNetWealth(Object amount) {
    return 'Net wealth: $amount';
  }

  @override
  String get zakatMaalDue => 'Zakat maal (2.5%)';

  @override
  String get zakatNeedsGoldPrice => 'Enter the gold price to find the nisab.';

  @override
  String get zakatBelowNisab =>
      'Your wealth is below the nisab, so no zakat maal is due.';

  @override
  String get zakatFitrahHint =>
      'Zakat fitrah is paid for every member of the household before the Eid prayer: 2.5 kg of the staple food each, or its value as set by your local zakat body.';

  @override
  String get zakatPeople => 'Number of people';

  @override
  String get zakatFitrahPerPerson => 'Amount per person';

  @override
  String get zakatFitrahDue => 'Zakat fitrah';

  @override
  String zakatFitrahInKind(Object kg) {
    return 'Or $kg kg of staple food';
  }

  @override
  String get zakatPrivacyNote =>
      'The amounts you enter stay on this screen and are never saved.';

  @override
  String get zakatFetchGoldPrice => 'Use current gold price';

  @override
  String get zakatFetchingGoldPrice => 'Fetching gold price…';

  @override
  String get zakatGoldFetchFailed =>
      'Could not fetch the gold price. Check your connection or enter it yourself.';

  @override
  String zakatGoldFetchedAt(String currency, String date) {
    return 'Spot gold ($currency) via goldprice.dev · $date';
  }

  @override
  String get appTour => 'App tour';

  @override
  String get tourSubtitle => 'Get to know Bedug and its main features.';

  @override
  String get tourWelcomeTitle => 'Welcome to Bedug';

  @override
  String get tourWelcomeBody =>
      'Your companion for prayer and daily worship. Use the four tabs to find prayer times, worship tools, the Quran and Settings. This short tour shows you where to begin.';

  @override
  String get tourPrayerBody =>
      'See today’s prayer times and the countdown to the next prayer. Browse other dates and the Hijri calendar. In Settings, use your location or choose a city, then check the calculation method and notification preferences.';

  @override
  String get tourWorshipBody =>
      'Open Worship for the Qibla direction, dzikir, daily duas and the names of Allah. Tap a dzikir card to count recitations and hold it to reset. The zakat calculator is here too.';

  @override
  String get tourQuranBody =>
      'Browse by surah or juz, or return to a bookmark. Read offline with translations, adjust the text size and switch to page mode. Use the khatam planner to set a reading goal and mark ayahs as you finish them.';

  @override
  String get tourSettingsBody =>
      'Choose your language, appearance, city, prayer calculation method and reminders in Settings. You can also adjust the Hijri calendar and home screen widget style. Return to App tour here any time.';

  @override
  String get tourSkip => 'Skip tour';

  @override
  String get tourBack => 'Back';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Start using Bedug';

  @override
  String tourProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get permissionLocationTitle => 'Use your location?';

  @override
  String get permissionLocationBody =>
      'Bedug uses your location to calculate prayer times and the Qibla direction. Continue to the system permission prompt, or choose a city in Settings instead.';

  @override
  String get permissionNotificationBody =>
      'Bedug can send prayer alerts and the reminders you select. Continue to the system permission prompt. You can keep using the app without notifications and enable them later in Settings.';

  @override
  String get permissionAlarmBody =>
      'Android needs special access to deliver prayer alerts at precise times. Continue to the system settings to review this access. Without it, alerts may arrive late.';

  @override
  String get permissionNotNow => 'Not now';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get guideNavigation =>
      'These tabs take you to prayer times, Worship, the Quran, Calendar and Settings. Let’s look at the main controls.';

  @override
  String get guideCalendar =>
      'Browse the Hijri calendar here. Tap a day for its events, sunnah fasts and Ramadan status.';

  @override
  String get guideQibla =>
      'This compass points towards the Qibla. Turn your phone until the direction lines up.';

  @override
  String get guideDzikir =>
      'Open a dzikir collection here. In the reader, tap a card to count recitations and hold it to reset.';

  @override
  String get guideFasting =>
      'Record the days you fast and keep track of make-up fasts owed here.';

  @override
  String get guideQuranPlan =>
      'Set a khatam goal here. Mark ayahs as you read to update your progress.';

  @override
  String get guideQuranBrowse =>
      'Switch between surahs, juz and bookmarks here, then choose where to read.';

  @override
  String get guideCalculation =>
      'Choose the prayer calculation method used in your area here.';

  @override
  String get guideNotifications =>
      'Choose which prayer alerts and reminders you want here. System access is requested only after you acknowledge its explanation.';

  @override
  String get guideLocation =>
      'Use automatic location, or turn it off and choose a city in the row below.';

  @override
  String get guideLanguage =>
      'Change the app language here. Arabic also switches the layout to right-to-left.';

  @override
  String get guideReplay =>
      'Open App tour here whenever you want to see these controls again.';

  @override
  String get tourDone => 'Done';

  @override
  String get nearbyMosques => 'Nearby mosques';

  @override
  String get nearbyMosquesSubtitle => 'Places of worship around you';

  @override
  String get nearbyMosquesEmpty =>
      'No mosques found within about 2 km. OpenStreetMap coverage is thinner in some areas.';

  @override
  String get nearbyMosquesError =>
      'Couldn\'t load nearby mosques. Check your connection and try again.';

  @override
  String get nearbyMosquesNeedLocation =>
      'Set a prayer location first so Bedug knows where to search.';

  @override
  String get nearbyMosquesUnnamed => 'Mosque';

  @override
  String nearbyMosquesDistanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String nearbyMosquesDistanceKm(String km) {
    return '$km km';
  }

  @override
  String get nearbyMosquesOsmCredit =>
      'Map data © OpenStreetMap contributors (ODbL)';
}
