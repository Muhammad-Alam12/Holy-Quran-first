// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'برنامه قرآن و دعای شیعه';

  @override
  String get splashSubtitle => 'قرآن، دعاها و اوقات شرعی';

  @override
  String get quickAccess => 'دسترسی سریع';

  @override
  String get navQuran => 'قرآن';

  @override
  String get navDua => 'دعا';

  @override
  String get navTasbih => 'تسبیح';

  @override
  String get navQibla => 'قبله';

  @override
  String get navCalendar => 'تقویم';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get comingSoon => 'به‌زودی';

  @override
  String get comingSoonBody =>
      'لطفاً شکیبا باشید،\nاین امکان به‌زودی اضافه می‌شود.';

  @override
  String get ok => 'باشه';

  @override
  String get upcomingEvent => 'مناسبت پیش رو';

  @override
  String get nextEvent => 'مناسبت بعدی';

  @override
  String get viewCalendar => 'مشاهده تقویم';

  @override
  String get nextPrayer => 'نماز بعدی';

  @override
  String get today => 'امروز';

  @override
  String get specialDay => 'روز ویژه';

  @override
  String yearAH(int year) {
    return '$year ق';
  }

  @override
  String get hijriDateTitle => 'تاریخ اسلامی (قمری)';

  @override
  String get hijriDate => 'تاریخ قمری';

  @override
  String get prayerImsak => 'امساک';

  @override
  String get prayerFajr => 'صبح';

  @override
  String get prayerSunrise => 'طلوع آفتاب';

  @override
  String get prayerDhuhr => 'ظهر';

  @override
  String get prayerAsr => 'عصر';

  @override
  String get prayerSunset => 'غروب آفتاب';

  @override
  String get prayerMaghrib => 'مغرب';

  @override
  String get prayerIsha => 'عشا';

  @override
  String get prayerMidnight => 'نیمه‌شب شرعی';

  @override
  String get prayerTimes => 'اوقات شرعی';

  @override
  String get detectingLocation => 'در حال یافتن موقعیت...';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get calculatingTimes => 'در حال محاسبه اوقات...';

  @override
  String get canCombineWithAsr => 'می‌توان با عصر جمع کرد';

  @override
  String get canCombineWithIsha => 'می‌توان با عشا جمع کرد';

  @override
  String get customAlarms => 'هشدارهای شخصی';

  @override
  String get add => 'افزودن';

  @override
  String get customAlarmsHint =>
      'یادآورهای روزانه خود را تنظیم کنید. هشدارهای اذان اوقات نماز جداگانه باقی می‌مانند.';

  @override
  String get noCustomAlarms => 'هنوز هشدار شخصی ندارید.';

  @override
  String get reminder => 'یادآور';

  @override
  String get newAlarm => 'هشدار جدید';

  @override
  String get label => 'عنوان';

  @override
  String get time => 'زمان';

  @override
  String get cancel => 'لغو';

  @override
  String get save => 'ذخیره';

  @override
  String get jafariFiqh => 'فقه جعفری';

  @override
  String get location => 'موقعیت';

  @override
  String get locationNotSet => 'موقعیت تعیین نشده';

  @override
  String get locationNotSetBody =>
      'برای دیدن اوقات شرعی و جهت قبله، شهر خود را انتخاب کنید یا اجازه دسترسی به موقعیت را بدهید.';

  @override
  String get useMyLocation => 'استفاده از موقعیت فعلی من';

  @override
  String get chooseCity => 'انتخاب دستی شهر';

  @override
  String get searchCity => 'جستجوی شهر یا کشور';

  @override
  String get noCitiesFound => 'شهری پیدا نشد';

  @override
  String get searching => 'در حال جستجو...';

  @override
  String get offlineCitiesOnly =>
      'آفلاین – فقط شهرهای داخلی برنامه نمایش داده می‌شود';

  @override
  String get locationServicesOff =>
      'خدمات موقعیت خاموش است. آن را روشن کنید یا شهر خود را دستی انتخاب کنید.';

  @override
  String get locationPermissionDenied =>
      'اجازه موقعیت داده نشد. اجازه دهید یا شهر خود را دستی انتخاب کنید.';

  @override
  String get locationPermissionDeniedForever =>
      'اجازه موقعیت برای همیشه رد شده است. آن را در تنظیمات برنامه فعال کنید یا شهر خود را دستی انتخاب کنید.';

  @override
  String get locationApproximate =>
      'از موقعیت تقریبی استفاده می‌شود. اوقات ممکن است یکی دو دقیقه تفاوت داشته باشد.';

  @override
  String get locationUnavailable =>
      'موقعیت شما پیدا نشد. لطفاً شهر خود را دستی انتخاب کنید.';

  @override
  String get openLocationSettings => 'باز کردن تنظیمات موقعیت';

  @override
  String get openAppSettings => 'باز کردن تنظیمات برنامه';

  @override
  String get locationSourceGps => 'تعیین‌شده با GPS';

  @override
  String get locationSourceManual => 'انتخاب دستی';

  @override
  String get prayerSettings => 'تنظیمات اوقات شرعی';

  @override
  String get calculationMethod => 'روش محاسبه';

  @override
  String get methodJafari => 'شیعه اثناعشری (جعفری، قم)';

  @override
  String get methodTehran => 'مؤسسه ژئوفیزیک دانشگاه تهران';

  @override
  String get manualAdjustments => 'تنظیم دستی';

  @override
  String minutesValue(int minutes) {
    return '$minutes دقیقه';
  }

  @override
  String get resetAdjustments => 'بازنشانی تنظیمات دستی';

  @override
  String get qiblaCompass => 'قبله‌نما';

  @override
  String get locationServicesDisabledTitle => 'خدمات موقعیت غیرفعال است';

  @override
  String get locationPermissionDeniedTitle => 'اجازه موقعیت داده نشد';

  @override
  String get connectionError => 'خطای اتصال';

  @override
  String get compassImageMissing => 'تصویر قطب‌نما موجود نیست';

  @override
  String get qibla => 'قبله';

  @override
  String get heading => 'جهت';

  @override
  String get faceQibla => 'رو به قبله بایستید';

  @override
  String get calibrateCompass =>
      'اگر جهت درست به نظر نمی‌رسد، برای کالیبره کردن قطب‌نما گوشی را به شکل عدد ۸ حرکت دهید.';

  @override
  String get compassUnavailable =>
      'این دستگاه حسگر قطب‌نما ندارد. زاویه قبله نسبت به شمال نمایش داده می‌شود.';

  @override
  String get holyQuran => 'قرآن کریم';

  @override
  String get tabSurah => 'سوره';

  @override
  String get tabParah => 'جزء';

  @override
  String get noSurahsFound => 'سوره‌ای پیدا نشد.';

  @override
  String get noVersesFound => 'آیه‌ای پیدا نشد.';

  @override
  String errorPlayingAudio(String error) {
    return 'خطا در پخش صوت: $error';
  }

  @override
  String parahNumber(int number) {
    return 'جزء $number';
  }

  @override
  String surahNumber(int number) {
    return 'سوره $number';
  }

  @override
  String get surahPrefix => 'سوره';

  @override
  String get quranTranslation => 'ترجمه قرآن';

  @override
  String get translationLanguage => 'زبان ترجمه';

  @override
  String get additionalTranslations => 'نمایش همزمان (اختیاری)';

  @override
  String translatorName(String name) {
    return 'مترجم: $name';
  }

  @override
  String get translationSourceNote =>
      'ترجمه‌ها بدون تغییر از Tanzil.net (tanzil.net/trans) نمایش داده می‌شوند. متن عربی: مجمع ملک فهد، رسم عثمانی، روایت حفص.';

  @override
  String get translationSources => 'منابع ترجمه‌ها';

  @override
  String get holyDuas => 'دعاهای مقدس';

  @override
  String get duasSubtitle => 'مجموعه‌ها و دعاهای مأثور';

  @override
  String get searchDuasTitles => 'جستجوی دعاها و عنوان‌ها...';

  @override
  String get searchDuas => 'جستجوی دعاها...';

  @override
  String get noDuasFound => 'دعایی پیدا نشد';

  @override
  String get duaCollections => 'مجموعه‌های دعا';

  @override
  String get supplications => 'دعاها';

  @override
  String get duasForEveryOccasion => 'دعا برای هر مناسبت';

  @override
  String get taqeebatNamaz => 'تعقیبات نماز';

  @override
  String get postPrayerSupplications => 'دعاهای پس از نماز';

  @override
  String get postPrayerSupplicationsTitle => 'دعاهای پس از نماز';

  @override
  String get adhkarAfterPrayer =>
      'اذکار و دعاهایی که پس از هر نماز خوانده می‌شود';

  @override
  String get daywiseDuas => 'دعاهای روزهای هفته';

  @override
  String get weeklySupplications => 'دعاهای هفتگی';

  @override
  String get famousDuas => 'دعاهای مشهور';

  @override
  String get famousDuasSubtitle => 'کمیل، ندبه، جوشن و دیگر دعاها';

  @override
  String get otherDuas => 'دعاهای دیگر';

  @override
  String get favorites => 'علاقه‌مندی‌ها';

  @override
  String get dailyDua => 'دعای روزانه';

  @override
  String get duaNabi => 'دعای پیامبر';

  @override
  String get ziyarat => 'زیارات';

  @override
  String get otherImportant => 'سایر موارد مهم';

  @override
  String get otherImportantDuas => 'دیگر دعاهای مهم';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعا',
      one: '۱ دعا',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعا',
      one: '۱ دعا',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '۱۰۳ دعا';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز',
      one: '۱ روز',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سطر',
      one: '۱ سطر',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'بخش $number';
  }

  @override
  String get noFavoritesYet => 'هنوز موردی به علاقه‌مندی‌ها اضافه نشده';

  @override
  String get noDuasInCategory => 'در این دسته دعایی نیست';

  @override
  String get translation => 'ترجمه';

  @override
  String get transliteration => 'آوانویسی';

  @override
  String get englishTranslation => 'ترجمه انگلیسی';

  @override
  String get urduTranslation => 'ترجمه اردو';

  @override
  String get importance => 'اهمیت';

  @override
  String get instructions => 'دستورالعمل';

  @override
  String get benefits => 'فواید';

  @override
  String get failedToLoadDuas => 'بارگیری دعاها ناموفق بود';

  @override
  String get noTaqeebatLoaded => 'تعقیباتی بارگیری نشد';

  @override
  String get noData => 'داده‌ای نیست';

  @override
  String get fajrDawn => 'صبح (فجر)';

  @override
  String get dhuhrAsr => 'ظهر / عصر';

  @override
  String get asrAfternoon => 'عصر';

  @override
  String get maghribSunset => 'مغرب';

  @override
  String get ishaNight => 'عشا';

  @override
  String get duaLibrary => 'کتابخانه مفاتیح';

  @override
  String get duaLibrarySubtitle =>
      'دعاها، زیارات و صحیفه – عربی، اردو، انگلیسی';

  @override
  String get catSahifa => 'صحیفه سجادیه';

  @override
  String get catZiyarat => 'زیارات';

  @override
  String get catRamadhan => 'ماه رمضان';

  @override
  String get catSalaat => 'نمازها';

  @override
  String get catFamous => 'دعاهای مشهور';

  @override
  String get catDhulhijjah => 'ذی‌الحجه';

  @override
  String get catDaily => 'دعاهای روزانه';

  @override
  String get catRajab => 'رجب';

  @override
  String get catShaban => 'شعبان';

  @override
  String get catMuharramEid => 'محرم و اعیاد';

  @override
  String get catWeek => 'روزهای هفته';

  @override
  String get sources => 'منابع';

  @override
  String sourceLabel(String source) {
    return 'منبع: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'اردو: $source';
  }

  @override
  String get tasbihTitle => 'تسبیح';

  @override
  String get unlimited => 'نامحدود';

  @override
  String ofTarget(String target) {
    return 'از $target';
  }

  @override
  String get completed => 'تمام شد!';

  @override
  String nextDhikr(int count, String name) {
    return 'بعدی: $name  ×$count';
  }

  @override
  String get tapToBegin => 'برای شروع ضربه بزنید';

  @override
  String remainingCount(int count) {
    return '$count باقی‌مانده';
  }

  @override
  String get dhikrNoLimit => 'ذکر خدا · بدون محدودیت';

  @override
  String get tapToCount => 'برای شمارش ضربه بزنید';

  @override
  String get chooseDhikr => 'انتخاب ذکر';

  @override
  String get customDhikr => 'ذکر دلخواه';

  @override
  String get addCustomDhikr => 'افزودن ذکر دلخواه';

  @override
  String get dhikrText => 'متن ذکر';

  @override
  String get target => 'هدف';

  @override
  String get noLimit => 'بدون محدودیت';

  @override
  String get targetReached => 'به هدف رسیدید';

  @override
  String get delete => 'حذف';

  @override
  String get meaningAllahuAkbar => 'خدا بزرگ‌تر است';

  @override
  String get meaningAlhamdulillah => 'ستایش از آنِ خداست';

  @override
  String get meaningSubhanAllah => 'پاک و منزه است خدا';

  @override
  String get meaningSalawat => 'خدایا بر محمد و آل محمد درود فرست';

  @override
  String get meaningIstighfar =>
      'از خدا، پروردگارم، آمرزش می‌خواهم و به سوی او بازمی‌گردم';

  @override
  String get meaningTahlil => 'معبودی جز خدا نیست';

  @override
  String get meaningHawqala => 'هیچ نیرو و توانی جز به خدا نیست';

  @override
  String get meaningSubhanAllahWaBihamdihi => 'پاک است خدا و ستایش از آنِ اوست';

  @override
  String get meaningAfw => '(طلب) عفو';

  @override
  String get meaningFaraj => 'خدایا در فرج ولی‌ات شتاب فرما';

  @override
  String get meaningDhikrullah => 'یاد خدا';

  @override
  String get jafariCalendar => 'تقویم اسلامی جعفری';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year ق  —  مناسبت‌ها';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مناسبت',
      one: '۱ مناسبت',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'در این روز مناسبتی نیست';

  @override
  String get noEventsMonth => 'در این ماه مناسبتی نیست';

  @override
  String get typeEid => 'عید';

  @override
  String get typeMartyrdom => 'شهادت';

  @override
  String get typeBirth => 'ولادت';

  @override
  String get typeFasting => 'روزه';

  @override
  String get typeSpecial => 'ویژه';

  @override
  String get desc_1_1 =>
      'نخستین روز سال قمری اسلامی آغاز محرم، ماه سوگواری و یادبود است.';

  @override
  String get desc_1_10 =>
      'روز عاشورا. نوه محبوب پیامبر، امام حسین بن علی (ع)، برای حق و عدالت در کربلا به شهادت رسید.';

  @override
  String get desc_3_17 => 'سالروز ولادت حضرت محمد (ص) و امام جعفر صادق (ع).';

  @override
  String get desc_10_1 =>
      'عید فطر جشن پایان روزه‌داری پس از ماه مبارک رمضان است.';

  @override
  String get desc_12_10 =>
      'عید قربان یادآور آمادگی حضرت ابراهیم (ع) برای قربانی کردن فرزندش اسماعیل (ع) در اطاعت از خداست.';

  @override
  String get desc_12_18 =>
      'عید غدیر جشن اعلام امام علی (ع) به عنوان جانشین پیامبر اکرم (ص) است.';

  @override
  String get descMartyrdom =>
      'روز سوگواری و یادبود یکی از شخصیت‌های مقدس اهل بیت (ع).';

  @override
  String get descBirth =>
      'روز شادی به مناسبت ولادت فرخنده یکی از شخصیت‌های مقدس خاندان پیامبر (ع).';

  @override
  String get descEid =>
      'جشنی مبارک در تقویم اسلامی که با نماز و شکرگزاری برگزار می‌شود.';

  @override
  String get descSpecial =>
      'مناسبتی ویژه در تقویم اسلامی که با نماز و یاد خدا برگزار می‌شود.';

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربیع‌الاول';

  @override
  String get hijriMonth4 => 'ربیع‌الثانی';

  @override
  String get hijriMonth5 => 'جمادی‌الاول';

  @override
  String get hijriMonth6 => 'جمادی‌الثانی';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذی‌القعده';

  @override
  String get hijriMonth12 => 'ذی‌الحجه';

  @override
  String get settings => 'تنظیمات';

  @override
  String get showTranslation => 'نمایش ترجمه';

  @override
  String get arabicFont => 'قلم عربی';

  @override
  String get translationFont => 'قلم ترجمه';

  @override
  String get enableAzan => 'فعال‌سازی اذان (هشدار نماز)';

  @override
  String get enableAzanSubtitle => 'پخش خودکار اذان در اوقات نماز';

  @override
  String get eventNotifications => 'اعلان مناسبت‌های اسلامی';

  @override
  String get eventNotificationsSubtitle => 'از مناسبت‌های پیش رو باخبر شوید';

  @override
  String get termsAndConditions => 'شرایط و ضوابط';

  @override
  String get privacyPolicy => 'سیاست حریم خصوصی';

  @override
  String get appLanguage => 'زبان برنامه';

  @override
  String get systemDefault => 'پیش‌فرض سیستم';

  @override
  String azanNotificationTitle(String prayer) {
    return 'اذان $prayer';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'وقت نماز $prayer است';
  }

  @override
  String get stop => 'توقف';

  @override
  String get islamicEventsChannel => 'مناسبت‌های اسلامی';

  @override
  String get islamicEventsChannelDescription =>
      'اعلان مناسبت‌ها و تاریخ‌های مهم اسلامی';

  @override
  String get ziyaratProphet => 'زیارت حضرت محمد ﷺ';

  @override
  String get ziyaratFatima => 'زیارت حضرت فاطمه (س)';

  @override
  String get ziyaratAli => 'زیارت امام علی (ع)';

  @override
  String get ziyaratHasan => 'زیارت امام حسن (ع)';

  @override
  String get ziyaratAshura => 'زیارت عاشورا';

  @override
  String get ziyaratShuhada => 'زیارت شهدای کربلا';

  @override
  String get ziyaratSajjad => 'زیارت امام زین‌العابدین (ع)';

  @override
  String get ziyaratBaqir => 'زیارت امام محمد باقر (ع)';

  @override
  String get ziyaratSadiq => 'زیارت امام جعفر صادق (ع)';

  @override
  String get ziyaratKazim => 'زیارت امام موسی کاظم (ع)';

  @override
  String get ziyaratRida => 'زیارت امام رضا (ع)';

  @override
  String get ziyaratTaqi => 'زیارت امام محمد تقی (ع)';

  @override
  String get ziyaratNaqi => 'زیارت امام علی نقی (ع)';

  @override
  String get ziyaratAskari => 'زیارت امام حسن عسکری (ع)';

  @override
  String get ziyaratMahdi => 'زیارت امام مهدی (عج)';

  @override
  String get duaMarifatImam => 'دعای معرفت امام';

  @override
  String get event_1_1 => 'آغاز سال نو هجری قمری';

  @override
  String get event_1_2 => 'ورود امام حسین (ع) به کربلا';

  @override
  String get event_1_7 => 'بستن آب بر اهل بیت (ع)';

  @override
  String get event_1_9 => 'تاسوعا — شب عاشورا';

  @override
  String get event_1_10 => 'عاشورا — شهادت امام حسین (ع)';

  @override
  String get event_1_25 => 'شهادت امام سجاد (ع)';

  @override
  String get event_2_7 => 'شهادت امام حسن مجتبی (ع)';

  @override
  String get event_2_13 => 'شهادت حضرت سکینه (س)';

  @override
  String get event_2_20 => 'اربعین حسینی';

  @override
  String get event_2_28 => 'رحلت حضرت محمد (ص)';

  @override
  String get event_2_30 => 'شهادت امام رضا (ع)';

  @override
  String get event_3_8 => 'شهادت امام حسن عسکری (ع)';

  @override
  String get event_3_9 => 'عید زهرا — آغاز امامت امام مهدی (عج)';

  @override
  String get event_3_17 => 'ولادت حضرت محمد (ص) و امام صادق (ع)';

  @override
  String get event_4_8 => 'ولادت امام حسن عسکری (ع)';

  @override
  String get event_4_10 => 'شهادت حضرت فاطمه معصومه (س)';

  @override
  String get event_5_5 => 'ولادت حضرت زینب (س)';

  @override
  String get event_5_13 => 'شهادت حضرت فاطمه زهرا (س) - روایت نخست';

  @override
  String get event_6_3 => 'شهادت حضرت فاطمه زهرا (س)';

  @override
  String get event_6_20 => 'ولادت حضرت فاطمه زهرا (س)';

  @override
  String get event_7_1 => 'ولادت امام محمد باقر (ع)';

  @override
  String get event_7_3 => 'شهادت امام علی النقی الهادی (ع)';

  @override
  String get event_7_10 => 'ولادت امام محمد تقی الجواد (ع)';

  @override
  String get event_7_13 => 'ولادت امام علی بن ابی‌طالب (ع) در کعبه';

  @override
  String get event_7_25 => 'شهادت امام موسی کاظم (ع)';

  @override
  String get event_7_27 => 'عید مبعث — روز بعثت پیامبر (ص)';

  @override
  String get event_8_3 => 'ولادت امام حسین (ع)';

  @override
  String get event_8_4 => 'ولادت حضرت ابوالفضل العباس (ع)';

  @override
  String get event_8_5 => 'ولادت امام سجاد (ع)';

  @override
  String get event_8_11 => 'ولادت حضرت علی اکبر (ع)';

  @override
  String get event_8_15 => 'ولادت امام مهدی (عج)';

  @override
  String get event_9_1 => 'آغاز ماه رمضان';

  @override
  String get event_9_10 => 'وفات حضرت خدیجه (س)';

  @override
  String get event_9_15 => 'ولادت امام حسن مجتبی (ع)';

  @override
  String get event_9_19 => 'ضربت خوردن امام علی (ع) در مسجد کوفه';

  @override
  String get event_9_21 => 'شهادت امام علی (ع)';

  @override
  String get event_9_23 => 'شب قدر';

  @override
  String get event_10_1 => 'عید فطر';

  @override
  String get event_10_8 => 'تخریب قبرستان بقیع';

  @override
  String get event_10_25 => 'شهادت امام جعفر صادق (ع)';

  @override
  String get event_11_1 => 'ولادت حضرت فاطمه معصومه (س)';

  @override
  String get event_11_11 => 'ولادت امام رضا (ع)';

  @override
  String get event_11_29 => 'شهادت امام محمد تقی الجواد (ع)';

  @override
  String get event_12_1 => 'سالروز ازدواج امام علی (ع) و حضرت فاطمه (س)';

  @override
  String get event_12_7 => 'شهادت امام محمد باقر (ع)';

  @override
  String get event_12_9 => 'روز عرفه و شهادت مسلم بن عقیل';

  @override
  String get event_12_10 => 'عید قربان';

  @override
  String get event_12_15 => 'ولادت امام علی النقی الهادی (ع)';

  @override
  String get event_12_18 => 'عید غدیر — نصب امام علی (ع) به ولایت';

  @override
  String get event_12_24 => 'روز مباهله';
}
