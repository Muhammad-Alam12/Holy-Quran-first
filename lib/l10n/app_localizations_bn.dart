// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'শিয়া কুরআন ও দোয়া অ্যাপ';

  @override
  String get splashSubtitle => 'কুরআন, দোয়া ও নামাজের সময়';

  @override
  String get quickAccess => 'দ্রুত প্রবেশ';

  @override
  String get navQuran => 'কুরআন';

  @override
  String get navDua => 'দোয়া';

  @override
  String get navTasbih => 'তাসবিহ';

  @override
  String get navQibla => 'কিবলা';

  @override
  String get navCalendar => 'ক্যালেন্ডার';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get comingSoonBody =>
      'অনুগ্রহ করে অপেক্ষা করুন,\nএই সুবিধাটি খুব শীঘ্রই আসবে।';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get upcomingEvent => 'আসন্ন উপলক্ষ';

  @override
  String get nextEvent => 'পরবর্তী উপলক্ষ';

  @override
  String get viewCalendar => 'ক্যালেন্ডার দেখুন';

  @override
  String get nextPrayer => 'পরবর্তী নামাজ';

  @override
  String get today => 'আজ';

  @override
  String get specialDay => 'বিশেষ দিন';

  @override
  String yearAH(int year) {
    return '$year হিজরি';
  }

  @override
  String get hijriDateTitle => 'ইসলামি তারিখ (হিজরি)';

  @override
  String get hijriDate => 'হিজরি তারিখ';

  @override
  String get prayerImsak => 'ইমসাক';

  @override
  String get prayerFajr => 'ফজর';

  @override
  String get prayerSunrise => 'সূর্যোদয়';

  @override
  String get prayerDhuhr => 'জোহর';

  @override
  String get prayerAsr => 'আসর';

  @override
  String get prayerSunset => 'সূর্যাস্ত';

  @override
  String get prayerMaghrib => 'মাগরিব';

  @override
  String get prayerIsha => 'ইশা';

  @override
  String get prayerMidnight => 'মধ্যরাত';

  @override
  String get prayerTimes => 'নামাজের সময়';

  @override
  String get detectingLocation => 'অবস্থান নির্ণয় করা হচ্ছে...';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get calculatingTimes => 'সময় হিসাব করা হচ্ছে...';

  @override
  String get canCombineWithAsr => 'আসরের সাথে একত্রে পড়া যায়';

  @override
  String get canCombineWithIsha => 'ইশার সাথে একত্রে পড়া যায়';

  @override
  String get customAlarms => 'নিজস্ব অ্যালার্ম';

  @override
  String get add => 'যোগ করুন';

  @override
  String get customAlarmsHint =>
      'নিজের দৈনিক রিমাইন্ডার সেট করুন। নামাজের সময়ের আজান অ্যালার্ম আলাদা থাকবে।';

  @override
  String get noCustomAlarms => 'এখনও কোনো নিজস্ব অ্যালার্ম নেই।';

  @override
  String get reminder => 'রিমাইন্ডার';

  @override
  String get newAlarm => 'নতুন অ্যালার্ম';

  @override
  String get label => 'নাম';

  @override
  String get time => 'সময়';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get jafariFiqh => 'জাফরি ফিকহ';

  @override
  String get location => 'অবস্থান';

  @override
  String get locationNotSet => 'অবস্থান নির্ধারিত নয়';

  @override
  String get locationNotSetBody =>
      'নামাজের সময় ও কিবলার দিক দেখতে আপনার শহর বেছে নিন বা অবস্থানের অনুমতি দিন।';

  @override
  String get useMyLocation => 'আমার বর্তমান অবস্থান ব্যবহার করুন';

  @override
  String get chooseCity => 'নিজে শহর বেছে নিন';

  @override
  String get searchCity => 'শহর বা দেশ খুঁজুন';

  @override
  String get noCitiesFound => 'কোনো শহর পাওয়া যায়নি';

  @override
  String get searching => 'খোঁজা হচ্ছে...';

  @override
  String get offlineCitiesOnly =>
      'অফলাইন – শুধু অ্যাপের ভেতরের শহরগুলো দেখানো হচ্ছে';

  @override
  String get locationServicesOff =>
      'লোকেশন সার্ভিস বন্ধ। এটি চালু করুন অথবা নিজে শহর বেছে নিন।';

  @override
  String get locationPermissionDenied =>
      'অবস্থানের অনুমতি দেওয়া হয়নি। অনুমতি দিন অথবা নিজে শহর বেছে নিন।';

  @override
  String get locationPermissionDeniedForever =>
      'অবস্থানের অনুমতি স্থায়ীভাবে বন্ধ। অ্যাপ সেটিংসে চালু করুন অথবা নিজে শহর বেছে নিন।';

  @override
  String get locationApproximate =>
      'আনুমানিক অবস্থান ব্যবহার হচ্ছে। সময়ে এক-দুই মিনিটের পার্থক্য হতে পারে।';

  @override
  String get locationUnavailable =>
      'আপনার অবস্থান পাওয়া যায়নি। অনুগ্রহ করে নিজে শহর বেছে নিন।';

  @override
  String get openLocationSettings => 'লোকেশন সেটিংস খুলুন';

  @override
  String get openAppSettings => 'অ্যাপ সেটিংস খুলুন';

  @override
  String get locationSourceGps => 'GPS দিয়ে নির্ণীত';

  @override
  String get locationSourceManual => 'নিজে বেছে নেওয়া';

  @override
  String get prayerSettings => 'নামাজের সময়ের সেটিংস';

  @override
  String get calculationMethod => 'হিসাবের পদ্ধতি';

  @override
  String get methodJafari => 'শিয়া ইসনা আশারি (জাফরি, কোম)';

  @override
  String get methodTehran => 'ভূপদার্থবিদ্যা ইনস্টিটিউট, তেহরান';

  @override
  String get manualAdjustments => 'ম্যানুয়াল সমন্বয়';

  @override
  String minutesValue(int minutes) {
    return '$minutes মিনিট';
  }

  @override
  String get resetAdjustments => 'সমন্বয় রিসেট করুন';

  @override
  String get qiblaCompass => 'কিবলা কম্পাস';

  @override
  String get locationServicesDisabledTitle => 'লোকেশন সার্ভিস বন্ধ';

  @override
  String get locationPermissionDeniedTitle => 'অবস্থানের অনুমতি পাওয়া যায়নি';

  @override
  String get connectionError => 'সংযোগ ত্রুটি';

  @override
  String get compassImageMissing => 'কম্পাসের ছবি পাওয়া যায়নি';

  @override
  String get qibla => 'কিবলা';

  @override
  String get heading => 'দিক';

  @override
  String get faceQibla => 'কিবলার দিকে মুখ করুন';

  @override
  String get calibrateCompass =>
      'দিক ভুল মনে হলে কম্পাস ক্যালিব্রেট করতে ফোনটি ৮-এর আকারে ঘোরান।';

  @override
  String get compassUnavailable =>
      'এই ডিভাইসে কম্পাস সেন্সর নেই। উত্তর থেকে কিবলার কোণ দেখানো হচ্ছে।';

  @override
  String get holyQuran => 'পবিত্র কুরআন';

  @override
  String get tabSurah => 'সূরা';

  @override
  String get tabParah => 'পারা';

  @override
  String get noSurahsFound => 'কোনো সূরা পাওয়া যায়নি।';

  @override
  String get noVersesFound => 'কোনো আয়াত পাওয়া যায়নি।';

  @override
  String errorPlayingAudio(String error) {
    return 'অডিও চালাতে ত্রুটি: $error';
  }

  @override
  String parahNumber(int number) {
    return 'পারা $number';
  }

  @override
  String surahNumber(int number) {
    return 'সূরা $number';
  }

  @override
  String get surahPrefix => 'সূরা';

  @override
  String get quranTranslation => 'কুরআনের অনুবাদ';

  @override
  String get translationLanguage => 'অনুবাদের ভাষা';

  @override
  String get additionalTranslations => 'সাথে এটিও দেখান (ঐচ্ছিক)';

  @override
  String translatorName(String name) {
    return 'অনুবাদক: $name';
  }

  @override
  String get translationSourceNote =>
      'অনুবাদগুলো Tanzil.net (tanzil.net/trans) থেকে অপরিবর্তিত দেখানো হয়েছে। আরবি পাঠ: বাদশাহ ফাহাদ কমপ্লেক্স, উসমানি লিপি, হাফস রেওয়ায়েত।';

  @override
  String get translationSources => 'অনুবাদের উৎস';

  @override
  String get holyDuas => 'পবিত্র দোয়া';

  @override
  String get duasSubtitle => 'সংকলন ও প্রসিদ্ধ দোয়া';

  @override
  String get searchDuasTitles => 'দোয়া, শিরোনাম খুঁজুন...';

  @override
  String get searchDuas => 'দোয়া খুঁজুন...';

  @override
  String get noDuasFound => 'কোনো দোয়া পাওয়া যায়নি';

  @override
  String get duaCollections => 'দোয়ার সংকলন';

  @override
  String get supplications => 'দোয়া';

  @override
  String get duasForEveryOccasion => 'প্রতিটি উপলক্ষের দোয়া';

  @override
  String get taqeebatNamaz => 'নামাজের তাকিবাত';

  @override
  String get postPrayerSupplications => 'নামাজের পরের দোয়া';

  @override
  String get postPrayerSupplicationsTitle => 'নামাজের পরের দোয়া';

  @override
  String get adhkarAfterPrayer => 'প্রতি নামাজের পর পড়া জিকির ও দোয়া';

  @override
  String get daywiseDuas => 'দিনভিত্তিক দোয়া';

  @override
  String get weeklySupplications => 'সপ্তাহের দিনের দোয়া';

  @override
  String get famousDuas => 'প্রসিদ্ধ দোয়া';

  @override
  String get famousDuasSubtitle => 'কুমাইল, নুদবা, জাওশান ও আরও';

  @override
  String get otherDuas => 'অন্যান্য দোয়া';

  @override
  String get favorites => 'প্রিয়';

  @override
  String get dailyDua => 'দৈনিক দোয়া';

  @override
  String get duaNabi => 'নবীর দোয়া';

  @override
  String get ziyarat => 'জিয়ারত';

  @override
  String get otherImportant => 'অন্যান্য গুরুত্বপূর্ণ';

  @override
  String get otherImportantDuas => 'অন্যান্য গুরুত্বপূর্ণ দোয়া';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি দোয়া',
      one: '১টি দোয়া',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি দোয়া',
      one: '১টি দোয়া',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '১০৩টি দোয়া';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      one: '১ দিন',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count লাইন',
      one: '১ লাইন',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'অংশ $number';
  }

  @override
  String get noFavoritesYet => 'এখনও কোনো প্রিয় নেই';

  @override
  String get noDuasInCategory => 'এই বিভাগে কোনো দোয়া নেই';

  @override
  String get translation => 'অনুবাদ';

  @override
  String get transliteration => 'উচ্চারণ (প্রতিবর্ণীকরণ)';

  @override
  String get englishTranslation => 'ইংরেজি অনুবাদ';

  @override
  String get urduTranslation => 'উর্দু অনুবাদ';

  @override
  String get importance => 'গুরুত্ব';

  @override
  String get instructions => 'নির্দেশনা';

  @override
  String get benefits => 'ফজিলত';

  @override
  String get failedToLoadDuas => 'দোয়া লোড করা যায়নি';

  @override
  String get noTaqeebatLoaded => 'কোনো তাকিবাত লোড হয়নি';

  @override
  String get noData => 'কোনো তথ্য নেই';

  @override
  String get fajrDawn => 'ফজর (ভোর)';

  @override
  String get dhuhrAsr => 'জোহর / আসর';

  @override
  String get asrAfternoon => 'আসর (বিকেল)';

  @override
  String get maghribSunset => 'মাগরিব (সূর্যাস্ত)';

  @override
  String get ishaNight => 'ইশা (রাত)';

  @override
  String get duaLibrary => 'মাফাতিহ লাইব্রেরি';

  @override
  String get duaLibrarySubtitle =>
      'দোয়া, জিয়ারত ও সহিফা – আরবি, উর্দু, ইংরেজি';

  @override
  String get catSahifa => 'সহিফায়ে সাজ্জাদিয়া';

  @override
  String get catZiyarat => 'জিয়ারত';

  @override
  String get catRamadhan => 'রমজান';

  @override
  String get catSalaat => 'নামাজসমূহ';

  @override
  String get catFamous => 'প্রসিদ্ধ দোয়া';

  @override
  String get catDhulhijjah => 'জিলহজ';

  @override
  String get catDaily => 'দৈনিক দোয়া';

  @override
  String get catRajab => 'রজব';

  @override
  String get catShaban => 'শাবান';

  @override
  String get catMuharramEid => 'মহররম ও ঈদ';

  @override
  String get catWeek => 'সপ্তাহের দিন';

  @override
  String get sources => 'উৎস';

  @override
  String sourceLabel(String source) {
    return 'উৎস: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'উর্দু: $source';
  }

  @override
  String get tasbihTitle => 'তাসবিহ';

  @override
  String get unlimited => 'সীমাহীন';

  @override
  String ofTarget(String target) {
    return '$target-এর মধ্যে';
  }

  @override
  String get completed => 'সম্পন্ন!';

  @override
  String nextDhikr(int count, String name) {
    return 'পরবর্তী: $name  ×$count';
  }

  @override
  String get tapToBegin => 'শুরু করতে ট্যাপ করুন';

  @override
  String remainingCount(int count) {
    return 'বাকি $count';
  }

  @override
  String get dhikrNoLimit => 'আল্লাহর জিকির · কোনো সীমা নেই';

  @override
  String get tapToCount => 'গুনতে ট্যাপ করুন';

  @override
  String get chooseDhikr => 'জিকির বেছে নিন';

  @override
  String get customDhikr => 'নিজস্ব জিকির';

  @override
  String get addCustomDhikr => 'নিজস্ব জিকির যোগ করুন';

  @override
  String get dhikrText => 'জিকিরের লেখা';

  @override
  String get target => 'লক্ষ্য';

  @override
  String get noLimit => 'কোনো সীমা নেই';

  @override
  String get targetReached => 'লক্ষ্য পূর্ণ হয়েছে';

  @override
  String get delete => 'মুছুন';

  @override
  String get meaningAllahuAkbar => 'আল্লাহ সর্বশ্রেষ্ঠ';

  @override
  String get meaningAlhamdulillah => 'সমস্ত প্রশংসা আল্লাহর';

  @override
  String get meaningSubhanAllah => 'আল্লাহ পবিত্র';

  @override
  String get meaningSalawat =>
      'হে আল্লাহ, মুহাম্মাদ ও মুহাম্মাদের বংশধরদের উপর রহমত বর্ষণ করুন';

  @override
  String get meaningIstighfar =>
      'আমি আমার প্রতিপালক আল্লাহর কাছে ক্ষমা চাই এবং তাঁর দিকে ফিরে যাই';

  @override
  String get meaningTahlil => 'আল্লাহ ছাড়া কোনো উপাস্য নেই';

  @override
  String get meaningHawqala => 'আল্লাহ ছাড়া কোনো শক্তি ও সামর্থ্য নেই';

  @override
  String get meaningSubhanAllahWaBihamdihi =>
      'আল্লাহ পবিত্র এবং সমস্ত প্রশংসা তাঁরই';

  @override
  String get meaningAfw => '(আমি) ক্ষমা (চাই)';

  @override
  String get meaningFaraj =>
      'হে আল্লাহ, আপনার অভিভাবকের মুক্তি ত্বরান্বিত করুন';

  @override
  String get meaningDhikrullah => 'আল্লাহর স্মরণ';

  @override
  String get jafariCalendar => 'জাফরি ইসলামি ক্যালেন্ডার';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year হিজরি  —  উপলক্ষ';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি উপলক্ষ',
      one: '১টি উপলক্ষ',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'এই দিনে কোনো উপলক্ষ নেই';

  @override
  String get noEventsMonth => 'এই মাসে কোনো উপলক্ষ নেই';

  @override
  String get typeEid => 'ঈদ';

  @override
  String get typeMartyrdom => 'শাহাদাত';

  @override
  String get typeBirth => 'জন্ম';

  @override
  String get typeFasting => 'রোজা';

  @override
  String get typeSpecial => 'বিশেষ';

  @override
  String get desc_1_1 =>
      'ইসলামি চান্দ্র বছরের প্রথম দিন মহররমের সূচনা, যা শোক ও স্মরণের পবিত্র মাস।';

  @override
  String get desc_1_10 =>
      'আশুরার দিন। নবীর প্রিয় দৌহিত্র ইমাম হুসাইন ইবনে আলী (আ.) সত্য ও ন্যায়ের জন্য কারবালায় শহীদ হন।';

  @override
  String get desc_3_17 =>
      'মহানবী হযরত মুহাম্মাদ (সা.) ও ইমাম জাফর সাদিক (আ.)-এর জন্মবার্ষিকী।';

  @override
  String get desc_10_1 =>
      'ঈদুল ফিতর হলো রমজানের বরকতময় মাসের পর রোজা শেষের উৎসব।';

  @override
  String get desc_12_10 =>
      'ঈদুল আজহা আল্লাহর আনুগত্যে পুত্র ইসমাইল (আ.)-কে কুরবানি দিতে নবী ইবরাহিম (আ.)-এর প্রস্তুতির স্মরণ।';

  @override
  String get desc_12_18 =>
      'ঈদে গাদির ইমাম আলী (আ.)-কে নবী মুহাম্মাদ (সা.)-এর উত্তরসূরি ঘোষণার উৎসব।';

  @override
  String get descMartyrdom =>
      'আহলে বাইতের (আ.) একজন পবিত্র ব্যক্তিত্বের স্মরণে শোকের দিন।';

  @override
  String get descBirth =>
      'নবী পরিবারের (আ.) একজন পবিত্র ব্যক্তিত্বের বরকতময় জন্মের আনন্দের দিন।';

  @override
  String get descEid =>
      'ইসলামি ক্যালেন্ডারের একটি বরকতময় উৎসব, যা নামাজ ও কৃতজ্ঞতার সাথে পালিত হয়।';

  @override
  String get descSpecial =>
      'ইসলামি ক্যালেন্ডারের একটি বিশেষ উপলক্ষ, যা নামাজ ও স্মরণের সাথে পালিত হয়।';

  @override
  String get hijriMonth1 => 'মহররম';

  @override
  String get hijriMonth2 => 'সফর';

  @override
  String get hijriMonth3 => 'রবিউল আউয়াল';

  @override
  String get hijriMonth4 => 'রবিউস সানি';

  @override
  String get hijriMonth5 => 'জমাদিউল আউয়াল';

  @override
  String get hijriMonth6 => 'জমাদিউস সানি';

  @override
  String get hijriMonth7 => 'রজব';

  @override
  String get hijriMonth8 => 'শাবান';

  @override
  String get hijriMonth9 => 'রমজান';

  @override
  String get hijriMonth10 => 'শাওয়াল';

  @override
  String get hijriMonth11 => 'জিলকদ';

  @override
  String get hijriMonth12 => 'জিলহজ';

  @override
  String get settings => 'সেটিংস';

  @override
  String get showTranslation => 'অনুবাদ দেখান';

  @override
  String get arabicFont => 'আরবি ফন্ট';

  @override
  String get translationFont => 'অনুবাদের ফন্ট';

  @override
  String get enableAzan => 'আজান চালু করুন (নামাজ অ্যালার্ম)';

  @override
  String get enableAzanSubtitle => 'নামাজের সময়ে স্বয়ংক্রিয়ভাবে আজান বাজবে';

  @override
  String get eventNotifications => 'ইসলামি উপলক্ষের বিজ্ঞপ্তি';

  @override
  String get eventNotificationsSubtitle => 'আসন্ন উপলক্ষের বিজ্ঞপ্তি পান';

  @override
  String get termsAndConditions => 'শর্তাবলি';

  @override
  String get privacyPolicy => 'গোপনীয়তা নীতি';

  @override
  String get appLanguage => 'অ্যাপের ভাষা';

  @override
  String get systemDefault => 'সিস্টেম ডিফল্ট';

  @override
  String azanNotificationTitle(String prayer) {
    return '$prayer-এর আজান';
  }

  @override
  String azanNotificationBody(String prayer) {
    return '$prayer নামাজের সময় হয়েছে';
  }

  @override
  String get stop => 'বন্ধ করুন';

  @override
  String get islamicEventsChannel => 'ইসলামি উপলক্ষ';

  @override
  String get islamicEventsChannelDescription =>
      'গুরুত্বপূর্ণ ইসলামি উপলক্ষ ও তারিখের বিজ্ঞপ্তি';

  @override
  String get ziyaratProphet => 'জিয়ারত - হযরত মুহাম্মাদ ﷺ';

  @override
  String get ziyaratFatima => 'জিয়ারত - বিবি ফাতিমা (সা.আ.)';

  @override
  String get ziyaratAli => 'জিয়ারত - ইমাম আলী (আ.)';

  @override
  String get ziyaratHasan => 'জিয়ারত - ইমাম হাসান (আ.)';

  @override
  String get ziyaratAshura => 'জিয়ারতে আশুরা';

  @override
  String get ziyaratShuhada => 'জিয়ারত - কারবালার শহীদগণ';

  @override
  String get ziyaratSajjad => 'জিয়ারত - ইমাম জয়নুল আবেদিন (আ.)';

  @override
  String get ziyaratBaqir => 'জিয়ারত - ইমাম বাকির (আ.)';

  @override
  String get ziyaratSadiq => 'জিয়ারত - ইমাম জাফর সাদিক (আ.)';

  @override
  String get ziyaratKazim => 'জিয়ারত - ইমাম মুসা কাজিম (আ.)';

  @override
  String get ziyaratRida => 'জিয়ারত - ইমাম আলী রেজা (আ.)';

  @override
  String get ziyaratTaqi => 'জিয়ারত - ইমাম মুহাম্মাদ তাকি (আ.)';

  @override
  String get ziyaratNaqi => 'জিয়ারত - ইমাম আলী নাকি (আ.)';

  @override
  String get ziyaratAskari => 'জিয়ারত - ইমাম হাসান আসকারি (আ.)';

  @override
  String get ziyaratMahdi => 'জিয়ারত - ইমাম মাহদি (আ.)';

  @override
  String get duaMarifatImam => 'দোয়ায়ে মারিফাতে ইমাম';

  @override
  String get event_1_1 => 'ইসলামি নববর্ষ';

  @override
  String get event_1_2 => 'ইমাম হুসাইন (আ.)-এর কারবালায় আগমন';

  @override
  String get event_1_7 => 'আহলে বাইতের (আ.) পানি বন্ধ করা';

  @override
  String get event_1_9 => 'তাসুআ — আশুরার পূর্বদিন';

  @override
  String get event_1_10 => 'আশুরা — ইমাম হুসাইন (আ.)-এর শাহাদাত';

  @override
  String get event_1_25 => 'ইমাম আলী সাজ্জাদ (আ.)-এর শাহাদাত';

  @override
  String get event_2_7 => 'ইমাম হাসান মুজতবা (আ.)-এর শাহাদাত';

  @override
  String get event_2_13 => 'বিবি সাকিনা (সা.আ.)-এর শাহাদাত';

  @override
  String get event_2_20 => 'আরবাইন — আশুরার চল্লিশতম দিন';

  @override
  String get event_2_28 => 'নবী মুহাম্মাদ (সা.)-এর ওফাত';

  @override
  String get event_2_30 => 'ইমাম আলী রেজা (আ.)-এর শাহাদাত';

  @override
  String get event_3_8 => 'ইমাম হাসান আসকারি (আ.)-এর শাহাদাত';

  @override
  String get event_3_9 => 'ঈদে জাহরা — ইমাম মাহদি (আ.)-এর ইমামতের সূচনা';

  @override
  String get event_3_17 => 'নবী মুহাম্মাদ (সা.) ও ইমাম সাদিক (আ.)-এর জন্ম';

  @override
  String get event_4_8 => 'ইমাম হাসান আসকারি (আ.)-এর জন্ম';

  @override
  String get event_4_10 => 'বিবি ফাতিমা মাসুমা (সা.আ.)-এর শাহাদাত';

  @override
  String get event_5_5 => 'বিবি জয়নাব (সা.আ.)-এর জন্ম';

  @override
  String get event_5_13 =>
      'বিবি ফাতিমা জাহরা (সা.আ.)-এর শাহাদাত - প্রথম বর্ণনা';

  @override
  String get event_6_3 => 'বিবি ফাতিমা জাহরা (সা.আ.)-এর শাহাদাত';

  @override
  String get event_6_20 => 'বিবি ফাতিমা জাহরা (সা.আ.)-এর জন্ম';

  @override
  String get event_7_1 => 'ইমাম মুহাম্মাদ বাকির (আ.)-এর জন্ম';

  @override
  String get event_7_3 => 'ইমাম আলী হাদি (আ.)-এর শাহাদাত';

  @override
  String get event_7_10 => 'ইমাম মুহাম্মাদ জাওয়াদ (আ.)-এর জন্ম';

  @override
  String get event_7_13 => 'কাবায় ইমাম আলী ইবনে আবি তালিব (আ.)-এর জন্ম';

  @override
  String get event_7_25 => 'ইমাম মুসা কাজিম (আ.)-এর শাহাদাত';

  @override
  String get event_7_27 => 'মাবআস — নবী (সা.)-এর নবুয়ত লাভের দিন';

  @override
  String get event_8_3 => 'ইমাম হুসাইন (আ.)-এর জন্ম';

  @override
  String get event_8_4 => 'হযরত আব্বাস (আ.)-এর জন্ম';

  @override
  String get event_8_5 => 'ইমাম আলী ইবনে হুসাইন (আ.)-এর জন্ম';

  @override
  String get event_8_11 => 'হযরত আলী আকবর (আ.)-এর জন্ম';

  @override
  String get event_8_15 => 'ইমাম মাহদি (আ.)-এর জন্ম';

  @override
  String get event_9_1 => 'রমজানের সূচনা';

  @override
  String get event_9_10 => 'হযরত খাদিজা (সা.আ.)-এর ওফাত';

  @override
  String get event_9_15 => 'ইমাম হাসান মুজতবা (আ.)-এর জন্ম';

  @override
  String get event_9_19 => 'কুফা মসজিদে ইমাম আলী (আ.)-এর উপর আঘাত';

  @override
  String get event_9_21 => 'ইমাম আলী (আ.)-এর শাহাদাত';

  @override
  String get event_9_23 => 'লাইলাতুল কদর (শবে কদর)';

  @override
  String get event_10_1 => 'ঈদুল ফিতর';

  @override
  String get event_10_8 => 'জান্নাতুল বাকি ধ্বংস';

  @override
  String get event_10_25 => 'ইমাম জাফর সাদিক (আ.)-এর শাহাদাত';

  @override
  String get event_11_1 => 'বিবি ফাতিমা মাসুমা (সা.আ.)-এর জন্ম';

  @override
  String get event_11_11 => 'ইমাম আলী রেজা (আ.)-এর জন্ম';

  @override
  String get event_11_29 => 'ইমাম মুহাম্মাদ জাওয়াদ (আ.)-এর শাহাদাত';

  @override
  String get event_12_1 => 'ইমাম আলী (আ.) ও বিবি ফাতিমা (সা.আ.)-এর বিবাহ';

  @override
  String get event_12_7 => 'ইমাম মুহাম্মাদ বাকির (আ.)-এর শাহাদাত';

  @override
  String get event_12_9 => 'আরাফার দিন ও মুসলিম ইবনে আকিলের শাহাদাত';

  @override
  String get event_12_10 => 'ঈদুল আজহা';

  @override
  String get event_12_15 => 'ইমাম আলী হাদি (আ.)-এর জন্ম';

  @override
  String get event_12_18 => 'ঈদে গাদির — ইমাম আলী (আ.)-এর নিযুক্তি';

  @override
  String get event_12_24 => 'ঈদে মুবাহালা';
}
