// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shia Quran and Dua App';

  @override
  String get splashSubtitle => 'Quran, Duas & Prayer Times';

  @override
  String get quickAccess => 'Quick Access';

  @override
  String get navQuran => 'Quran';

  @override
  String get navDua => 'Dua';

  @override
  String get navTasbih => 'Tasbih';

  @override
  String get navQibla => 'Qibla';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navSettings => 'Settings';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get comingSoonBody =>
      'Please be patient,\nthis feature will arrive very soon.';

  @override
  String get ok => 'OK';

  @override
  String get upcomingEvent => 'UPCOMING EVENT';

  @override
  String get nextEvent => 'Next Event';

  @override
  String get viewCalendar => 'View Calendar';

  @override
  String get nextPrayer => 'Next Prayer';

  @override
  String get today => 'Today';

  @override
  String get specialDay => 'Special Day';

  @override
  String yearAH(int year) {
    return '$year AH';
  }

  @override
  String get hijriDateTitle => 'Islamic Date (Hijri)';

  @override
  String get hijriDate => 'Hijri Date';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerSunset => 'Sunset';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerMidnight => 'Midnight';

  @override
  String get prayerTimes => 'Prayer Times';

  @override
  String get detectingLocation => 'Detecting location...';

  @override
  String get retry => 'Retry';

  @override
  String get calculatingTimes => 'Calculating times...';

  @override
  String get canCombineWithAsr => 'Can combine with Asr';

  @override
  String get canCombineWithIsha => 'Can combine with Isha';

  @override
  String get customAlarms => 'Custom alarms';

  @override
  String get add => 'Add';

  @override
  String get customAlarmsHint =>
      'Set your own daily reminders. Prayer-time azan alarms stay separate.';

  @override
  String get noCustomAlarms => 'No custom alarms yet.';

  @override
  String get reminder => 'Reminder';

  @override
  String get newAlarm => 'New alarm';

  @override
  String get label => 'Label';

  @override
  String get time => 'Time';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get jafariFiqh => 'Jafari Fiqh';

  @override
  String get location => 'Location';

  @override
  String get locationNotSet => 'Location not set';

  @override
  String get locationNotSetBody =>
      'Choose your city or allow location access to see prayer times and the Qibla direction.';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get chooseCity => 'Choose city manually';

  @override
  String get searchCity => 'Search city or country';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String get searching => 'Searching...';

  @override
  String get offlineCitiesOnly => 'Offline – showing built-in cities only';

  @override
  String get locationServicesOff =>
      'Location services are turned off. Turn them on, or choose your city manually.';

  @override
  String get locationPermissionDenied =>
      'Location permission was denied. Allow it, or choose your city manually.';

  @override
  String get locationPermissionDeniedForever =>
      'Location permission is permanently denied. Enable it in app settings, or choose your city manually.';

  @override
  String get locationApproximate =>
      'Approximate location is being used. Times may differ by a minute or two.';

  @override
  String get locationUnavailable =>
      'Your location could not be found. Please choose your city manually.';

  @override
  String get openLocationSettings => 'Open Location Settings';

  @override
  String get openAppSettings => 'Open App Settings';

  @override
  String get locationSourceGps => 'Detected by GPS';

  @override
  String get locationSourceManual => 'Chosen manually';

  @override
  String get prayerSettings => 'Prayer time settings';

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get methodJafari => 'Shia Ithna-Ashari (Jafari, Qum)';

  @override
  String get methodTehran => 'Institute of Geophysics, Tehran';

  @override
  String get manualAdjustments => 'Manual adjustments';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get resetAdjustments => 'Reset adjustments';

  @override
  String get qiblaCompass => 'Qibla Compass';

  @override
  String get locationServicesDisabledTitle => 'Location Services Disabled';

  @override
  String get locationPermissionDeniedTitle => 'Location Permission Denied';

  @override
  String get connectionError => 'Connection Error';

  @override
  String get compassImageMissing => 'Compass Image Missing';

  @override
  String get qibla => 'Qibla';

  @override
  String get heading => 'Heading';

  @override
  String get faceQibla => 'Face the Qibla direction';

  @override
  String get calibrateCompass =>
      'If the direction looks wrong, move your phone in a figure-8 to calibrate the compass.';

  @override
  String get compassUnavailable =>
      'This device has no compass sensor. The Qibla bearing from north is shown instead.';

  @override
  String get holyQuran => 'The Holy Quran';

  @override
  String get tabSurah => 'Surah';

  @override
  String get tabParah => 'Parah';

  @override
  String get noSurahsFound => 'No Surahs found.';

  @override
  String get noVersesFound => 'No verses found.';

  @override
  String errorPlayingAudio(String error) {
    return 'Error playing audio: $error';
  }

  @override
  String parahNumber(int number) {
    return 'Parah $number';
  }

  @override
  String surahNumber(int number) {
    return 'Surah $number';
  }

  @override
  String get surahPrefix => 'Surah';

  @override
  String get quranTranslation => 'Quran translation';

  @override
  String get translationLanguage => 'Translation Language';

  @override
  String get additionalTranslations => 'Also show (optional)';

  @override
  String translatorName(String name) {
    return 'Translator: $name';
  }

  @override
  String get translationSourceNote =>
      'Translations are shown verbatim from Tanzil.net (tanzil.net/trans). Arabic text: King Fahd Complex Uthmanic Hafs.';

  @override
  String get translationSources => 'Translation sources';

  @override
  String get holyDuas => 'Holy Duas';

  @override
  String get duasSubtitle => 'Collections & Classic Supplications';

  @override
  String get searchDuasTitles => 'Search duas, titles...';

  @override
  String get searchDuas => 'Search duas...';

  @override
  String get noDuasFound => 'No duas found';

  @override
  String get duaCollections => 'Dua Collections';

  @override
  String get supplications => 'Supplications';

  @override
  String get duasForEveryOccasion => 'Duas for every occasion';

  @override
  String get taqeebatNamaz => 'Taqeebat Namaz';

  @override
  String get postPrayerSupplications => 'Post-prayer supplications';

  @override
  String get postPrayerSupplicationsTitle => 'Post-Prayer Supplications';

  @override
  String get adhkarAfterPrayer => 'Adhkar and duas recited after each prayer';

  @override
  String get daywiseDuas => 'Day-wise Duas';

  @override
  String get weeklySupplications => 'Weekly supplications';

  @override
  String get famousDuas => 'Famous Duas';

  @override
  String get famousDuasSubtitle => 'Kumayl, Nudba, Jawshan & more';

  @override
  String get otherDuas => 'Other Duas';

  @override
  String get favorites => 'Favorites';

  @override
  String get dailyDua => 'Daily Dua';

  @override
  String get duaNabi => 'Dua Nabi';

  @override
  String get ziyarat => 'Ziyarat';

  @override
  String get otherImportant => 'Other Important';

  @override
  String get otherImportantDuas => 'Other Important Duas';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duas',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count supplications',
      one: '1 supplication',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 Supplications';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'Section $number';
  }

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noDuasInCategory => 'No duas in this category';

  @override
  String get translation => 'Translation';

  @override
  String get transliteration => 'Transliteration';

  @override
  String get englishTranslation => 'English Translation';

  @override
  String get urduTranslation => 'Urdu Translation';

  @override
  String get importance => 'Importance';

  @override
  String get instructions => 'Instructions';

  @override
  String get benefits => 'Benefits';

  @override
  String get failedToLoadDuas => 'Failed to load duas';

  @override
  String get noTaqeebatLoaded => 'No Taqeebat loaded';

  @override
  String get noData => 'No data';

  @override
  String get fajrDawn => 'Fajr (Dawn)';

  @override
  String get dhuhrAsr => 'Dhuhr / Asr';

  @override
  String get asrAfternoon => 'Asr (Afternoon)';

  @override
  String get maghribSunset => 'Maghrib (Sunset)';

  @override
  String get ishaNight => 'Isha (Night)';

  @override
  String get duaLibrary => 'Mafatih Library';

  @override
  String get duaLibrarySubtitle =>
      'Duas, Ziyarat & Sahifa – Arabic, Urdu, English';

  @override
  String get catSahifa => 'Sahifa Sajjadiya';

  @override
  String get catZiyarat => 'Ziyarat';

  @override
  String get catRamadhan => 'Ramadan';

  @override
  String get catSalaat => 'Prayers (Salat)';

  @override
  String get catFamous => 'Famous Duas';

  @override
  String get catDhulhijjah => 'Dhu al-Hijjah';

  @override
  String get catDaily => 'Daily Duas';

  @override
  String get catRajab => 'Rajab';

  @override
  String get catShaban => 'Sha\'ban';

  @override
  String get catMuharramEid => 'Muharram & Eids';

  @override
  String get catWeek => 'Days of the Week';

  @override
  String get sources => 'Sources';

  @override
  String sourceLabel(String source) {
    return 'Source: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'Urdu: $source';
  }

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get unlimited => 'Unlimited';

  @override
  String ofTarget(String target) {
    return 'of $target';
  }

  @override
  String get completed => 'Completed!';

  @override
  String nextDhikr(int count, String name) {
    return 'Next: $name  ×$count';
  }

  @override
  String get tapToBegin => 'Tap to begin';

  @override
  String remainingCount(int count) {
    return '$count remaining';
  }

  @override
  String get dhikrNoLimit => 'Dhikrullah · No limit';

  @override
  String get tapToCount => 'Tap to count';

  @override
  String get chooseDhikr => 'Choose dhikr';

  @override
  String get customDhikr => 'Custom dhikr';

  @override
  String get addCustomDhikr => 'Add custom dhikr';

  @override
  String get dhikrText => 'Dhikr text';

  @override
  String get target => 'Target';

  @override
  String get noLimit => 'No limit';

  @override
  String get targetReached => 'Target reached';

  @override
  String get delete => 'Delete';

  @override
  String get meaningAllahuAkbar => 'Allah is the Greatest';

  @override
  String get meaningAlhamdulillah => 'All praise be to Allah';

  @override
  String get meaningSubhanAllah => 'Glory be to Allah';

  @override
  String get meaningSalawat =>
      'O Allah, bless Muhammad and the family of Muhammad';

  @override
  String get meaningIstighfar =>
      'I seek forgiveness from Allah, my Lord, and turn to Him';

  @override
  String get meaningTahlil => 'There is no god but Allah';

  @override
  String get meaningHawqala =>
      'There is no power and no strength except with Allah';

  @override
  String get meaningSubhanAllahWaBihamdihi =>
      'Glory be to Allah and praise be to Him';

  @override
  String get meaningAfw => '(I ask for) pardon';

  @override
  String get meaningFaraj => 'O Allah, hasten the relief of Your guardian';

  @override
  String get meaningDhikrullah => 'Remembrance of Allah';

  @override
  String get jafariCalendar => 'Jafari Islamic Calendar';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year AH  —  Events';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'No events on this day';

  @override
  String get noEventsMonth => 'No events this month';

  @override
  String get typeEid => 'Eid';

  @override
  String get typeMartyrdom => 'Martyrdom';

  @override
  String get typeBirth => 'Birth';

  @override
  String get typeFasting => 'Fasting';

  @override
  String get typeSpecial => 'Special';

  @override
  String get desc_1_1 =>
      'The first day of the Islamic lunar year marks the beginning of Muharram, the sacred month of mourning and remembrance.';

  @override
  String get desc_1_10 =>
      'The Day of Ashura. The beloved grandson of the Prophet, Imam Husayn ibn Ali (AS), was martyred in Karbala for truth and justice.';

  @override
  String get desc_3_17 =>
      'The birth anniversary of the Holy Prophet Muhammad (PBUH) and Imam Jafar al-Sadiq (AS).';

  @override
  String get desc_10_1 =>
      'Eid al-Fitr is the festival of breaking the fast after the blessed month of Ramadan.';

  @override
  String get desc_12_10 =>
      'Eid al-Adha commemorates Prophet Ibrahim\'s willingness to sacrifice his son Ismail as an act of obedience to Allah.';

  @override
  String get desc_12_18 =>
      'Eid al-Ghadir celebrates the declaration of Imam Ali (AS) as the successor of Prophet Muhammad (PBUH).';

  @override
  String get descMartyrdom =>
      'A day of mourning and remembrance for one of the holy personalities of Ahlul Bayt (AS).';

  @override
  String get descBirth =>
      'A day of celebration marking the blessed birth of one of the holy personalities of the Prophet\'s household (AS).';

  @override
  String get descEid =>
      'A blessed celebration in the Islamic calendar observed with prayer and gratitude.';

  @override
  String get descSpecial =>
      'A special occasion in the Islamic calendar observed with prayer and remembrance.';

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi\' al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi\' al-Thani';

  @override
  String get hijriMonth5 => 'Jumada al-Awwal';

  @override
  String get hijriMonth6 => 'Jumada al-Thani';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Sha\'ban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qi\'dah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String get settings => 'Settings';

  @override
  String get showTranslation => 'Show Translation';

  @override
  String get arabicFont => 'Arabic Font';

  @override
  String get translationFont => 'Translation Font';

  @override
  String get enableAzan => 'Enable Azan (Prayer Alarm)';

  @override
  String get enableAzanSubtitle => 'Auto-play Azan at prayer times';

  @override
  String get eventNotifications => 'Islamic Event Notifications';

  @override
  String get eventNotificationsSubtitle => 'Get notified of upcoming events';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get appLanguage => 'App language';

  @override
  String get systemDefault => 'System default';

  @override
  String azanNotificationTitle(String prayer) {
    return '$prayer Azan';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'It is time for $prayer prayer';
  }

  @override
  String get stop => 'Stop';

  @override
  String get islamicEventsChannel => 'Islamic Events';

  @override
  String get islamicEventsChannelDescription =>
      'Notifications for important Islamic events and dates';

  @override
  String get ziyaratProphet => 'Ziyarat - Prophet Muhammad ﷺ';

  @override
  String get ziyaratFatima => 'Ziyarat - Bibi Fatima (sa)';

  @override
  String get ziyaratAli => 'Ziyarat - Imam Ali (as)';

  @override
  String get ziyaratHasan => 'Ziyarat - Imam Hasan (as)';

  @override
  String get ziyaratAshura => 'Ziyarat-e-Ashura';

  @override
  String get ziyaratShuhada => 'Ziyarat - Shuhada Karbala';

  @override
  String get ziyaratSajjad => 'Ziyarat - Imam Zain-ul-Abideen (as)';

  @override
  String get ziyaratBaqir => 'Ziyarat - Imam Baqir (as)';

  @override
  String get ziyaratSadiq => 'Ziyarat - Imam Jafar Sadiq (as)';

  @override
  String get ziyaratKazim => 'Ziyarat - Imam Musa Kazim (as)';

  @override
  String get ziyaratRida => 'Ziyarat - Imam Ali Raza (as)';

  @override
  String get ziyaratTaqi => 'Ziyarat - Imam Muhammad Taqi (as)';

  @override
  String get ziyaratNaqi => 'Ziyarat - Imam Ali Naqi (as)';

  @override
  String get ziyaratAskari => 'Ziyarat - Imam Hasan Askari (as)';

  @override
  String get ziyaratMahdi => 'Ziyarat - Imam Mehdi (atfs)';

  @override
  String get duaMarifatImam => 'Dua Marifat Imam';

  @override
  String get event_1_1 => 'Islamic New Year';

  @override
  String get event_1_2 => 'Arrival of Imam Hussain (AS) in Karbala';

  @override
  String get event_1_7 => 'Water Blocked on Ahl al-Bayt';

  @override
  String get event_1_9 => 'Tasu\'a — Eve of Ashura';

  @override
  String get event_1_10 => 'Ashura — Martyrdom of Imam Hussain (AS)';

  @override
  String get event_1_25 => 'Martyrdom of Imam Ali al-Sajjad (AS)';

  @override
  String get event_2_7 => 'Martyrdom of Imam Hasan al-Mujtaba (AS)';

  @override
  String get event_2_13 => 'Martyrdom of Sayyida Sakina (SA)';

  @override
  String get event_2_20 => 'Arba\'een — 40th Day of Ashura';

  @override
  String get event_2_28 => 'Death of Prophet Muhammad (PBUH)';

  @override
  String get event_2_30 => 'Martyrdom of Imam Ali al-Rida (AS)';

  @override
  String get event_3_8 => 'Martyrdom of Imam Hasan al-Askari (AS)';

  @override
  String get event_3_9 => 'Eid-e-Zahra — Start of Imam Mahdi Imamate';

  @override
  String get event_3_17 => 'Birth of Prophet Muhammad (PBUH) & Imam Sadiq (AS)';

  @override
  String get event_4_8 => 'Birth of Imam Hasan al-Askari (AS)';

  @override
  String get event_4_10 => 'Martyrdom of Sayyida Fatima Masuma (SA)';

  @override
  String get event_5_5 => 'Birth of Sayyida Zainab (SA)';

  @override
  String get event_5_13 =>
      'Martyrdom of Sayyida Fatima al-Zahra (SA) - 1st narration';

  @override
  String get event_6_3 => 'Martyrdom of Sayyida Fatima al-Zahra (SA)';

  @override
  String get event_6_20 => 'Birth of Sayyida Fatima al-Zahra (SA)';

  @override
  String get event_7_1 => 'Birth of Imam Muhammad al-Baqir (AS)';

  @override
  String get event_7_3 => 'Martyrdom of Imam Ali al-Hadi (AS)';

  @override
  String get event_7_10 => 'Birth of Imam Muhammad al-Jawad (AS)';

  @override
  String get event_7_13 => 'Birth of Imam Ali ibn Abi Talib (AS) in Ka\'bah';

  @override
  String get event_7_25 => 'Martyrdom of Imam Musa al-Kadhim (AS)';

  @override
  String get event_7_27 => 'Mab\'ath — Prophet\'s Mission Day';

  @override
  String get event_8_3 => 'Birth of Imam Husayn (AS)';

  @override
  String get event_8_4 => 'Birth of Hazrat Abbas (AS)';

  @override
  String get event_8_5 => 'Birth of Imam Ali ibn Husayn (AS)';

  @override
  String get event_8_11 => 'Birth of Hazrat Ali al-Akbar (AS)';

  @override
  String get event_8_15 => 'Birth of Imam Mahdi (AJFS)';

  @override
  String get event_9_1 => 'Start of Ramadan';

  @override
  String get event_9_10 => 'Death of Lady Khadija (SA)';

  @override
  String get event_9_15 => 'Birth of Imam Hasan al-Mujtaba (AS)';

  @override
  String get event_9_19 => 'Imam Ali (AS) Struck in Kufa Mosque';

  @override
  String get event_9_21 => 'Martyrdom of Imam Ali (AS)';

  @override
  String get event_9_23 => 'Laylat al-Qadr (The Night of Power)';

  @override
  String get event_10_1 => 'Eid al-Fitr';

  @override
  String get event_10_8 => 'Demolition of Baqi Cemetery';

  @override
  String get event_10_25 => 'Martyrdom of Imam Jafar al-Sadiq (AS)';

  @override
  String get event_11_1 => 'Birth of Sayyida Fatima Masuma (SA)';

  @override
  String get event_11_11 => 'Birth of Imam Ali al-Rida (AS)';

  @override
  String get event_11_29 => 'Martyrdom of Imam Muhammad al-Jawad (AS)';

  @override
  String get event_12_1 => 'Marriage of Imam Ali & Lady Fatima (SA)';

  @override
  String get event_12_7 => 'Martyrdom of Imam Muhammad al-Baqir (AS)';

  @override
  String get event_12_9 => 'Day of Arafah & Martyrdom of Muslim ibn Aqeel';

  @override
  String get event_12_10 => 'Eid al-Adha';

  @override
  String get event_12_15 => 'Birth of Imam Ali al-Hadi (AS)';

  @override
  String get event_12_18 => 'Eid al-Ghadir — Appointment of Imam Ali';

  @override
  String get event_12_24 => 'Eid al-Mubahala';
}
