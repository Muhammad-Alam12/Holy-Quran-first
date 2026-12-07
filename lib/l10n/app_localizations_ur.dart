// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'شیعہ قرآن اور دعا ایپ';

  @override
  String get splashSubtitle => 'قرآن، دعائیں اور اوقاتِ نماز';

  @override
  String get quickAccess => 'فوری رسائی';

  @override
  String get navQuran => 'قرآن';

  @override
  String get navDua => 'دعا';

  @override
  String get navTasbih => 'تسبیح';

  @override
  String get navQibla => 'قبلہ';

  @override
  String get navCalendar => 'کیلنڈر';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get comingSoon => 'جلد آرہا ہے';

  @override
  String get comingSoonBody =>
      'براہِ کرم انتظار کریں،\nیہ سہولت بہت جلد دستیاب ہوگی۔';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get upcomingEvent => 'آنے والی مناسبت';

  @override
  String get nextEvent => 'اگلی مناسبت';

  @override
  String get viewCalendar => 'کیلنڈر دیکھیں';

  @override
  String get nextPrayer => 'اگلی نماز';

  @override
  String get today => 'آج';

  @override
  String get specialDay => 'خاص دن';

  @override
  String yearAH(int year) {
    return '$year ہجری';
  }

  @override
  String get hijriDateTitle => 'اسلامی تاریخ (ہجری)';

  @override
  String get hijriDate => 'ہجری تاریخ';

  @override
  String get prayerImsak => 'امساک';

  @override
  String get prayerFajr => 'فجر';

  @override
  String get prayerSunrise => 'طلوعِ آفتاب';

  @override
  String get prayerDhuhr => 'ظہر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerSunset => 'غروبِ آفتاب';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشاء';

  @override
  String get prayerMidnight => 'نصف شب';

  @override
  String get prayerTimes => 'اوقاتِ نماز';

  @override
  String get detectingLocation => 'مقام معلوم کیا جا رہا ہے...';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get calculatingTimes => 'اوقات کا حساب ہو رہا ہے...';

  @override
  String get canCombineWithAsr => 'عصر کے ساتھ ملا کر پڑھی جا سکتی ہے';

  @override
  String get canCombineWithIsha => 'عشاء کے ساتھ ملا کر پڑھی جا سکتی ہے';

  @override
  String get customAlarms => 'ذاتی الارم';

  @override
  String get add => 'شامل کریں';

  @override
  String get customAlarmsHint =>
      'اپنی روزانہ یاد دہانیاں مقرر کریں۔ نماز کے وقت کے اذان الارم الگ رہیں گے۔';

  @override
  String get noCustomAlarms => 'ابھی کوئی ذاتی الارم نہیں۔';

  @override
  String get reminder => 'یاد دہانی';

  @override
  String get newAlarm => 'نیا الارم';

  @override
  String get label => 'عنوان';

  @override
  String get time => 'وقت';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get jafariFiqh => 'فقہ جعفریہ';

  @override
  String get location => 'مقام';

  @override
  String get locationNotSet => 'مقام مقرر نہیں';

  @override
  String get locationNotSetBody =>
      'اوقاتِ نماز اور سمتِ قبلہ دیکھنے کے لیے اپنا شہر منتخب کریں یا مقام تک رسائی کی اجازت دیں۔';

  @override
  String get useMyLocation => 'میرا موجودہ مقام استعمال کریں';

  @override
  String get chooseCity => 'شہر خود منتخب کریں';

  @override
  String get searchCity => 'شہر یا ملک تلاش کریں';

  @override
  String get noCitiesFound => 'کوئی شہر نہیں ملا';

  @override
  String get searching => 'تلاش جاری ہے...';

  @override
  String get offlineCitiesOnly =>
      'آف لائن – صرف ایپ میں شامل شہر دکھائے جا رہے ہیں';

  @override
  String get locationServicesOff =>
      'لوکیشن سروس بند ہے۔ اسے آن کریں یا اپنا شہر خود منتخب کریں۔';

  @override
  String get locationPermissionDenied =>
      'مقام کی اجازت نہیں دی گئی۔ اجازت دیں یا اپنا شہر خود منتخب کریں۔';

  @override
  String get locationPermissionDeniedForever =>
      'مقام کی اجازت مستقل طور پر بند ہے۔ ایپ کی ترتیبات میں اسے فعال کریں یا اپنا شہر خود منتخب کریں۔';

  @override
  String get locationApproximate =>
      'تخمینی مقام استعمال ہو رہا ہے۔ اوقات میں ایک دو منٹ کا فرق ہو سکتا ہے۔';

  @override
  String get locationUnavailable =>
      'آپ کا مقام معلوم نہیں ہو سکا۔ براہِ کرم اپنا شہر خود منتخب کریں۔';

  @override
  String get openLocationSettings => 'لوکیشن کی ترتیبات کھولیں';

  @override
  String get openAppSettings => 'ایپ کی ترتیبات کھولیں';

  @override
  String get locationSourceGps => 'جی پی ایس سے معلوم کیا گیا';

  @override
  String get locationSourceManual => 'خود منتخب کیا گیا';

  @override
  String get prayerSettings => 'اوقاتِ نماز کی ترتیبات';

  @override
  String get calculationMethod => 'حساب کا طریقہ';

  @override
  String get methodJafari => 'شیعہ اثنا عشری (جعفری، قم)';

  @override
  String get methodTehran => 'انسٹی ٹیوٹ آف جیوفزکس، تہران';

  @override
  String get manualAdjustments => 'دستی تبدیلی';

  @override
  String minutesValue(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get resetAdjustments => 'تبدیلیاں ختم کریں';

  @override
  String get qiblaCompass => 'قبلہ نما';

  @override
  String get locationServicesDisabledTitle => 'لوکیشن سروس بند ہے';

  @override
  String get locationPermissionDeniedTitle => 'مقام کی اجازت نہیں ملی';

  @override
  String get connectionError => 'رابطے میں خرابی';

  @override
  String get compassImageMissing => 'قطب نما کی تصویر موجود نہیں';

  @override
  String get qibla => 'قبلہ';

  @override
  String get heading => 'رخ';

  @override
  String get faceQibla => 'قبلہ رخ ہو جائیں';

  @override
  String get calibrateCompass =>
      'اگر سمت درست نہ لگے تو قطب نما کی درستی کے لیے فون کو 8 کی شکل میں گھمائیں۔';

  @override
  String get compassUnavailable =>
      'اس آلے میں قطب نما سینسر نہیں ہے۔ شمال سے قبلہ کا زاویہ دکھایا جا رہا ہے۔';

  @override
  String get holyQuran => 'قرآنِ مجید';

  @override
  String get tabSurah => 'سورہ';

  @override
  String get tabParah => 'پارہ';

  @override
  String get noSurahsFound => 'کوئی سورہ نہیں ملی۔';

  @override
  String get noVersesFound => 'کوئی آیت نہیں ملی۔';

  @override
  String errorPlayingAudio(String error) {
    return 'آڈیو چلانے میں خرابی: $error';
  }

  @override
  String parahNumber(int number) {
    return 'پارہ $number';
  }

  @override
  String surahNumber(int number) {
    return 'سورہ $number';
  }

  @override
  String get surahPrefix => 'سورۃ';

  @override
  String get quranTranslation => 'ترجمۂ قرآن';

  @override
  String get translationLanguage => 'ترجمے کی زبان';

  @override
  String get additionalTranslations => 'ساتھ میں یہ بھی دکھائیں (اختیاری)';

  @override
  String translatorName(String name) {
    return 'مترجم: $name';
  }

  @override
  String get translationSourceNote =>
      'تراجم Tanzil.net (tanzil.net/trans) سے بغیر تبدیلی کے دکھائے گئے ہیں۔ عربی متن: شاہ فہد کمپلیکس، رسم عثمانی، روایتِ حفص۔';

  @override
  String get translationSources => 'تراجم کے ماخذ';

  @override
  String get holyDuas => 'مقدس دعائیں';

  @override
  String get duasSubtitle => 'مجموعے اور مشہور دعائیں';

  @override
  String get searchDuasTitles => 'دعائیں، عنوانات تلاش کریں...';

  @override
  String get searchDuas => 'دعائیں تلاش کریں...';

  @override
  String get noDuasFound => 'کوئی دعا نہیں ملی';

  @override
  String get duaCollections => 'دعاؤں کے مجموعے';

  @override
  String get supplications => 'دعائیں';

  @override
  String get duasForEveryOccasion => 'ہر موقع کی دعائیں';

  @override
  String get taqeebatNamaz => 'تعقیباتِ نماز';

  @override
  String get postPrayerSupplications => 'نماز کے بعد کی دعائیں';

  @override
  String get postPrayerSupplicationsTitle => 'نماز کے بعد کی دعائیں';

  @override
  String get adhkarAfterPrayer =>
      'ہر نماز کے بعد پڑھے جانے والے اذکار اور دعائیں';

  @override
  String get daywiseDuas => 'دنوں کی دعائیں';

  @override
  String get weeklySupplications => 'ہفتے کے دنوں کی دعائیں';

  @override
  String get famousDuas => 'مشہور دعائیں';

  @override
  String get famousDuasSubtitle => 'کمیل، ندبہ، جوشن اور دیگر';

  @override
  String get otherDuas => 'دیگر دعائیں';

  @override
  String get favorites => 'پسندیدہ';

  @override
  String get dailyDua => 'روزانہ کی دعا';

  @override
  String get duaNabi => 'دعائے نبی';

  @override
  String get ziyarat => 'زیارات';

  @override
  String get otherImportant => 'دیگر اہم';

  @override
  String get otherImportantDuas => 'دیگر اہم دعائیں';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعائیں',
      one: '1 دعا',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعائیں',
      one: '1 دعا',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 دعائیں';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
      one: '1 دن',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سطریں',
      one: '1 سطر',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'حصہ نمبر $number';
  }

  @override
  String get noFavoritesYet => 'ابھی کوئی پسندیدہ نہیں';

  @override
  String get noDuasInCategory => 'اس زمرے میں کوئی دعا نہیں';

  @override
  String get translation => 'ترجمہ';

  @override
  String get transliteration => 'تلفظ (رومن)';

  @override
  String get englishTranslation => 'انگریزی ترجمہ';

  @override
  String get urduTranslation => 'اردو ترجمہ';

  @override
  String get importance => 'اہمیت';

  @override
  String get instructions => 'ہدایات';

  @override
  String get benefits => 'فوائد';

  @override
  String get failedToLoadDuas => 'دعائیں لوڈ نہیں ہو سکیں';

  @override
  String get noTaqeebatLoaded => 'کوئی تعقیبات لوڈ نہیں ہوئیں';

  @override
  String get noData => 'کوئی مواد نہیں';

  @override
  String get fajrDawn => 'فجر (صبح)';

  @override
  String get dhuhrAsr => 'ظہر / عصر';

  @override
  String get asrAfternoon => 'عصر (سہ پہر)';

  @override
  String get maghribSunset => 'مغرب (غروب)';

  @override
  String get ishaNight => 'عشاء (رات)';

  @override
  String get duaLibrary => 'مفاتیح لائبریری';

  @override
  String get duaLibrarySubtitle =>
      'دعائیں، زیارات اور صحیفہ – عربی، اردو، انگریزی';

  @override
  String get catSahifa => 'صحیفۂ سجادیہ';

  @override
  String get catZiyarat => 'زیارات';

  @override
  String get catRamadhan => 'رمضان';

  @override
  String get catSalaat => 'نمازیں';

  @override
  String get catFamous => 'مشہور دعائیں';

  @override
  String get catDhulhijjah => 'ذی الحجہ';

  @override
  String get catDaily => 'روزانہ کی دعائیں';

  @override
  String get catRajab => 'رجب';

  @override
  String get catShaban => 'شعبان';

  @override
  String get catMuharramEid => 'محرم اور عیدیں';

  @override
  String get catWeek => 'ہفتے کے دن';

  @override
  String get sources => 'ماخذ';

  @override
  String sourceLabel(String source) {
    return 'ماخذ: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'اردو: $source';
  }

  @override
  String get tasbihTitle => 'تسبیح';

  @override
  String get unlimited => 'لامحدود';

  @override
  String ofTarget(String target) {
    return '$target میں سے';
  }

  @override
  String get completed => 'مکمل!';

  @override
  String nextDhikr(int count, String name) {
    return 'اگلا: $name  ×$count';
  }

  @override
  String get tapToBegin => 'شروع کرنے کے لیے دبائیں';

  @override
  String remainingCount(int count) {
    return '$count باقی';
  }

  @override
  String get dhikrNoLimit => 'ذکرِ خدا · کوئی حد نہیں';

  @override
  String get tapToCount => 'گننے کے لیے دبائیں';

  @override
  String get chooseDhikr => 'ذکر منتخب کریں';

  @override
  String get customDhikr => 'ذاتی ذکر';

  @override
  String get addCustomDhikr => 'ذاتی ذکر شامل کریں';

  @override
  String get dhikrText => 'ذکر کا متن';

  @override
  String get target => 'ہدف';

  @override
  String get noLimit => 'کوئی حد نہیں';

  @override
  String get targetReached => 'ہدف مکمل';

  @override
  String get delete => 'حذف کریں';

  @override
  String get meaningAllahuAkbar => 'اللہ سب سے بڑا ہے';

  @override
  String get meaningAlhamdulillah => 'تمام تعریف اللہ کے لیے ہے';

  @override
  String get meaningSubhanAllah => 'اللہ پاک ہے';

  @override
  String get meaningSalawat => 'اے اللہ! محمد اور آلِ محمد پر رحمت نازل فرما';

  @override
  String get meaningIstighfar =>
      'میں اپنے رب اللہ سے مغفرت چاہتا ہوں اور اسی کی طرف رجوع کرتا ہوں';

  @override
  String get meaningTahlil => 'اللہ کے سوا کوئی معبود نہیں';

  @override
  String get meaningHawqala => 'اللہ کے سوا نہ کوئی طاقت ہے نہ قوت';

  @override
  String get meaningSubhanAllahWaBihamdihi => 'اللہ پاک ہے اور اسی کی حمد ہے';

  @override
  String get meaningAfw => 'معافی (چاہتا ہوں)';

  @override
  String get meaningFaraj => 'اے اللہ! اپنے ولی کے ظہور میں جلدی فرما';

  @override
  String get meaningDhikrullah => 'اللہ کا ذکر';

  @override
  String get jafariCalendar => 'جعفری اسلامی کیلنڈر';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year ہجری  —  مناسبتیں';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مناسبتیں',
      one: '1 مناسبت',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'اس دن کوئی مناسبت نہیں';

  @override
  String get noEventsMonth => 'اس مہینے کوئی مناسبت نہیں';

  @override
  String get typeEid => 'عید';

  @override
  String get typeMartyrdom => 'شہادت';

  @override
  String get typeBirth => 'ولادت';

  @override
  String get typeFasting => 'روزہ';

  @override
  String get typeSpecial => 'خاص';

  @override
  String get desc_1_1 =>
      'اسلامی قمری سال کا پہلا دن محرم کا آغاز ہے، جو سوگ اور یاد کا مقدس مہینہ ہے۔';

  @override
  String get desc_1_10 =>
      'روزِ عاشور۔ نواسۂ رسول امام حسین ابن علی (ع) حق و انصاف کی خاطر کربلا میں شہید ہوئے۔';

  @override
  String get desc_3_17 =>
      'حضرت محمد مصطفیٰ (ص) اور امام جعفر صادق (ع) کی ولادت کا دن۔';

  @override
  String get desc_10_1 =>
      'عید الفطر ماہِ مبارکِ رمضان کے بعد روزوں کے اختتام کی عید ہے۔';

  @override
  String get desc_12_10 =>
      'عید الاضحیٰ حضرت ابراہیم (ع) کی اللہ کی اطاعت میں اپنے بیٹے حضرت اسماعیل (ع) کی قربانی کے لیے آمادگی کی یاد ہے۔';

  @override
  String get desc_12_18 =>
      'عید غدیر امام علی (ع) کے رسولِ خدا (ص) کے جانشین کے طور پر اعلان کی عید ہے۔';

  @override
  String get descMartyrdom =>
      'اہلِ بیت (ع) کی ایک مقدس شخصیت کی یاد میں سوگ کا دن۔';

  @override
  String get descBirth =>
      'خاندانِ رسالت (ع) کی ایک مقدس شخصیت کی بابرکت ولادت کی خوشی کا دن۔';

  @override
  String get descEid =>
      'اسلامی کیلنڈر کی ایک بابرکت عید جو عبادت اور شکر کے ساتھ منائی جاتی ہے۔';

  @override
  String get descSpecial =>
      'اسلامی کیلنڈر کا ایک خاص موقع جو عبادت اور یاد کے ساتھ منایا جاتا ہے۔';

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربیع الاول';

  @override
  String get hijriMonth4 => 'ربیع الثانی';

  @override
  String get hijriMonth5 => 'جمادی الاول';

  @override
  String get hijriMonth6 => 'جمادی الثانی';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذی القعدہ';

  @override
  String get hijriMonth12 => 'ذی الحجہ';

  @override
  String get settings => 'ترتیبات';

  @override
  String get showTranslation => 'ترجمہ دکھائیں';

  @override
  String get arabicFont => 'عربی فونٹ';

  @override
  String get translationFont => 'ترجمے کا فونٹ';

  @override
  String get enableAzan => 'اذان فعال کریں (نماز الارم)';

  @override
  String get enableAzanSubtitle => 'نماز کے اوقات پر خودکار اذان';

  @override
  String get eventNotifications => 'اسلامی مناسبتوں کی اطلاعات';

  @override
  String get eventNotificationsSubtitle => 'آنے والی مناسبتوں کی اطلاع پائیں';

  @override
  String get termsAndConditions => 'شرائط و ضوابط';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get appLanguage => 'ایپ کی زبان';

  @override
  String get systemDefault => 'سسٹم کے مطابق';

  @override
  String azanNotificationTitle(String prayer) {
    return 'اذانِ $prayer';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'نمازِ $prayer کا وقت ہو گیا ہے';
  }

  @override
  String get stop => 'بند کریں';

  @override
  String get islamicEventsChannel => 'اسلامی مناسبتیں';

  @override
  String get islamicEventsChannelDescription =>
      'اہم اسلامی مناسبتوں اور تاریخوں کی اطلاعات';

  @override
  String get ziyaratProphet => 'زیارت - حضرت محمد مصطفیٰ ﷺ';

  @override
  String get ziyaratFatima => 'زیارت - بی بی فاطمہ (س)';

  @override
  String get ziyaratAli => 'زیارت - امام علی (ع)';

  @override
  String get ziyaratHasan => 'زیارت - امام حسن (ع)';

  @override
  String get ziyaratAshura => 'زیارتِ عاشورا';

  @override
  String get ziyaratShuhada => 'زیارت - شہدائے کربلا';

  @override
  String get ziyaratSajjad => 'زیارت - امام زین العابدین (ع)';

  @override
  String get ziyaratBaqir => 'زیارت - امام محمد باقر (ع)';

  @override
  String get ziyaratSadiq => 'زیارت - امام جعفر صادق (ع)';

  @override
  String get ziyaratKazim => 'زیارت - امام موسیٰ کاظم (ع)';

  @override
  String get ziyaratRida => 'زیارت - امام علی رضا (ع)';

  @override
  String get ziyaratTaqi => 'زیارت - امام محمد تقی (ع)';

  @override
  String get ziyaratNaqi => 'زیارت - امام علی نقی (ع)';

  @override
  String get ziyaratAskari => 'زیارت - امام حسن عسکری (ع)';

  @override
  String get ziyaratMahdi => 'زیارت - امام مہدی (عج)';

  @override
  String get duaMarifatImam => 'دعائے معرفتِ امام';

  @override
  String get event_1_1 => 'اسلامی نیا سال';

  @override
  String get event_1_2 => 'امام حسین (ع) کی کربلا آمد';

  @override
  String get event_1_7 => 'اہلِ بیت (ع) پر پانی کی بندش';

  @override
  String get event_1_9 => 'تاسوعا — شبِ عاشور';

  @override
  String get event_1_10 => 'عاشورا — شہادتِ امام حسین (ع)';

  @override
  String get event_1_25 => 'شہادتِ امام زین العابدین (ع)';

  @override
  String get event_2_7 => 'شہادتِ امام حسن مجتبیٰ (ع)';

  @override
  String get event_2_13 => 'شہادتِ بی بی سکینہ (س)';

  @override
  String get event_2_20 => 'اربعین — عاشورا کا چہلم';

  @override
  String get event_2_28 => 'رحلتِ حضرت محمد مصطفیٰ (ص)';

  @override
  String get event_2_30 => 'شہادتِ امام علی رضا (ع)';

  @override
  String get event_3_8 => 'شہادتِ امام حسن عسکری (ع)';

  @override
  String get event_3_9 => 'عیدِ زہرا — امامتِ امام مہدی (عج) کا آغاز';

  @override
  String get event_3_17 => 'ولادتِ حضرت محمد مصطفیٰ (ص) و امام جعفر صادق (ع)';

  @override
  String get event_4_8 => 'ولادتِ امام حسن عسکری (ع)';

  @override
  String get event_4_10 => 'شہادتِ بی بی فاطمہ معصومہ (س)';

  @override
  String get event_5_5 => 'ولادتِ بی بی زینب (س)';

  @override
  String get event_5_13 => 'شہادتِ بی بی فاطمہ زہرا (س) - پہلی روایت';

  @override
  String get event_6_3 => 'شہادتِ بی بی فاطمہ زہرا (س)';

  @override
  String get event_6_20 => 'ولادتِ بی بی فاطمہ زہرا (س)';

  @override
  String get event_7_1 => 'ولادتِ امام محمد باقر (ع)';

  @override
  String get event_7_3 => 'شہادتِ امام علی نقی (ع)';

  @override
  String get event_7_10 => 'ولادتِ امام محمد تقی (ع)';

  @override
  String get event_7_13 => 'خانۂ کعبہ میں ولادتِ امام علی ابن ابی طالب (ع)';

  @override
  String get event_7_25 => 'شہادتِ امام موسیٰ کاظم (ع)';

  @override
  String get event_7_27 => 'عیدِ مبعث — بعثتِ رسول (ص)';

  @override
  String get event_8_3 => 'ولادتِ امام حسین (ع)';

  @override
  String get event_8_4 => 'ولادتِ حضرت عباس (ع)';

  @override
  String get event_8_5 => 'ولادتِ امام زین العابدین (ع)';

  @override
  String get event_8_11 => 'ولادتِ حضرت علی اکبر (ع)';

  @override
  String get event_8_15 => 'ولادتِ امام مہدی (عج)';

  @override
  String get event_9_1 => 'آغازِ رمضان';

  @override
  String get event_9_10 => 'وفاتِ حضرت خدیجہ (س)';

  @override
  String get event_9_15 => 'ولادتِ امام حسن مجتبیٰ (ع)';

  @override
  String get event_9_19 => 'مسجدِ کوفہ میں امام علی (ع) پر ضربت';

  @override
  String get event_9_21 => 'شہادتِ امام علی (ع)';

  @override
  String get event_9_23 => 'شبِ قدر';

  @override
  String get event_10_1 => 'عید الفطر';

  @override
  String get event_10_8 => 'انہدامِ جنت البقیع';

  @override
  String get event_10_25 => 'شہادتِ امام جعفر صادق (ع)';

  @override
  String get event_11_1 => 'ولادتِ بی بی فاطمہ معصومہ (س)';

  @override
  String get event_11_11 => 'ولادتِ امام علی رضا (ع)';

  @override
  String get event_11_29 => 'شہادتِ امام محمد تقی (ع)';

  @override
  String get event_12_1 => 'امام علی (ع) اور بی بی فاطمہ (س) کی شادی';

  @override
  String get event_12_7 => 'شہادتِ امام محمد باقر (ع)';

  @override
  String get event_12_9 => 'روزِ عرفہ و شہادتِ حضرت مسلم بن عقیل (ع)';

  @override
  String get event_12_10 => 'عید الاضحیٰ';

  @override
  String get event_12_15 => 'ولادتِ امام علی نقی (ع)';

  @override
  String get event_12_18 => 'عیدِ غدیر — اعلانِ ولایتِ امام علی (ع)';

  @override
  String get event_12_24 => 'عیدِ مباہلہ';
}
