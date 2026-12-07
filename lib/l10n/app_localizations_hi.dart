// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'शिया क़ुरआन और दुआ ऐप';

  @override
  String get splashSubtitle => 'क़ुरआन, दुआएँ और नमाज़ के समय';

  @override
  String get quickAccess => 'त्वरित पहुँच';

  @override
  String get navQuran => 'क़ुरआन';

  @override
  String get navDua => 'दुआ';

  @override
  String get navTasbih => 'तस्बीह';

  @override
  String get navQibla => 'क़िबला';

  @override
  String get navCalendar => 'कैलेंडर';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get comingSoonBody =>
      'कृपया धैर्य रखें,\nयह सुविधा बहुत जल्द उपलब्ध होगी।';

  @override
  String get ok => 'ठीक है';

  @override
  String get upcomingEvent => 'आगामी अवसर';

  @override
  String get nextEvent => 'अगला अवसर';

  @override
  String get viewCalendar => 'कैलेंडर देखें';

  @override
  String get nextPrayer => 'अगली नमाज़';

  @override
  String get today => 'आज';

  @override
  String get specialDay => 'विशेष दिन';

  @override
  String yearAH(int year) {
    return '$year हिजरी';
  }

  @override
  String get hijriDateTitle => 'इस्लामी तारीख़ (हिजरी)';

  @override
  String get hijriDate => 'हिजरी तारीख़';

  @override
  String get prayerImsak => 'इमसाक';

  @override
  String get prayerFajr => 'फ़ज्र';

  @override
  String get prayerSunrise => 'सूर्योदय';

  @override
  String get prayerDhuhr => 'ज़ुहर';

  @override
  String get prayerAsr => 'अस्र';

  @override
  String get prayerSunset => 'सूर्यास्त';

  @override
  String get prayerMaghrib => 'मग़रिब';

  @override
  String get prayerIsha => 'इशा';

  @override
  String get prayerMidnight => 'आधी रात';

  @override
  String get prayerTimes => 'नमाज़ के समय';

  @override
  String get detectingLocation => 'स्थान का पता लगाया जा रहा है...';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get calculatingTimes => 'समय की गणना हो रही है...';

  @override
  String get canCombineWithAsr => 'अस्र के साथ मिलाकर पढ़ी जा सकती है';

  @override
  String get canCombineWithIsha => 'इशा के साथ मिलाकर पढ़ी जा सकती है';

  @override
  String get customAlarms => 'निजी अलार्म';

  @override
  String get add => 'जोड़ें';

  @override
  String get customAlarmsHint =>
      'अपने रोज़ाना रिमाइंडर सेट करें। नमाज़ के समय के अज़ान अलार्म अलग रहेंगे।';

  @override
  String get noCustomAlarms => 'अभी कोई निजी अलार्म नहीं।';

  @override
  String get reminder => 'रिमाइंडर';

  @override
  String get newAlarm => 'नया अलार्म';

  @override
  String get label => 'नाम';

  @override
  String get time => 'समय';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get jafariFiqh => 'जाफ़री फ़िक़्ह';

  @override
  String get location => 'स्थान';

  @override
  String get locationNotSet => 'स्थान तय नहीं है';

  @override
  String get locationNotSetBody =>
      'नमाज़ के समय और क़िबला की दिशा देखने के लिए अपना शहर चुनें या स्थान की अनुमति दें।';

  @override
  String get useMyLocation => 'मेरा वर्तमान स्थान इस्तेमाल करें';

  @override
  String get chooseCity => 'शहर ख़ुद चुनें';

  @override
  String get searchCity => 'शहर या देश खोजें';

  @override
  String get noCitiesFound => 'कोई शहर नहीं मिला';

  @override
  String get searching => 'खोज जारी है...';

  @override
  String get offlineCitiesOnly =>
      'ऑफ़लाइन – केवल ऐप में शामिल शहर दिखाए जा रहे हैं';

  @override
  String get locationServicesOff =>
      'लोकेशन सेवा बंद है। इसे चालू करें या अपना शहर ख़ुद चुनें।';

  @override
  String get locationPermissionDenied =>
      'स्थान की अनुमति नहीं दी गई। अनुमति दें या अपना शहर ख़ुद चुनें।';

  @override
  String get locationPermissionDeniedForever =>
      'स्थान की अनुमति स्थायी रूप से बंद है। ऐप सेटिंग्स में इसे चालू करें या अपना शहर ख़ुद चुनें।';

  @override
  String get locationApproximate =>
      'अनुमानित स्थान इस्तेमाल हो रहा है। समय में एक-दो मिनट का अंतर हो सकता है।';

  @override
  String get locationUnavailable =>
      'आपका स्थान नहीं मिल सका। कृपया अपना शहर ख़ुद चुनें।';

  @override
  String get openLocationSettings => 'लोकेशन सेटिंग्स खोलें';

  @override
  String get openAppSettings => 'ऐप सेटिंग्स खोलें';

  @override
  String get locationSourceGps => 'GPS से पता लगाया गया';

  @override
  String get locationSourceManual => 'ख़ुद चुना गया';

  @override
  String get prayerSettings => 'नमाज़ के समय की सेटिंग्स';

  @override
  String get calculationMethod => 'गणना का तरीक़ा';

  @override
  String get methodJafari => 'शिया इस्ना अशरी (जाफ़री, क़ुम)';

  @override
  String get methodTehran => 'भूभौतिकी संस्थान, तेहरान';

  @override
  String get manualAdjustments => 'मैनुअल बदलाव';

  @override
  String minutesValue(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get resetAdjustments => 'बदलाव रीसेट करें';

  @override
  String get qiblaCompass => 'क़िबला कम्पास';

  @override
  String get locationServicesDisabledTitle => 'लोकेशन सेवा बंद है';

  @override
  String get locationPermissionDeniedTitle => 'स्थान की अनुमति नहीं मिली';

  @override
  String get connectionError => 'कनेक्शन त्रुटि';

  @override
  String get compassImageMissing => 'कम्पास की तस्वीर नहीं मिली';

  @override
  String get qibla => 'क़िबला';

  @override
  String get heading => 'दिशा';

  @override
  String get faceQibla => 'क़िबले की ओर मुँह करें';

  @override
  String get calibrateCompass =>
      'अगर दिशा सही न लगे तो कम्पास कैलिब्रेट करने के लिए फ़ोन को 8 के आकार में घुमाएँ।';

  @override
  String get compassUnavailable =>
      'इस डिवाइस में कम्पास सेंसर नहीं है। उत्तर से क़िबला का कोण दिखाया जा रहा है।';

  @override
  String get holyQuran => 'पवित्र क़ुरआन';

  @override
  String get tabSurah => 'सूरह';

  @override
  String get tabParah => 'पारा';

  @override
  String get noSurahsFound => 'कोई सूरह नहीं मिली।';

  @override
  String get noVersesFound => 'कोई आयत नहीं मिली।';

  @override
  String errorPlayingAudio(String error) {
    return 'ऑडियो चलाने में त्रुटि: $error';
  }

  @override
  String parahNumber(int number) {
    return 'पारा $number';
  }

  @override
  String surahNumber(int number) {
    return 'सूरह $number';
  }

  @override
  String get surahPrefix => 'सूरह';

  @override
  String get quranTranslation => 'क़ुरआन का अनुवाद';

  @override
  String get translationLanguage => 'अनुवाद की भाषा';

  @override
  String get additionalTranslations => 'साथ में यह भी दिखाएँ (वैकल्पिक)';

  @override
  String translatorName(String name) {
    return 'अनुवादक: $name';
  }

  @override
  String get translationSourceNote =>
      'अनुवाद Tanzil.net (tanzil.net/trans) से बिना बदलाव के दिखाए गए हैं। अरबी पाठ: किंग फ़हद कॉम्प्लेक्स, उस्मानी लिपि, रिवायत-ए-हफ़्स।';

  @override
  String get translationSources => 'अनुवाद के स्रोत';

  @override
  String get holyDuas => 'पवित्र दुआएँ';

  @override
  String get duasSubtitle => 'संग्रह और प्रसिद्ध दुआएँ';

  @override
  String get searchDuasTitles => 'दुआएँ, शीर्षक खोजें...';

  @override
  String get searchDuas => 'दुआएँ खोजें...';

  @override
  String get noDuasFound => 'कोई दुआ नहीं मिली';

  @override
  String get duaCollections => 'दुआओं के संग्रह';

  @override
  String get supplications => 'दुआएँ';

  @override
  String get duasForEveryOccasion => 'हर अवसर की दुआएँ';

  @override
  String get taqeebatNamaz => 'नमाज़ की ताक़ीबात';

  @override
  String get postPrayerSupplications => 'नमाज़ के बाद की दुआएँ';

  @override
  String get postPrayerSupplicationsTitle => 'नमाज़ के बाद की दुआएँ';

  @override
  String get adhkarAfterPrayer =>
      'हर नमाज़ के बाद पढ़े जाने वाले अज़कार और दुआएँ';

  @override
  String get daywiseDuas => 'दिनों की दुआएँ';

  @override
  String get weeklySupplications => 'हफ़्ते के दिनों की दुआएँ';

  @override
  String get famousDuas => 'प्रसिद्ध दुआएँ';

  @override
  String get famousDuasSubtitle => 'कुमैल, नुदबा, जौशन और अन्य';

  @override
  String get otherDuas => 'अन्य दुआएँ';

  @override
  String get favorites => 'पसंदीदा';

  @override
  String get dailyDua => 'रोज़ाना की दुआ';

  @override
  String get duaNabi => 'दुआ-ए-नबी';

  @override
  String get ziyarat => 'ज़ियारत';

  @override
  String get otherImportant => 'अन्य महत्वपूर्ण';

  @override
  String get otherImportantDuas => 'अन्य महत्वपूर्ण दुआएँ';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दुआएँ',
      one: '1 दुआ',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दुआएँ',
      one: '1 दुआ',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 दुआएँ';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंक्तियाँ',
      one: '1 पंक्ति',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'भाग $number';
  }

  @override
  String get noFavoritesYet => 'अभी कोई पसंदीदा नहीं';

  @override
  String get noDuasInCategory => 'इस श्रेणी में कोई दुआ नहीं';

  @override
  String get translation => 'अनुवाद';

  @override
  String get transliteration => 'लिप्यंतरण';

  @override
  String get englishTranslation => 'अंग्रेज़ी अनुवाद';

  @override
  String get urduTranslation => 'उर्दू अनुवाद';

  @override
  String get importance => 'महत्व';

  @override
  String get instructions => 'निर्देश';

  @override
  String get benefits => 'फ़ायदे';

  @override
  String get failedToLoadDuas => 'दुआएँ लोड नहीं हो सकीं';

  @override
  String get noTaqeebatLoaded => 'कोई ताक़ीबात लोड नहीं हुई';

  @override
  String get noData => 'कोई डेटा नहीं';

  @override
  String get fajrDawn => 'फ़ज्र (भोर)';

  @override
  String get dhuhrAsr => 'ज़ुहर / अस्र';

  @override
  String get asrAfternoon => 'अस्र (दोपहर बाद)';

  @override
  String get maghribSunset => 'मग़रिब (सूर्यास्त)';

  @override
  String get ishaNight => 'इशा (रात)';

  @override
  String get duaLibrary => 'मफ़ातीह लाइब्रेरी';

  @override
  String get duaLibrarySubtitle =>
      'दुआएँ, ज़ियारत और सहीफ़ा – अरबी, उर्दू, अंग्रेज़ी';

  @override
  String get catSahifa => 'सहीफ़ा-ए-सज्जादिया';

  @override
  String get catZiyarat => 'ज़ियारत';

  @override
  String get catRamadhan => 'रमज़ान';

  @override
  String get catSalaat => 'नमाज़ें';

  @override
  String get catFamous => 'प्रसिद्ध दुआएँ';

  @override
  String get catDhulhijjah => 'ज़िल-हिज्जा';

  @override
  String get catDaily => 'रोज़ाना की दुआएँ';

  @override
  String get catRajab => 'रजब';

  @override
  String get catShaban => 'शाबान';

  @override
  String get catMuharramEid => 'मुहर्रम और ईदें';

  @override
  String get catWeek => 'हफ़्ते के दिन';

  @override
  String get sources => 'स्रोत';

  @override
  String sourceLabel(String source) {
    return 'स्रोत: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'उर्दू: $source';
  }

  @override
  String get tasbihTitle => 'तस्बीह';

  @override
  String get unlimited => 'असीमित';

  @override
  String ofTarget(String target) {
    return '$target में से';
  }

  @override
  String get completed => 'पूरा हुआ!';

  @override
  String nextDhikr(int count, String name) {
    return 'अगला: $name  ×$count';
  }

  @override
  String get tapToBegin => 'शुरू करने के लिए टैप करें';

  @override
  String remainingCount(int count) {
    return '$count बाक़ी';
  }

  @override
  String get dhikrNoLimit => 'ज़िक्र-ए-ख़ुदा · कोई सीमा नहीं';

  @override
  String get tapToCount => 'गिनने के लिए टैप करें';

  @override
  String get chooseDhikr => 'ज़िक्र चुनें';

  @override
  String get customDhikr => 'निजी ज़िक्र';

  @override
  String get addCustomDhikr => 'निजी ज़िक्र जोड़ें';

  @override
  String get dhikrText => 'ज़िक्र का पाठ';

  @override
  String get target => 'लक्ष्य';

  @override
  String get noLimit => 'कोई सीमा नहीं';

  @override
  String get targetReached => 'लक्ष्य पूरा हुआ';

  @override
  String get delete => 'हटाएँ';

  @override
  String get meaningAllahuAkbar => 'अल्लाह सबसे बड़ा है';

  @override
  String get meaningAlhamdulillah => 'सारी प्रशंसा अल्लाह के लिए है';

  @override
  String get meaningSubhanAllah => 'अल्लाह पाक है';

  @override
  String get meaningSalawat =>
      'ऐ अल्लाह! मुहम्मद और आले-मुहम्मद पर रहमत नाज़िल फ़रमा';

  @override
  String get meaningIstighfar =>
      'मैं अपने रब अल्लाह से माफ़ी माँगता हूँ और उसी की ओर लौटता हूँ';

  @override
  String get meaningTahlil => 'अल्लाह के सिवा कोई माबूद नहीं';

  @override
  String get meaningHawqala => 'अल्लाह के सिवा न कोई ताक़त है न क़ुव्वत';

  @override
  String get meaningSubhanAllahWaBihamdihi =>
      'अल्लाह पाक है और उसी की प्रशंसा है';

  @override
  String get meaningAfw => 'माफ़ी (माँगता हूँ)';

  @override
  String get meaningFaraj => 'ऐ अल्लाह! अपने वली के ज़ुहूर में जल्दी फ़रमा';

  @override
  String get meaningDhikrullah => 'अल्लाह का ज़िक्र';

  @override
  String get jafariCalendar => 'जाफ़री इस्लामी कैलेंडर';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year हिजरी  —  अवसर';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अवसर',
      one: '1 अवसर',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'इस दिन कोई अवसर नहीं';

  @override
  String get noEventsMonth => 'इस महीने कोई अवसर नहीं';

  @override
  String get typeEid => 'ईद';

  @override
  String get typeMartyrdom => 'शहादत';

  @override
  String get typeBirth => 'विलादत';

  @override
  String get typeFasting => 'रोज़ा';

  @override
  String get typeSpecial => 'विशेष';

  @override
  String get desc_1_1 =>
      'इस्लामी चंद्र वर्ष का पहला दिन मुहर्रम की शुरुआत है, जो शोक और याद का पवित्र महीना है।';

  @override
  String get desc_1_10 =>
      'आशूरा का दिन। पैग़म्बर के प्यारे नवासे इमाम हुसैन इब्ने अली (अ) सच और इंसाफ़ के लिए कर्बला में शहीद हुए।';

  @override
  String get desc_3_17 =>
      'पैग़म्बर हज़रत मुहम्मद (स) और इमाम जाफ़र सादिक़ (अ) की विलादत की वर्षगाँठ।';

  @override
  String get desc_10_1 =>
      'ईद-उल-फ़ित्र रमज़ान के मुबारक महीने के बाद रोज़े ख़त्म होने का त्योहार है।';

  @override
  String get desc_12_10 =>
      'ईद-उल-अज़हा हज़रत इब्राहीम (अ) की अल्लाह की आज्ञा में अपने बेटे इस्माईल (अ) की क़ुर्बानी के लिए तैयारी की याद है।';

  @override
  String get desc_12_18 =>
      'ईद-ए-ग़दीर इमाम अली (अ) को पैग़म्बर मुहम्मद (स) का उत्तराधिकारी घोषित किए जाने का जश्न है।';

  @override
  String get descMartyrdom =>
      'अहले-बैत (अ) की एक पवित्र हस्ती की याद में शोक का दिन।';

  @override
  String get descBirth =>
      'पैग़म्बर के घराने (अ) की एक पवित्र हस्ती की मुबारक विलादत की ख़ुशी का दिन।';

  @override
  String get descEid =>
      'इस्लामी कैलेंडर का एक मुबारक त्योहार, जो इबादत और शुक्र के साथ मनाया जाता है।';

  @override
  String get descSpecial =>
      'इस्लामी कैलेंडर का एक विशेष अवसर, जो इबादत और याद के साथ मनाया जाता है।';

  @override
  String get hijriMonth1 => 'मुहर्रम';

  @override
  String get hijriMonth2 => 'सफ़र';

  @override
  String get hijriMonth3 => 'रबीउल अव्वल';

  @override
  String get hijriMonth4 => 'रबीउस सानी';

  @override
  String get hijriMonth5 => 'जमादिउल अव्वल';

  @override
  String get hijriMonth6 => 'जमादिउस सानी';

  @override
  String get hijriMonth7 => 'रजब';

  @override
  String get hijriMonth8 => 'शाबान';

  @override
  String get hijriMonth9 => 'रमज़ान';

  @override
  String get hijriMonth10 => 'शव्वाल';

  @override
  String get hijriMonth11 => 'ज़िल-क़ादा';

  @override
  String get hijriMonth12 => 'ज़िल-हिज्जा';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get showTranslation => 'अनुवाद दिखाएँ';

  @override
  String get arabicFont => 'अरबी फ़ॉन्ट';

  @override
  String get translationFont => 'अनुवाद का फ़ॉन्ट';

  @override
  String get enableAzan => 'अज़ान चालू करें (नमाज़ अलार्म)';

  @override
  String get enableAzanSubtitle => 'नमाज़ के समय अपने-आप अज़ान चलाएँ';

  @override
  String get eventNotifications => 'इस्लामी अवसरों की सूचनाएँ';

  @override
  String get eventNotificationsSubtitle => 'आने वाले अवसरों की सूचना पाएँ';

  @override
  String get termsAndConditions => 'नियम और शर्तें';

  @override
  String get privacyPolicy => 'गोपनीयता नीति';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get systemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String azanNotificationTitle(String prayer) {
    return '$prayer की अज़ान';
  }

  @override
  String azanNotificationBody(String prayer) {
    return '$prayer की नमाज़ का समय हो गया है';
  }

  @override
  String get stop => 'बंद करें';

  @override
  String get islamicEventsChannel => 'इस्लामी अवसर';

  @override
  String get islamicEventsChannelDescription =>
      'महत्वपूर्ण इस्लामी अवसरों और तारीख़ों की सूचनाएँ';

  @override
  String get ziyaratProphet => 'ज़ियारत - हज़रत मुहम्मद ﷺ';

  @override
  String get ziyaratFatima => 'ज़ियारत - बीबी फ़ातिमा (स)';

  @override
  String get ziyaratAli => 'ज़ियारत - इमाम अली (अ)';

  @override
  String get ziyaratHasan => 'ज़ियारत - इमाम हसन (अ)';

  @override
  String get ziyaratAshura => 'ज़ियारत-ए-आशूरा';

  @override
  String get ziyaratShuhada => 'ज़ियारत - शुहदा-ए-कर्बला';

  @override
  String get ziyaratSajjad => 'ज़ियारत - इमाम ज़ैनुल आबिदीन (अ)';

  @override
  String get ziyaratBaqir => 'ज़ियारत - इमाम बाक़िर (अ)';

  @override
  String get ziyaratSadiq => 'ज़ियारत - इमाम जाफ़र सादिक़ (अ)';

  @override
  String get ziyaratKazim => 'ज़ियारत - इमाम मूसा काज़िम (अ)';

  @override
  String get ziyaratRida => 'ज़ियारत - इमाम अली रज़ा (अ)';

  @override
  String get ziyaratTaqi => 'ज़ियारत - इमाम मुहम्मद तक़ी (अ)';

  @override
  String get ziyaratNaqi => 'ज़ियारत - इमाम अली नक़ी (अ)';

  @override
  String get ziyaratAskari => 'ज़ियारत - इमाम हसन अस्करी (अ)';

  @override
  String get ziyaratMahdi => 'ज़ियारत - इमाम महदी (अ.त.फ़.श.)';

  @override
  String get duaMarifatImam => 'दुआ-ए-मारिफ़त-ए-इमाम';

  @override
  String get event_1_1 => 'इस्लामी नया साल';

  @override
  String get event_1_2 => 'इमाम हुसैन (अ) का कर्बला पहुँचना';

  @override
  String get event_1_7 => 'अहले-बैत (अ) पर पानी बंद किया जाना';

  @override
  String get event_1_9 => 'तासूआ — आशूरा की पूर्व संध्या';

  @override
  String get event_1_10 => 'आशूरा — इमाम हुसैन (अ) की शहादत';

  @override
  String get event_1_25 => 'इमाम अली सज्जाद (अ) की शहादत';

  @override
  String get event_2_7 => 'इमाम हसन मुज्तबा (अ) की शहादत';

  @override
  String get event_2_13 => 'बीबी सकीना (स) की शहादत';

  @override
  String get event_2_20 => 'अरबईन — आशूरा का चालीसवाँ दिन';

  @override
  String get event_2_28 => 'पैग़म्बर मुहम्मद (स) की वफ़ात';

  @override
  String get event_2_30 => 'इमाम अली रज़ा (अ) की शहादत';

  @override
  String get event_3_8 => 'इमाम हसन अस्करी (अ) की शहादत';

  @override
  String get event_3_9 => 'ईद-ए-ज़हरा — इमाम महदी (अ) की इमामत की शुरुआत';

  @override
  String get event_3_17 => 'पैग़म्बर मुहम्मद (स) और इमाम सादिक़ (अ) की विलादत';

  @override
  String get event_4_8 => 'इमाम हसन अस्करी (अ) की विलादत';

  @override
  String get event_4_10 => 'बीबी फ़ातिमा मासूमा (स) की शहादत';

  @override
  String get event_5_5 => 'बीबी ज़ैनब (स) की विलादत';

  @override
  String get event_5_13 => 'बीबी फ़ातिमा ज़हरा (स) की शहादत - पहली रिवायत';

  @override
  String get event_6_3 => 'बीबी फ़ातिमा ज़हरा (स) की शहादत';

  @override
  String get event_6_20 => 'बीबी फ़ातिमा ज़हरा (स) की विलादत';

  @override
  String get event_7_1 => 'इमाम मुहम्मद बाक़िर (अ) की विलादत';

  @override
  String get event_7_3 => 'इमाम अली हादी (अ) की शहादत';

  @override
  String get event_7_10 => 'इमाम मुहम्मद जवाद (अ) की विलादत';

  @override
  String get event_7_13 => 'काबा में इमाम अली इब्ने अबी तालिब (अ) की विलादत';

  @override
  String get event_7_25 => 'इमाम मूसा काज़िम (अ) की शहादत';

  @override
  String get event_7_27 => 'मबअस — पैग़म्बर (स) की नुबूव्वत का दिन';

  @override
  String get event_8_3 => 'इमाम हुसैन (अ) की विलादत';

  @override
  String get event_8_4 => 'हज़रत अब्बास (अ) की विलादत';

  @override
  String get event_8_5 => 'इमाम अली इब्ने हुसैन (अ) की विलादत';

  @override
  String get event_8_11 => 'हज़रत अली अकबर (अ) की विलादत';

  @override
  String get event_8_15 => 'इमाम महदी (अ.त.फ़.श.) की विलादत';

  @override
  String get event_9_1 => 'रमज़ान की शुरुआत';

  @override
  String get event_9_10 => 'हज़रत ख़दीजा (स) की वफ़ात';

  @override
  String get event_9_15 => 'इमाम हसन मुज्तबा (अ) की विलादत';

  @override
  String get event_9_19 => 'मस्जिद-ए-कूफ़ा में इमाम अली (अ) पर वार';

  @override
  String get event_9_21 => 'इमाम अली (अ) की शहादत';

  @override
  String get event_9_23 => 'शब-ए-क़द्र';

  @override
  String get event_10_1 => 'ईद-उल-फ़ित्र';

  @override
  String get event_10_8 => 'जन्नतुल बक़ी का विध्वंस';

  @override
  String get event_10_25 => 'इमाम जाफ़र सादिक़ (अ) की शहादत';

  @override
  String get event_11_1 => 'बीबी फ़ातिमा मासूमा (स) की विलादत';

  @override
  String get event_11_11 => 'इमाम अली रज़ा (अ) की विलादत';

  @override
  String get event_11_29 => 'इमाम मुहम्मद जवाद (अ) की शहादत';

  @override
  String get event_12_1 => 'इमाम अली (अ) और बीबी फ़ातिमा (स) का निकाह';

  @override
  String get event_12_7 => 'इमाम मुहम्मद बाक़िर (अ) की शहादत';

  @override
  String get event_12_9 => 'अरफ़ा का दिन और मुस्लिम इब्ने अक़ील की शहादत';

  @override
  String get event_12_10 => 'ईद-उल-अज़हा';

  @override
  String get event_12_15 => 'इमाम अली हादी (अ) की विलादत';

  @override
  String get event_12_18 => 'ईद-ए-ग़दीर — इमाम अली (अ) की नियुक्ति';

  @override
  String get event_12_24 => 'ईद-ए-मुबाहला';
}
