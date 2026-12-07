// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق القرآن والأدعية الشيعي';

  @override
  String get splashSubtitle => 'القرآن والأدعية ومواقيت الصلاة';

  @override
  String get quickAccess => 'وصول سريع';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navDua => 'الدعاء';

  @override
  String get navTasbih => 'التسبيح';

  @override
  String get navQibla => 'القبلة';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get comingSoonBody => 'يرجى الانتظار،\nستتوفر هذه الميزة قريبًا جدًا.';

  @override
  String get ok => 'حسنًا';

  @override
  String get upcomingEvent => 'المناسبة القادمة';

  @override
  String get nextEvent => 'المناسبة التالية';

  @override
  String get viewCalendar => 'عرض التقويم';

  @override
  String get nextPrayer => 'الصلاة التالية';

  @override
  String get today => 'اليوم';

  @override
  String get specialDay => 'يوم خاص';

  @override
  String yearAH(int year) {
    return '$year هـ';
  }

  @override
  String get hijriDateTitle => 'التاريخ الإسلامي (الهجري)';

  @override
  String get hijriDate => 'التاريخ الهجري';

  @override
  String get prayerImsak => 'الإمساك';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerSunset => 'الغروب';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerMidnight => 'منتصف الليل';

  @override
  String get prayerTimes => 'مواقيت الصلاة';

  @override
  String get detectingLocation => 'جارٍ تحديد الموقع...';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get calculatingTimes => 'جارٍ حساب المواقيت...';

  @override
  String get canCombineWithAsr => 'يمكن جمعها مع العصر';

  @override
  String get canCombineWithIsha => 'يمكن جمعها مع العشاء';

  @override
  String get customAlarms => 'منبهات مخصصة';

  @override
  String get add => 'إضافة';

  @override
  String get customAlarmsHint =>
      'اضبط تذكيراتك اليومية. منبهات الأذان لمواقيت الصلاة تبقى منفصلة.';

  @override
  String get noCustomAlarms => 'لا توجد منبهات مخصصة بعد.';

  @override
  String get reminder => 'تذكير';

  @override
  String get newAlarm => 'منبه جديد';

  @override
  String get label => 'العنوان';

  @override
  String get time => 'الوقت';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get jafariFiqh => 'الفقه الجعفري';

  @override
  String get location => 'الموقع';

  @override
  String get locationNotSet => 'لم يتم تحديد الموقع';

  @override
  String get locationNotSetBody =>
      'اختر مدينتك أو اسمح بالوصول إلى الموقع لعرض مواقيت الصلاة واتجاه القبلة.';

  @override
  String get useMyLocation => 'استخدم موقعي الحالي';

  @override
  String get chooseCity => 'اختيار المدينة يدويًا';

  @override
  String get searchCity => 'ابحث عن مدينة أو دولة';

  @override
  String get noCitiesFound => 'لم يتم العثور على مدن';

  @override
  String get searching => 'جارٍ البحث...';

  @override
  String get offlineCitiesOnly => 'غير متصل – تُعرض المدن المضمّنة فقط';

  @override
  String get locationServicesOff =>
      'خدمات الموقع متوقفة. شغّلها أو اختر مدينتك يدويًا.';

  @override
  String get locationPermissionDenied =>
      'تم رفض إذن الموقع. اسمح به أو اختر مدينتك يدويًا.';

  @override
  String get locationPermissionDeniedForever =>
      'إذن الموقع مرفوض نهائيًا. فعّله من إعدادات التطبيق أو اختر مدينتك يدويًا.';

  @override
  String get locationApproximate =>
      'يتم استخدام موقع تقريبي. قد تختلف المواقيت بدقيقة أو دقيقتين.';

  @override
  String get locationUnavailable =>
      'تعذّر تحديد موقعك. يرجى اختيار مدينتك يدويًا.';

  @override
  String get openLocationSettings => 'فتح إعدادات الموقع';

  @override
  String get openAppSettings => 'فتح إعدادات التطبيق';

  @override
  String get locationSourceGps => 'تم التحديد عبر GPS';

  @override
  String get locationSourceManual => 'تم الاختيار يدويًا';

  @override
  String get prayerSettings => 'إعدادات مواقيت الصلاة';

  @override
  String get calculationMethod => 'طريقة الحساب';

  @override
  String get methodJafari => 'الشيعة الإثنا عشرية (جعفري، قم)';

  @override
  String get methodTehran => 'معهد الجيوفيزياء، طهران';

  @override
  String get manualAdjustments => 'تعديلات يدوية';

  @override
  String minutesValue(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get resetAdjustments => 'إعادة ضبط التعديلات';

  @override
  String get qiblaCompass => 'بوصلة القبلة';

  @override
  String get locationServicesDisabledTitle => 'خدمات الموقع معطلة';

  @override
  String get locationPermissionDeniedTitle => 'تم رفض إذن الموقع';

  @override
  String get connectionError => 'خطأ في الاتصال';

  @override
  String get compassImageMissing => 'صورة البوصلة مفقودة';

  @override
  String get qibla => 'القبلة';

  @override
  String get heading => 'الاتجاه';

  @override
  String get faceQibla => 'توجّه نحو القبلة';

  @override
  String get calibrateCompass =>
      'إذا بدا الاتجاه غير صحيح، حرّك هاتفك على شكل الرقم 8 لمعايرة البوصلة.';

  @override
  String get compassUnavailable =>
      'لا يحتوي هذا الجهاز على مستشعر بوصلة. يُعرض اتجاه القبلة من الشمال بدلًا من ذلك.';

  @override
  String get holyQuran => 'القرآن الكريم';

  @override
  String get tabSurah => 'السورة';

  @override
  String get tabParah => 'الجزء';

  @override
  String get noSurahsFound => 'لم يتم العثور على سور.';

  @override
  String get noVersesFound => 'لم يتم العثور على آيات.';

  @override
  String errorPlayingAudio(String error) {
    return 'خطأ في تشغيل الصوت: $error';
  }

  @override
  String parahNumber(int number) {
    return 'الجزء $number';
  }

  @override
  String surahNumber(int number) {
    return 'السورة $number';
  }

  @override
  String get surahPrefix => 'سورة';

  @override
  String get quranTranslation => 'ترجمة القرآن';

  @override
  String get translationLanguage => 'لغة الترجمة';

  @override
  String get additionalTranslations => 'عرض أيضًا (اختياري)';

  @override
  String translatorName(String name) {
    return 'المترجم: $name';
  }

  @override
  String get translationSourceNote =>
      'تُعرض الترجمات كما هي من Tanzil.net (tanzil.net/trans). النص العربي: مجمع الملك فهد، الرسم العثماني، رواية حفص.';

  @override
  String get translationSources => 'مصادر الترجمات';

  @override
  String get holyDuas => 'الأدعية المباركة';

  @override
  String get duasSubtitle => 'مجموعات وأدعية مأثورة';

  @override
  String get searchDuasTitles => 'ابحث في الأدعية والعناوين...';

  @override
  String get searchDuas => 'ابحث في الأدعية...';

  @override
  String get noDuasFound => 'لم يتم العثور على أدعية';

  @override
  String get duaCollections => 'مجموعات الأدعية';

  @override
  String get supplications => 'الأدعية';

  @override
  String get duasForEveryOccasion => 'أدعية لكل مناسبة';

  @override
  String get taqeebatNamaz => 'تعقيبات الصلاة';

  @override
  String get postPrayerSupplications => 'أدعية ما بعد الصلاة';

  @override
  String get postPrayerSupplicationsTitle => 'أدعية ما بعد الصلاة';

  @override
  String get adhkarAfterPrayer => 'الأذكار والأدعية التي تُقرأ بعد كل صلاة';

  @override
  String get daywiseDuas => 'أدعية الأيام';

  @override
  String get weeklySupplications => 'أدعية أيام الأسبوع';

  @override
  String get famousDuas => 'الأدعية المشهورة';

  @override
  String get famousDuasSubtitle => 'كميل، الندبة، الجوشن وغيرها';

  @override
  String get otherDuas => 'أدعية أخرى';

  @override
  String get favorites => 'المفضلة';

  @override
  String get dailyDua => 'الدعاء اليومي';

  @override
  String get duaNabi => 'دعاء النبي';

  @override
  String get ziyarat => 'الزيارات';

  @override
  String get otherImportant => 'أخرى مهمة';

  @override
  String get otherImportantDuas => 'أدعية مهمة أخرى';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أدعية',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أدعية',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 أدعية';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسطر',
      one: 'سطر واحد',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'القسم $number';
  }

  @override
  String get noFavoritesYet => 'لا توجد مفضلات بعد';

  @override
  String get noDuasInCategory => 'لا توجد أدعية في هذا القسم';

  @override
  String get translation => 'الترجمة';

  @override
  String get transliteration => 'النطق بالحروف اللاتينية';

  @override
  String get englishTranslation => 'الترجمة الإنجليزية';

  @override
  String get urduTranslation => 'الترجمة الأردية';

  @override
  String get importance => 'الأهمية';

  @override
  String get instructions => 'التعليمات';

  @override
  String get benefits => 'الفوائد';

  @override
  String get failedToLoadDuas => 'تعذّر تحميل الأدعية';

  @override
  String get noTaqeebatLoaded => 'لم يتم تحميل التعقيبات';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get fajrDawn => 'الفجر';

  @override
  String get dhuhrAsr => 'الظهر / العصر';

  @override
  String get asrAfternoon => 'العصر';

  @override
  String get maghribSunset => 'المغرب';

  @override
  String get ishaNight => 'العشاء';

  @override
  String get duaLibrary => 'مكتبة المفاتيح';

  @override
  String get duaLibrarySubtitle =>
      'أدعية وزيارات والصحيفة – عربي، أردو، إنجليزي';

  @override
  String get catSahifa => 'الصحيفة السجادية';

  @override
  String get catZiyarat => 'الزيارات';

  @override
  String get catRamadhan => 'شهر رمضان';

  @override
  String get catSalaat => 'الصلوات';

  @override
  String get catFamous => 'الأدعية المشهورة';

  @override
  String get catDhulhijjah => 'ذو الحجة';

  @override
  String get catDaily => 'الأدعية اليومية';

  @override
  String get catRajab => 'رجب';

  @override
  String get catShaban => 'شعبان';

  @override
  String get catMuharramEid => 'محرم والأعياد';

  @override
  String get catWeek => 'أيام الأسبوع';

  @override
  String get sources => 'المصادر';

  @override
  String sourceLabel(String source) {
    return 'المصدر: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'الأردية: $source';
  }

  @override
  String get tasbihTitle => 'التسبيح';

  @override
  String get unlimited => 'بلا حد';

  @override
  String ofTarget(String target) {
    return 'من $target';
  }

  @override
  String get completed => 'اكتمل!';

  @override
  String nextDhikr(int count, String name) {
    return 'التالي: $name  ×$count';
  }

  @override
  String get tapToBegin => 'اضغط للبدء';

  @override
  String remainingCount(int count) {
    return 'متبقٍ $count';
  }

  @override
  String get dhikrNoLimit => 'ذكر الله · بلا حد';

  @override
  String get tapToCount => 'اضغط للعد';

  @override
  String get chooseDhikr => 'اختر الذكر';

  @override
  String get customDhikr => 'ذكر مخصص';

  @override
  String get addCustomDhikr => 'إضافة ذكر مخصص';

  @override
  String get dhikrText => 'نص الذكر';

  @override
  String get target => 'الهدف';

  @override
  String get noLimit => 'بلا حد';

  @override
  String get targetReached => 'تم بلوغ الهدف';

  @override
  String get delete => 'حذف';

  @override
  String get meaningAllahuAkbar => 'الله أكبر';

  @override
  String get meaningAlhamdulillah => 'الحمد لله';

  @override
  String get meaningSubhanAllah => 'سبحان الله';

  @override
  String get meaningSalawat => 'اللهم صلّ على محمد وآل محمد';

  @override
  String get meaningIstighfar => 'أستغفر الله ربي وأتوب إليه';

  @override
  String get meaningTahlil => 'لا إله إلا الله';

  @override
  String get meaningHawqala => 'لا حول ولا قوة إلا بالله';

  @override
  String get meaningSubhanAllahWaBihamdihi => 'سبحان الله وبحمده';

  @override
  String get meaningAfw => 'العفو';

  @override
  String get meaningFaraj => 'اللهم عجّل لوليّك الفرج';

  @override
  String get meaningDhikrullah => 'ذكر الله';

  @override
  String get jafariCalendar => 'التقويم الإسلامي الجعفري';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year هـ  —  المناسبات';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مناسبات',
      one: 'مناسبة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'لا توجد مناسبات في هذا اليوم';

  @override
  String get noEventsMonth => 'لا توجد مناسبات في هذا الشهر';

  @override
  String get typeEid => 'عيد';

  @override
  String get typeMartyrdom => 'شهادة';

  @override
  String get typeBirth => 'ولادة';

  @override
  String get typeFasting => 'صيام';

  @override
  String get typeSpecial => 'خاص';

  @override
  String get desc_1_1 =>
      'اليوم الأول من السنة القمرية الإسلامية هو بداية محرم، شهر الحزن والذكرى.';

  @override
  String get desc_1_10 =>
      'يوم عاشوراء. استُشهد سبط النبي الحبيب الإمام الحسين بن علي (ع) في كربلاء من أجل الحق والعدل.';

  @override
  String get desc_3_17 => 'ذكرى ولادة النبي محمد (ص) والإمام جعفر الصادق (ع).';

  @override
  String get desc_10_1 => 'عيد الفطر هو عيد الإفطار بعد شهر رمضان المبارك.';

  @override
  String get desc_12_10 =>
      'عيد الأضحى يُحيي ذكرى استعداد النبي إبراهيم (ع) للتضحية بابنه إسماعيل (ع) طاعةً لله.';

  @override
  String get desc_12_18 =>
      'عيد الغدير يحتفل بإعلان الإمام علي (ع) خليفةً للنبي محمد (ص).';

  @override
  String get descMartyrdom =>
      'يوم حزن وذكرى لإحدى الشخصيات المقدسة من أهل البيت (ع).';

  @override
  String get descBirth =>
      'يوم فرح بالولادة المباركة لإحدى الشخصيات المقدسة من بيت النبوة (ع).';

  @override
  String get descEid => 'عيد مبارك في التقويم الإسلامي يُحيا بالصلاة والشكر.';

  @override
  String get descSpecial =>
      'مناسبة خاصة في التقويم الإسلامي تُحيا بالصلاة والذكر.';

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربيع الأول';

  @override
  String get hijriMonth4 => 'ربيع الثاني';

  @override
  String get hijriMonth5 => 'جمادى الأولى';

  @override
  String get hijriMonth6 => 'جمادى الآخرة';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذو القعدة';

  @override
  String get hijriMonth12 => 'ذو الحجة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get showTranslation => 'إظهار الترجمة';

  @override
  String get arabicFont => 'الخط العربي';

  @override
  String get translationFont => 'خط الترجمة';

  @override
  String get enableAzan => 'تفعيل الأذان (منبه الصلاة)';

  @override
  String get enableAzanSubtitle => 'تشغيل الأذان تلقائيًا في أوقات الصلاة';

  @override
  String get eventNotifications => 'إشعارات المناسبات الإسلامية';

  @override
  String get eventNotificationsSubtitle => 'احصل على إشعار بالمناسبات القادمة';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get systemDefault => 'لغة النظام';

  @override
  String azanNotificationTitle(String prayer) {
    return 'أذان $prayer';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'حان وقت صلاة $prayer';
  }

  @override
  String get stop => 'إيقاف';

  @override
  String get islamicEventsChannel => 'المناسبات الإسلامية';

  @override
  String get islamicEventsChannelDescription =>
      'إشعارات المناسبات والتواريخ الإسلامية المهمة';

  @override
  String get ziyaratProphet => 'زيارة النبي محمد ﷺ';

  @override
  String get ziyaratFatima => 'زيارة السيدة فاطمة (ع)';

  @override
  String get ziyaratAli => 'زيارة الإمام علي (ع)';

  @override
  String get ziyaratHasan => 'زيارة الإمام الحسن (ع)';

  @override
  String get ziyaratAshura => 'زيارة عاشوراء';

  @override
  String get ziyaratShuhada => 'زيارة شهداء كربلاء';

  @override
  String get ziyaratSajjad => 'زيارة الإمام زين العابدين (ع)';

  @override
  String get ziyaratBaqir => 'زيارة الإمام الباقر (ع)';

  @override
  String get ziyaratSadiq => 'زيارة الإمام جعفر الصادق (ع)';

  @override
  String get ziyaratKazim => 'زيارة الإمام موسى الكاظم (ع)';

  @override
  String get ziyaratRida => 'زيارة الإمام علي الرضا (ع)';

  @override
  String get ziyaratTaqi => 'زيارة الإمام محمد الجواد (ع)';

  @override
  String get ziyaratNaqi => 'زيارة الإمام علي الهادي (ع)';

  @override
  String get ziyaratAskari => 'زيارة الإمام الحسن العسكري (ع)';

  @override
  String get ziyaratMahdi => 'زيارة الإمام المهدي (عج)';

  @override
  String get duaMarifatImam => 'دعاء معرفة الإمام';

  @override
  String get event_1_1 => 'رأس السنة الهجرية';

  @override
  String get event_1_2 => 'وصول الإمام الحسين (ع) إلى كربلاء';

  @override
  String get event_1_7 => 'منع الماء عن أهل البيت (ع)';

  @override
  String get event_1_9 => 'تاسوعاء — ليلة عاشوراء';

  @override
  String get event_1_10 => 'عاشوراء — شهادة الإمام الحسين (ع)';

  @override
  String get event_1_25 => 'شهادة الإمام علي السجاد (ع)';

  @override
  String get event_2_7 => 'شهادة الإمام الحسن المجتبى (ع)';

  @override
  String get event_2_13 => 'شهادة السيدة سكينة (ع)';

  @override
  String get event_2_20 => 'الأربعين — أربعينية عاشوراء';

  @override
  String get event_2_28 => 'وفاة النبي محمد (ص)';

  @override
  String get event_2_30 => 'شهادة الإمام علي الرضا (ع)';

  @override
  String get event_3_8 => 'شهادة الإمام الحسن العسكري (ع)';

  @override
  String get event_3_9 => 'عيد الزهراء — بداية إمامة الإمام المهدي (عج)';

  @override
  String get event_3_17 => 'مولد النبي محمد (ص) والإمام الصادق (ع)';

  @override
  String get event_4_8 => 'مولد الإمام الحسن العسكري (ع)';

  @override
  String get event_4_10 => 'شهادة السيدة فاطمة المعصومة (ع)';

  @override
  String get event_5_5 => 'مولد السيدة زينب (ع)';

  @override
  String get event_5_13 => 'شهادة السيدة فاطمة الزهراء (ع) - الرواية الأولى';

  @override
  String get event_6_3 => 'شهادة السيدة فاطمة الزهراء (ع)';

  @override
  String get event_6_20 => 'مولد السيدة فاطمة الزهراء (ع)';

  @override
  String get event_7_1 => 'مولد الإمام محمد الباقر (ع)';

  @override
  String get event_7_3 => 'شهادة الإمام علي الهادي (ع)';

  @override
  String get event_7_10 => 'مولد الإمام محمد الجواد (ع)';

  @override
  String get event_7_13 => 'مولد الإمام علي بن أبي طالب (ع) في الكعبة';

  @override
  String get event_7_25 => 'شهادة الإمام موسى الكاظم (ع)';

  @override
  String get event_7_27 => 'المبعث النبوي الشريف';

  @override
  String get event_8_3 => 'مولد الإمام الحسين (ع)';

  @override
  String get event_8_4 => 'مولد أبي الفضل العباس (ع)';

  @override
  String get event_8_5 => 'مولد الإمام علي بن الحسين (ع)';

  @override
  String get event_8_11 => 'مولد علي الأكبر (ع)';

  @override
  String get event_8_15 => 'مولد الإمام المهدي (عج)';

  @override
  String get event_9_1 => 'بداية شهر رمضان';

  @override
  String get event_9_10 => 'وفاة السيدة خديجة (ع)';

  @override
  String get event_9_15 => 'مولد الإمام الحسن المجتبى (ع)';

  @override
  String get event_9_19 => 'ضربة الإمام علي (ع) في مسجد الكوفة';

  @override
  String get event_9_21 => 'شهادة الإمام علي (ع)';

  @override
  String get event_9_23 => 'ليلة القدر';

  @override
  String get event_10_1 => 'عيد الفطر';

  @override
  String get event_10_8 => 'هدم قبور البقيع';

  @override
  String get event_10_25 => 'شهادة الإمام جعفر الصادق (ع)';

  @override
  String get event_11_1 => 'مولد السيدة فاطمة المعصومة (ع)';

  @override
  String get event_11_11 => 'مولد الإمام علي الرضا (ع)';

  @override
  String get event_11_29 => 'شهادة الإمام محمد الجواد (ع)';

  @override
  String get event_12_1 => 'زواج الإمام علي والسيدة فاطمة (ع)';

  @override
  String get event_12_7 => 'شهادة الإمام محمد الباقر (ع)';

  @override
  String get event_12_9 => 'يوم عرفة وشهادة مسلم بن عقيل';

  @override
  String get event_12_10 => 'عيد الأضحى';

  @override
  String get event_12_15 => 'مولد الإمام علي الهادي (ع)';

  @override
  String get event_12_18 => 'عيد الغدير — تنصيب الإمام علي (ع)';

  @override
  String get event_12_24 => 'يوم المباهلة';
}
