import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('bn'),
    Locale('en'),
    Locale('fa'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ml'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shia Quran and Dua App'**
  String get appTitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quran, Duas & Prayer Times'**
  String get splashSubtitle;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navDua.
  ///
  /// In en, this message translates to:
  /// **'Dua'**
  String get navDua;

  /// No description provided for @navTasbih.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get navTasbih;

  /// No description provided for @navQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get navQibla;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Please be patient,\nthis feature will arrive very soon.'**
  String get comingSoonBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @upcomingEvent.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING EVENT'**
  String get upcomingEvent;

  /// No description provided for @nextEvent.
  ///
  /// In en, this message translates to:
  /// **'Next Event'**
  String get nextEvent;

  /// No description provided for @viewCalendar.
  ///
  /// In en, this message translates to:
  /// **'View Calendar'**
  String get viewCalendar;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next Prayer'**
  String get nextPrayer;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @specialDay.
  ///
  /// In en, this message translates to:
  /// **'Special Day'**
  String get specialDay;

  /// No description provided for @yearAH.
  ///
  /// In en, this message translates to:
  /// **'{year} AH'**
  String yearAH(int year);

  /// No description provided for @hijriDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Islamic Date (Hijri)'**
  String get hijriDateTitle;

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'Hijri Date'**
  String get hijriDate;

  /// No description provided for @prayerImsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get prayerImsak;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get prayerSunset;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @prayerMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get prayerMidnight;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimes;

  /// No description provided for @detectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting location...'**
  String get detectingLocation;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @calculatingTimes.
  ///
  /// In en, this message translates to:
  /// **'Calculating times...'**
  String get calculatingTimes;

  /// No description provided for @canCombineWithAsr.
  ///
  /// In en, this message translates to:
  /// **'Can combine with Asr'**
  String get canCombineWithAsr;

  /// No description provided for @canCombineWithIsha.
  ///
  /// In en, this message translates to:
  /// **'Can combine with Isha'**
  String get canCombineWithIsha;

  /// No description provided for @customAlarms.
  ///
  /// In en, this message translates to:
  /// **'Custom alarms'**
  String get customAlarms;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @customAlarmsHint.
  ///
  /// In en, this message translates to:
  /// **'Set your own daily reminders. Prayer-time azan alarms stay separate.'**
  String get customAlarmsHint;

  /// No description provided for @noCustomAlarms.
  ///
  /// In en, this message translates to:
  /// **'No custom alarms yet.'**
  String get noCustomAlarms;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @newAlarm.
  ///
  /// In en, this message translates to:
  /// **'New alarm'**
  String get newAlarm;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @jafariFiqh.
  ///
  /// In en, this message translates to:
  /// **'Jafari Fiqh'**
  String get jafariFiqh;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get locationNotSet;

  /// No description provided for @locationNotSetBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your city or allow location access to see prayer times and the Qibla direction.'**
  String get locationNotSetBody;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose city manually'**
  String get chooseCity;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city or country'**
  String get searchCity;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get noCitiesFound;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searching;

  /// No description provided for @offlineCitiesOnly.
  ///
  /// In en, this message translates to:
  /// **'Offline – showing built-in cities only'**
  String get offlineCitiesOnly;

  /// No description provided for @locationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. Turn them on, or choose your city manually.'**
  String get locationServicesOff;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. Allow it, or choose your city manually.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Enable it in app settings, or choose your city manually.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location is being used. Times may differ by a minute or two.'**
  String get locationApproximate;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be found. Please choose your city manually.'**
  String get locationUnavailable;

  /// No description provided for @openLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Location Settings'**
  String get openLocationSettings;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open App Settings'**
  String get openAppSettings;

  /// No description provided for @locationSourceGps.
  ///
  /// In en, this message translates to:
  /// **'Detected by GPS'**
  String get locationSourceGps;

  /// No description provided for @locationSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Chosen manually'**
  String get locationSourceManual;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer time settings'**
  String get prayerSettings;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calculationMethod;

  /// No description provided for @methodJafari.
  ///
  /// In en, this message translates to:
  /// **'Shia Ithna-Ashari (Jafari, Qum)'**
  String get methodJafari;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Institute of Geophysics, Tehran'**
  String get methodTehran;

  /// No description provided for @manualAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Manual adjustments'**
  String get manualAdjustments;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(int minutes);

  /// No description provided for @resetAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Reset adjustments'**
  String get resetAdjustments;

  /// No description provided for @qiblaCompass.
  ///
  /// In en, this message translates to:
  /// **'Qibla Compass'**
  String get qiblaCompass;

  /// No description provided for @locationServicesDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Services Disabled'**
  String get locationServicesDisabledTitle;

  /// No description provided for @locationPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Permission Denied'**
  String get locationPermissionDeniedTitle;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get connectionError;

  /// No description provided for @compassImageMissing.
  ///
  /// In en, this message translates to:
  /// **'Compass Image Missing'**
  String get compassImageMissing;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get heading;

  /// No description provided for @faceQibla.
  ///
  /// In en, this message translates to:
  /// **'Face the Qibla direction'**
  String get faceQibla;

  /// No description provided for @calibrateCompass.
  ///
  /// In en, this message translates to:
  /// **'If the direction looks wrong, move your phone in a figure-8 to calibrate the compass.'**
  String get calibrateCompass;

  /// No description provided for @compassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no compass sensor. The Qibla bearing from north is shown instead.'**
  String get compassUnavailable;

  /// No description provided for @holyQuran.
  ///
  /// In en, this message translates to:
  /// **'The Holy Quran'**
  String get holyQuran;

  /// No description provided for @tabSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get tabSurah;

  /// No description provided for @tabParah.
  ///
  /// In en, this message translates to:
  /// **'Parah'**
  String get tabParah;

  /// No description provided for @noSurahsFound.
  ///
  /// In en, this message translates to:
  /// **'No Surahs found.'**
  String get noSurahsFound;

  /// No description provided for @noVersesFound.
  ///
  /// In en, this message translates to:
  /// **'No verses found.'**
  String get noVersesFound;

  /// No description provided for @errorPlayingAudio.
  ///
  /// In en, this message translates to:
  /// **'Error playing audio: {error}'**
  String errorPlayingAudio(String error);

  /// No description provided for @parahNumber.
  ///
  /// In en, this message translates to:
  /// **'Parah {number}'**
  String parahNumber(int number);

  /// No description provided for @surahNumber.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}'**
  String surahNumber(int number);

  /// No description provided for @surahPrefix.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surahPrefix;

  /// No description provided for @quranTranslation.
  ///
  /// In en, this message translates to:
  /// **'Quran translation'**
  String get quranTranslation;

  /// No description provided for @translationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translation Language'**
  String get translationLanguage;

  /// No description provided for @additionalTranslations.
  ///
  /// In en, this message translates to:
  /// **'Also show (optional)'**
  String get additionalTranslations;

  /// No description provided for @translatorName.
  ///
  /// In en, this message translates to:
  /// **'Translator: {name}'**
  String translatorName(String name);

  /// No description provided for @translationSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Translations are shown verbatim from Tanzil.net (tanzil.net/trans). Arabic text: King Fahd Complex Uthmanic Hafs.'**
  String get translationSourceNote;

  /// No description provided for @translationSources.
  ///
  /// In en, this message translates to:
  /// **'Translation sources'**
  String get translationSources;

  /// No description provided for @holyDuas.
  ///
  /// In en, this message translates to:
  /// **'Holy Duas'**
  String get holyDuas;

  /// No description provided for @duasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Collections & Classic Supplications'**
  String get duasSubtitle;

  /// No description provided for @searchDuasTitles.
  ///
  /// In en, this message translates to:
  /// **'Search duas, titles...'**
  String get searchDuasTitles;

  /// No description provided for @searchDuas.
  ///
  /// In en, this message translates to:
  /// **'Search duas...'**
  String get searchDuas;

  /// No description provided for @noDuasFound.
  ///
  /// In en, this message translates to:
  /// **'No duas found'**
  String get noDuasFound;

  /// No description provided for @duaCollections.
  ///
  /// In en, this message translates to:
  /// **'Dua Collections'**
  String get duaCollections;

  /// No description provided for @supplications.
  ///
  /// In en, this message translates to:
  /// **'Supplications'**
  String get supplications;

  /// No description provided for @duasForEveryOccasion.
  ///
  /// In en, this message translates to:
  /// **'Duas for every occasion'**
  String get duasForEveryOccasion;

  /// No description provided for @taqeebatNamaz.
  ///
  /// In en, this message translates to:
  /// **'Taqeebat Namaz'**
  String get taqeebatNamaz;

  /// No description provided for @postPrayerSupplications.
  ///
  /// In en, this message translates to:
  /// **'Post-prayer supplications'**
  String get postPrayerSupplications;

  /// No description provided for @postPrayerSupplicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Post-Prayer Supplications'**
  String get postPrayerSupplicationsTitle;

  /// No description provided for @adhkarAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'Adhkar and duas recited after each prayer'**
  String get adhkarAfterPrayer;

  /// No description provided for @daywiseDuas.
  ///
  /// In en, this message translates to:
  /// **'Day-wise Duas'**
  String get daywiseDuas;

  /// No description provided for @weeklySupplications.
  ///
  /// In en, this message translates to:
  /// **'Weekly supplications'**
  String get weeklySupplications;

  /// No description provided for @famousDuas.
  ///
  /// In en, this message translates to:
  /// **'Famous Duas'**
  String get famousDuas;

  /// No description provided for @famousDuasSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kumayl, Nudba, Jawshan & more'**
  String get famousDuasSubtitle;

  /// No description provided for @otherDuas.
  ///
  /// In en, this message translates to:
  /// **'Other Duas'**
  String get otherDuas;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @dailyDua.
  ///
  /// In en, this message translates to:
  /// **'Daily Dua'**
  String get dailyDua;

  /// No description provided for @duaNabi.
  ///
  /// In en, this message translates to:
  /// **'Dua Nabi'**
  String get duaNabi;

  /// No description provided for @ziyarat.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat'**
  String get ziyarat;

  /// No description provided for @otherImportant.
  ///
  /// In en, this message translates to:
  /// **'Other Important'**
  String get otherImportant;

  /// No description provided for @otherImportantDuas.
  ///
  /// In en, this message translates to:
  /// **'Other Important Duas'**
  String get otherImportantDuas;

  /// No description provided for @duasCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dua} other{{count} duas}}'**
  String duasCount(int count);

  /// No description provided for @supplicationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 supplication} other{{count} supplications}}'**
  String supplicationsCount(int count);

  /// No description provided for @supplications103.
  ///
  /// In en, this message translates to:
  /// **'103 Supplications'**
  String get supplications103;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @linesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String linesCount(int count);

  /// No description provided for @sectionNumber.
  ///
  /// In en, this message translates to:
  /// **'Section {number}'**
  String sectionNumber(int number);

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @noDuasInCategory.
  ///
  /// In en, this message translates to:
  /// **'No duas in this category'**
  String get noDuasInCategory;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @transliteration.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get transliteration;

  /// No description provided for @englishTranslation.
  ///
  /// In en, this message translates to:
  /// **'English Translation'**
  String get englishTranslation;

  /// No description provided for @urduTranslation.
  ///
  /// In en, this message translates to:
  /// **'Urdu Translation'**
  String get urduTranslation;

  /// No description provided for @importance.
  ///
  /// In en, this message translates to:
  /// **'Importance'**
  String get importance;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @benefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get benefits;

  /// No description provided for @failedToLoadDuas.
  ///
  /// In en, this message translates to:
  /// **'Failed to load duas'**
  String get failedToLoadDuas;

  /// No description provided for @noTaqeebatLoaded.
  ///
  /// In en, this message translates to:
  /// **'No Taqeebat loaded'**
  String get noTaqeebatLoaded;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @fajrDawn.
  ///
  /// In en, this message translates to:
  /// **'Fajr (Dawn)'**
  String get fajrDawn;

  /// No description provided for @dhuhrAsr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr / Asr'**
  String get dhuhrAsr;

  /// No description provided for @asrAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Asr (Afternoon)'**
  String get asrAfternoon;

  /// No description provided for @maghribSunset.
  ///
  /// In en, this message translates to:
  /// **'Maghrib (Sunset)'**
  String get maghribSunset;

  /// No description provided for @ishaNight.
  ///
  /// In en, this message translates to:
  /// **'Isha (Night)'**
  String get ishaNight;

  /// No description provided for @duaLibrary.
  ///
  /// In en, this message translates to:
  /// **'Mafatih Library'**
  String get duaLibrary;

  /// No description provided for @duaLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Duas, Ziyarat & Sahifa – Arabic, Urdu, English'**
  String get duaLibrarySubtitle;

  /// No description provided for @catSahifa.
  ///
  /// In en, this message translates to:
  /// **'Sahifa Sajjadiya'**
  String get catSahifa;

  /// No description provided for @catZiyarat.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat'**
  String get catZiyarat;

  /// No description provided for @catRamadhan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get catRamadhan;

  /// No description provided for @catSalaat.
  ///
  /// In en, this message translates to:
  /// **'Prayers (Salat)'**
  String get catSalaat;

  /// No description provided for @catFamous.
  ///
  /// In en, this message translates to:
  /// **'Famous Duas'**
  String get catFamous;

  /// No description provided for @catDhulhijjah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get catDhulhijjah;

  /// No description provided for @catDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Duas'**
  String get catDaily;

  /// No description provided for @catRajab.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get catRajab;

  /// No description provided for @catShaban.
  ///
  /// In en, this message translates to:
  /// **'Sha\'ban'**
  String get catShaban;

  /// No description provided for @catMuharramEid.
  ///
  /// In en, this message translates to:
  /// **'Muharram & Eids'**
  String get catMuharramEid;

  /// No description provided for @catWeek.
  ///
  /// In en, this message translates to:
  /// **'Days of the Week'**
  String get catWeek;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String sourceLabel(String source);

  /// No description provided for @urduSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Urdu: {source}'**
  String urduSourceLabel(String source);

  /// No description provided for @tasbihTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbihTitle;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String ofTarget(String target);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed!'**
  String get completed;

  /// No description provided for @nextDhikr.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}  ×{count}'**
  String nextDhikr(int count, String name);

  /// No description provided for @tapToBegin.
  ///
  /// In en, this message translates to:
  /// **'Tap to begin'**
  String get tapToBegin;

  /// No description provided for @remainingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String remainingCount(int count);

  /// No description provided for @dhikrNoLimit.
  ///
  /// In en, this message translates to:
  /// **'Dhikrullah · No limit'**
  String get dhikrNoLimit;

  /// No description provided for @tapToCount.
  ///
  /// In en, this message translates to:
  /// **'Tap to count'**
  String get tapToCount;

  /// No description provided for @chooseDhikr.
  ///
  /// In en, this message translates to:
  /// **'Choose dhikr'**
  String get chooseDhikr;

  /// No description provided for @customDhikr.
  ///
  /// In en, this message translates to:
  /// **'Custom dhikr'**
  String get customDhikr;

  /// No description provided for @addCustomDhikr.
  ///
  /// In en, this message translates to:
  /// **'Add custom dhikr'**
  String get addCustomDhikr;

  /// No description provided for @dhikrText.
  ///
  /// In en, this message translates to:
  /// **'Dhikr text'**
  String get dhikrText;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get targetReached;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @meaningAllahuAkbar.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest'**
  String get meaningAllahuAkbar;

  /// No description provided for @meaningAlhamdulillah.
  ///
  /// In en, this message translates to:
  /// **'All praise be to Allah'**
  String get meaningAlhamdulillah;

  /// No description provided for @meaningSubhanAllah.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah'**
  String get meaningSubhanAllah;

  /// No description provided for @meaningSalawat.
  ///
  /// In en, this message translates to:
  /// **'O Allah, bless Muhammad and the family of Muhammad'**
  String get meaningSalawat;

  /// No description provided for @meaningIstighfar.
  ///
  /// In en, this message translates to:
  /// **'I seek forgiveness from Allah, my Lord, and turn to Him'**
  String get meaningIstighfar;

  /// No description provided for @meaningTahlil.
  ///
  /// In en, this message translates to:
  /// **'There is no god but Allah'**
  String get meaningTahlil;

  /// No description provided for @meaningHawqala.
  ///
  /// In en, this message translates to:
  /// **'There is no power and no strength except with Allah'**
  String get meaningHawqala;

  /// No description provided for @meaningSubhanAllahWaBihamdihi.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah and praise be to Him'**
  String get meaningSubhanAllahWaBihamdihi;

  /// No description provided for @meaningAfw.
  ///
  /// In en, this message translates to:
  /// **'(I ask for) pardon'**
  String get meaningAfw;

  /// No description provided for @meaningFaraj.
  ///
  /// In en, this message translates to:
  /// **'O Allah, hasten the relief of Your guardian'**
  String get meaningFaraj;

  /// No description provided for @meaningDhikrullah.
  ///
  /// In en, this message translates to:
  /// **'Remembrance of Allah'**
  String get meaningDhikrullah;

  /// No description provided for @jafariCalendar.
  ///
  /// In en, this message translates to:
  /// **'Jafari Islamic Calendar'**
  String get jafariCalendar;

  /// No description provided for @monthEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'{month} {year} AH  —  Events'**
  String monthEventsTitle(String month, int year);

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String eventsCount(int count);

  /// No description provided for @noEventsDay.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get noEventsDay;

  /// No description provided for @noEventsMonth.
  ///
  /// In en, this message translates to:
  /// **'No events this month'**
  String get noEventsMonth;

  /// No description provided for @typeEid.
  ///
  /// In en, this message translates to:
  /// **'Eid'**
  String get typeEid;

  /// No description provided for @typeMartyrdom.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom'**
  String get typeMartyrdom;

  /// No description provided for @typeBirth.
  ///
  /// In en, this message translates to:
  /// **'Birth'**
  String get typeBirth;

  /// No description provided for @typeFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get typeFasting;

  /// No description provided for @typeSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get typeSpecial;

  /// No description provided for @desc_1_1.
  ///
  /// In en, this message translates to:
  /// **'The first day of the Islamic lunar year marks the beginning of Muharram, the sacred month of mourning and remembrance.'**
  String get desc_1_1;

  /// No description provided for @desc_1_10.
  ///
  /// In en, this message translates to:
  /// **'The Day of Ashura. The beloved grandson of the Prophet, Imam Husayn ibn Ali (AS), was martyred in Karbala for truth and justice.'**
  String get desc_1_10;

  /// No description provided for @desc_3_17.
  ///
  /// In en, this message translates to:
  /// **'The birth anniversary of the Holy Prophet Muhammad (PBUH) and Imam Jafar al-Sadiq (AS).'**
  String get desc_3_17;

  /// No description provided for @desc_10_1.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr is the festival of breaking the fast after the blessed month of Ramadan.'**
  String get desc_10_1;

  /// No description provided for @desc_12_10.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha commemorates Prophet Ibrahim\'s willingness to sacrifice his son Ismail as an act of obedience to Allah.'**
  String get desc_12_10;

  /// No description provided for @desc_12_18.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Ghadir celebrates the declaration of Imam Ali (AS) as the successor of Prophet Muhammad (PBUH).'**
  String get desc_12_18;

  /// No description provided for @descMartyrdom.
  ///
  /// In en, this message translates to:
  /// **'A day of mourning and remembrance for one of the holy personalities of Ahlul Bayt (AS).'**
  String get descMartyrdom;

  /// No description provided for @descBirth.
  ///
  /// In en, this message translates to:
  /// **'A day of celebration marking the blessed birth of one of the holy personalities of the Prophet\'s household (AS).'**
  String get descBirth;

  /// No description provided for @descEid.
  ///
  /// In en, this message translates to:
  /// **'A blessed celebration in the Islamic calendar observed with prayer and gratitude.'**
  String get descEid;

  /// No description provided for @descSpecial.
  ///
  /// In en, this message translates to:
  /// **'A special occasion in the Islamic calendar observed with prayer and remembrance.'**
  String get descSpecial;

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabi\' al-Awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabi\' al-Thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Awwal'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Thani'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Sha\'ban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qi\'dah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show Translation'**
  String get showTranslation;

  /// No description provided for @arabicFont.
  ///
  /// In en, this message translates to:
  /// **'Arabic Font'**
  String get arabicFont;

  /// No description provided for @translationFont.
  ///
  /// In en, this message translates to:
  /// **'Translation Font'**
  String get translationFont;

  /// No description provided for @enableAzan.
  ///
  /// In en, this message translates to:
  /// **'Enable Azan (Prayer Alarm)'**
  String get enableAzan;

  /// No description provided for @enableAzanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-play Azan at prayer times'**
  String get enableAzanSubtitle;

  /// No description provided for @eventNotifications.
  ///
  /// In en, this message translates to:
  /// **'Islamic Event Notifications'**
  String get eventNotifications;

  /// No description provided for @eventNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified of upcoming events'**
  String get eventNotificationsSubtitle;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @azanNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} Azan'**
  String azanNotificationTitle(String prayer);

  /// No description provided for @azanNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It is time for {prayer} prayer'**
  String azanNotificationBody(String prayer);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @islamicEventsChannel.
  ///
  /// In en, this message translates to:
  /// **'Islamic Events'**
  String get islamicEventsChannel;

  /// No description provided for @islamicEventsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Notifications for important Islamic events and dates'**
  String get islamicEventsChannelDescription;

  /// No description provided for @ziyaratProphet.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Prophet Muhammad ﷺ'**
  String get ziyaratProphet;

  /// No description provided for @ziyaratFatima.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Bibi Fatima (sa)'**
  String get ziyaratFatima;

  /// No description provided for @ziyaratAli.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Ali (as)'**
  String get ziyaratAli;

  /// No description provided for @ziyaratHasan.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Hasan (as)'**
  String get ziyaratHasan;

  /// No description provided for @ziyaratAshura.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat-e-Ashura'**
  String get ziyaratAshura;

  /// No description provided for @ziyaratShuhada.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Shuhada Karbala'**
  String get ziyaratShuhada;

  /// No description provided for @ziyaratSajjad.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Zain-ul-Abideen (as)'**
  String get ziyaratSajjad;

  /// No description provided for @ziyaratBaqir.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Baqir (as)'**
  String get ziyaratBaqir;

  /// No description provided for @ziyaratSadiq.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Jafar Sadiq (as)'**
  String get ziyaratSadiq;

  /// No description provided for @ziyaratKazim.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Musa Kazim (as)'**
  String get ziyaratKazim;

  /// No description provided for @ziyaratRida.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Ali Raza (as)'**
  String get ziyaratRida;

  /// No description provided for @ziyaratTaqi.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Muhammad Taqi (as)'**
  String get ziyaratTaqi;

  /// No description provided for @ziyaratNaqi.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Ali Naqi (as)'**
  String get ziyaratNaqi;

  /// No description provided for @ziyaratAskari.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Hasan Askari (as)'**
  String get ziyaratAskari;

  /// No description provided for @ziyaratMahdi.
  ///
  /// In en, this message translates to:
  /// **'Ziyarat - Imam Mehdi (atfs)'**
  String get ziyaratMahdi;

  /// No description provided for @duaMarifatImam.
  ///
  /// In en, this message translates to:
  /// **'Dua Marifat Imam'**
  String get duaMarifatImam;

  /// No description provided for @event_1_1.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get event_1_1;

  /// No description provided for @event_1_2.
  ///
  /// In en, this message translates to:
  /// **'Arrival of Imam Hussain (AS) in Karbala'**
  String get event_1_2;

  /// No description provided for @event_1_7.
  ///
  /// In en, this message translates to:
  /// **'Water Blocked on Ahl al-Bayt'**
  String get event_1_7;

  /// No description provided for @event_1_9.
  ///
  /// In en, this message translates to:
  /// **'Tasu\'a — Eve of Ashura'**
  String get event_1_9;

  /// No description provided for @event_1_10.
  ///
  /// In en, this message translates to:
  /// **'Ashura — Martyrdom of Imam Hussain (AS)'**
  String get event_1_10;

  /// No description provided for @event_1_25.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Ali al-Sajjad (AS)'**
  String get event_1_25;

  /// No description provided for @event_2_7.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Hasan al-Mujtaba (AS)'**
  String get event_2_7;

  /// No description provided for @event_2_13.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Sayyida Sakina (SA)'**
  String get event_2_13;

  /// No description provided for @event_2_20.
  ///
  /// In en, this message translates to:
  /// **'Arba\'een — 40th Day of Ashura'**
  String get event_2_20;

  /// No description provided for @event_2_28.
  ///
  /// In en, this message translates to:
  /// **'Death of Prophet Muhammad (PBUH)'**
  String get event_2_28;

  /// No description provided for @event_2_30.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Ali al-Rida (AS)'**
  String get event_2_30;

  /// No description provided for @event_3_8.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Hasan al-Askari (AS)'**
  String get event_3_8;

  /// No description provided for @event_3_9.
  ///
  /// In en, this message translates to:
  /// **'Eid-e-Zahra — Start of Imam Mahdi Imamate'**
  String get event_3_9;

  /// No description provided for @event_3_17.
  ///
  /// In en, this message translates to:
  /// **'Birth of Prophet Muhammad (PBUH) & Imam Sadiq (AS)'**
  String get event_3_17;

  /// No description provided for @event_4_8.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Hasan al-Askari (AS)'**
  String get event_4_8;

  /// No description provided for @event_4_10.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Sayyida Fatima Masuma (SA)'**
  String get event_4_10;

  /// No description provided for @event_5_5.
  ///
  /// In en, this message translates to:
  /// **'Birth of Sayyida Zainab (SA)'**
  String get event_5_5;

  /// No description provided for @event_5_13.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Sayyida Fatima al-Zahra (SA) - 1st narration'**
  String get event_5_13;

  /// No description provided for @event_6_3.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Sayyida Fatima al-Zahra (SA)'**
  String get event_6_3;

  /// No description provided for @event_6_20.
  ///
  /// In en, this message translates to:
  /// **'Birth of Sayyida Fatima al-Zahra (SA)'**
  String get event_6_20;

  /// No description provided for @event_7_1.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Muhammad al-Baqir (AS)'**
  String get event_7_1;

  /// No description provided for @event_7_3.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Ali al-Hadi (AS)'**
  String get event_7_3;

  /// No description provided for @event_7_10.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Muhammad al-Jawad (AS)'**
  String get event_7_10;

  /// No description provided for @event_7_13.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Ali ibn Abi Talib (AS) in Ka\'bah'**
  String get event_7_13;

  /// No description provided for @event_7_25.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Musa al-Kadhim (AS)'**
  String get event_7_25;

  /// No description provided for @event_7_27.
  ///
  /// In en, this message translates to:
  /// **'Mab\'ath — Prophet\'s Mission Day'**
  String get event_7_27;

  /// No description provided for @event_8_3.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Husayn (AS)'**
  String get event_8_3;

  /// No description provided for @event_8_4.
  ///
  /// In en, this message translates to:
  /// **'Birth of Hazrat Abbas (AS)'**
  String get event_8_4;

  /// No description provided for @event_8_5.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Ali ibn Husayn (AS)'**
  String get event_8_5;

  /// No description provided for @event_8_11.
  ///
  /// In en, this message translates to:
  /// **'Birth of Hazrat Ali al-Akbar (AS)'**
  String get event_8_11;

  /// No description provided for @event_8_15.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Mahdi (AJFS)'**
  String get event_8_15;

  /// No description provided for @event_9_1.
  ///
  /// In en, this message translates to:
  /// **'Start of Ramadan'**
  String get event_9_1;

  /// No description provided for @event_9_10.
  ///
  /// In en, this message translates to:
  /// **'Death of Lady Khadija (SA)'**
  String get event_9_10;

  /// No description provided for @event_9_15.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Hasan al-Mujtaba (AS)'**
  String get event_9_15;

  /// No description provided for @event_9_19.
  ///
  /// In en, this message translates to:
  /// **'Imam Ali (AS) Struck in Kufa Mosque'**
  String get event_9_19;

  /// No description provided for @event_9_21.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Ali (AS)'**
  String get event_9_21;

  /// No description provided for @event_9_23.
  ///
  /// In en, this message translates to:
  /// **'Laylat al-Qadr (The Night of Power)'**
  String get event_9_23;

  /// No description provided for @event_10_1.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get event_10_1;

  /// No description provided for @event_10_8.
  ///
  /// In en, this message translates to:
  /// **'Demolition of Baqi Cemetery'**
  String get event_10_8;

  /// No description provided for @event_10_25.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Jafar al-Sadiq (AS)'**
  String get event_10_25;

  /// No description provided for @event_11_1.
  ///
  /// In en, this message translates to:
  /// **'Birth of Sayyida Fatima Masuma (SA)'**
  String get event_11_1;

  /// No description provided for @event_11_11.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Ali al-Rida (AS)'**
  String get event_11_11;

  /// No description provided for @event_11_29.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Muhammad al-Jawad (AS)'**
  String get event_11_29;

  /// No description provided for @event_12_1.
  ///
  /// In en, this message translates to:
  /// **'Marriage of Imam Ali & Lady Fatima (SA)'**
  String get event_12_1;

  /// No description provided for @event_12_7.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Muhammad al-Baqir (AS)'**
  String get event_12_7;

  /// No description provided for @event_12_9.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah & Martyrdom of Muslim ibn Aqeel'**
  String get event_12_9;

  /// No description provided for @event_12_10.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get event_12_10;

  /// No description provided for @event_12_15.
  ///
  /// In en, this message translates to:
  /// **'Birth of Imam Ali al-Hadi (AS)'**
  String get event_12_15;

  /// No description provided for @event_12_18.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Ghadir — Appointment of Imam Ali'**
  String get event_12_18;

  /// No description provided for @event_12_24.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Mubahala'**
  String get event_12_24;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'en',
    'fa',
    'fr',
    'hi',
    'id',
    'ml',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ml':
      return AppLocalizationsMl();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
