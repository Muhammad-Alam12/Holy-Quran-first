// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Şii Kur\'an ve Dua Uygulaması';

  @override
  String get splashSubtitle => 'Kur\'an, Dualar ve Namaz Vakitleri';

  @override
  String get quickAccess => 'Hızlı Erişim';

  @override
  String get navQuran => 'Kur\'an';

  @override
  String get navDua => 'Dua';

  @override
  String get navTasbih => 'Tesbih';

  @override
  String get navQibla => 'Kıble';

  @override
  String get navCalendar => 'Takvim';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get comingSoon => 'Çok Yakında';

  @override
  String get comingSoonBody =>
      'Lütfen sabırlı olun,\nbu özellik çok yakında gelecek.';

  @override
  String get ok => 'Tamam';

  @override
  String get upcomingEvent => 'YAKLAŞAN GÜN';

  @override
  String get nextEvent => 'Sonraki Gün';

  @override
  String get viewCalendar => 'Takvimi Gör';

  @override
  String get nextPrayer => 'Sonraki Namaz';

  @override
  String get today => 'Bugün';

  @override
  String get specialDay => 'Özel Gün';

  @override
  String yearAH(int year) {
    return '$year H';
  }

  @override
  String get hijriDateTitle => 'İslami Tarih (Hicri)';

  @override
  String get hijriDate => 'Hicri Tarih';

  @override
  String get prayerImsak => 'İmsak';

  @override
  String get prayerFajr => 'Sabah';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerSunset => 'Gün Batımı';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get prayerMidnight => 'Gece Yarısı';

  @override
  String get prayerTimes => 'Namaz Vakitleri';

  @override
  String get detectingLocation => 'Konum belirleniyor...';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get calculatingTimes => 'Vakitler hesaplanıyor...';

  @override
  String get canCombineWithAsr => 'İkindi ile birleştirilebilir';

  @override
  String get canCombineWithIsha => 'Yatsı ile birleştirilebilir';

  @override
  String get customAlarms => 'Kişisel alarmlar';

  @override
  String get add => 'Ekle';

  @override
  String get customAlarmsHint =>
      'Kendi günlük hatırlatıcılarınızı kurun. Namaz vakti ezan alarmları ayrı kalır.';

  @override
  String get noCustomAlarms => 'Henüz kişisel alarm yok.';

  @override
  String get reminder => 'Hatırlatıcı';

  @override
  String get newAlarm => 'Yeni alarm';

  @override
  String get label => 'Etiket';

  @override
  String get time => 'Saat';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get jafariFiqh => 'Caferi Fıkhı';

  @override
  String get location => 'Konum';

  @override
  String get locationNotSet => 'Konum ayarlanmadı';

  @override
  String get locationNotSetBody =>
      'Namaz vakitlerini ve kıble yönünü görmek için şehrinizi seçin veya konum erişimine izin verin.';

  @override
  String get useMyLocation => 'Mevcut konumumu kullan';

  @override
  String get chooseCity => 'Şehri elle seç';

  @override
  String get searchCity => 'Şehir veya ülke ara';

  @override
  String get noCitiesFound => 'Şehir bulunamadı';

  @override
  String get searching => 'Aranıyor...';

  @override
  String get offlineCitiesOnly =>
      'Çevrimdışı – yalnızca yerleşik şehirler gösteriliyor';

  @override
  String get locationServicesOff =>
      'Konum hizmetleri kapalı. Açın veya şehrinizi elle seçin.';

  @override
  String get locationPermissionDenied =>
      'Konum izni reddedildi. İzin verin veya şehrinizi elle seçin.';

  @override
  String get locationPermissionDeniedForever =>
      'Konum izni kalıcı olarak reddedildi. Uygulama ayarlarından açın veya şehrinizi elle seçin.';

  @override
  String get locationApproximate =>
      'Yaklaşık konum kullanılıyor. Vakitler bir iki dakika farklı olabilir.';

  @override
  String get locationUnavailable =>
      'Konumunuz bulunamadı. Lütfen şehrinizi elle seçin.';

  @override
  String get openLocationSettings => 'Konum Ayarlarını Aç';

  @override
  String get openAppSettings => 'Uygulama Ayarlarını Aç';

  @override
  String get locationSourceGps => 'GPS ile belirlendi';

  @override
  String get locationSourceManual => 'Elle seçildi';

  @override
  String get prayerSettings => 'Namaz vakti ayarları';

  @override
  String get calculationMethod => 'Hesaplama yöntemi';

  @override
  String get methodJafari => 'Şii İsna Aşeriyye (Caferi, Kum)';

  @override
  String get methodTehran => 'Jeofizik Enstitüsü, Tahran';

  @override
  String get manualAdjustments => 'Elle düzeltmeler';

  @override
  String minutesValue(int minutes) {
    return '$minutes dk';
  }

  @override
  String get resetAdjustments => 'Düzeltmeleri sıfırla';

  @override
  String get qiblaCompass => 'Kıble Pusulası';

  @override
  String get locationServicesDisabledTitle => 'Konum Hizmetleri Kapalı';

  @override
  String get locationPermissionDeniedTitle => 'Konum İzni Reddedildi';

  @override
  String get connectionError => 'Bağlantı Hatası';

  @override
  String get compassImageMissing => 'Pusula Görseli Eksik';

  @override
  String get qibla => 'Kıble';

  @override
  String get heading => 'Yön';

  @override
  String get faceQibla => 'Kıble yönüne dönün';

  @override
  String get calibrateCompass =>
      'Yön yanlış görünüyorsa pusulayı kalibre etmek için telefonu 8 şeklinde hareket ettirin.';

  @override
  String get compassUnavailable =>
      'Bu cihazda pusula sensörü yok. Bunun yerine kuzeyden kıble açısı gösteriliyor.';

  @override
  String get holyQuran => 'Kur\'an-ı Kerim';

  @override
  String get tabSurah => 'Sure';

  @override
  String get tabParah => 'Cüz';

  @override
  String get noSurahsFound => 'Sure bulunamadı.';

  @override
  String get noVersesFound => 'Ayet bulunamadı.';

  @override
  String errorPlayingAudio(String error) {
    return 'Ses çalınamadı: $error';
  }

  @override
  String parahNumber(int number) {
    return 'Cüz $number';
  }

  @override
  String surahNumber(int number) {
    return 'Sure $number';
  }

  @override
  String get surahPrefix => 'Sure';

  @override
  String get quranTranslation => 'Kur\'an meali';

  @override
  String get translationLanguage => 'Meal Dili';

  @override
  String get additionalTranslations => 'Ayrıca göster (isteğe bağlı)';

  @override
  String translatorName(String name) {
    return 'Mütercim: $name';
  }

  @override
  String get translationSourceNote =>
      'Mealler Tanzil.net\'ten (tanzil.net/trans) değiştirilmeden gösterilir. Arapça metin: Kral Fahd Kompleksi, Osmani hat, Hafs rivayeti.';

  @override
  String get translationSources => 'Meal kaynakları';

  @override
  String get holyDuas => 'Mübarek Dualar';

  @override
  String get duasSubtitle => 'Derlemeler ve Klasik Dualar';

  @override
  String get searchDuasTitles => 'Dua, başlık ara...';

  @override
  String get searchDuas => 'Dua ara...';

  @override
  String get noDuasFound => 'Dua bulunamadı';

  @override
  String get duaCollections => 'Dua Derlemeleri';

  @override
  String get supplications => 'Dualar';

  @override
  String get duasForEveryOccasion => 'Her vesile için dualar';

  @override
  String get taqeebatNamaz => 'Namaz Takibatı';

  @override
  String get postPrayerSupplications => 'Namaz sonrası dualar';

  @override
  String get postPrayerSupplicationsTitle => 'Namaz Sonrası Dualar';

  @override
  String get adhkarAfterPrayer => 'Her namazdan sonra okunan zikir ve dualar';

  @override
  String get daywiseDuas => 'Günlere Göre Dualar';

  @override
  String get weeklySupplications => 'Haftanın günlerinin duaları';

  @override
  String get famousDuas => 'Meşhur Dualar';

  @override
  String get famousDuasSubtitle => 'Kumeyl, Nudbe, Cevşen ve daha fazlası';

  @override
  String get otherDuas => 'Diğer Dualar';

  @override
  String get favorites => 'Favoriler';

  @override
  String get dailyDua => 'Günlük Dua';

  @override
  String get duaNabi => 'Peygamber\'in Duası';

  @override
  String get ziyarat => 'Ziyaretnameler';

  @override
  String get otherImportant => 'Diğer Önemli';

  @override
  String get otherImportantDuas => 'Diğer Önemli Dualar';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dua',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dua',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 Dua';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satır',
      one: '1 satır',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'Bölüm $number';
  }

  @override
  String get noFavoritesYet => 'Henüz favori yok';

  @override
  String get noDuasInCategory => 'Bu kategoride dua yok';

  @override
  String get translation => 'Meal';

  @override
  String get transliteration => 'Okunuş';

  @override
  String get englishTranslation => 'İngilizce Çeviri';

  @override
  String get urduTranslation => 'Urduca Çeviri';

  @override
  String get importance => 'Önemi';

  @override
  String get instructions => 'Talimatlar';

  @override
  String get benefits => 'Faziletleri';

  @override
  String get failedToLoadDuas => 'Dualar yüklenemedi';

  @override
  String get noTaqeebatLoaded => 'Takibat yüklenmedi';

  @override
  String get noData => 'Veri yok';

  @override
  String get fajrDawn => 'Sabah (Fecir)';

  @override
  String get dhuhrAsr => 'Öğle / İkindi';

  @override
  String get asrAfternoon => 'İkindi';

  @override
  String get maghribSunset => 'Akşam';

  @override
  String get ishaNight => 'Yatsı';

  @override
  String get duaLibrary => 'Mefatih Kütüphanesi';

  @override
  String get duaLibrarySubtitle =>
      'Dualar, Ziyaretnameler ve Sahife – Arapça, Urduca, İngilizce';

  @override
  String get catSahifa => 'Sahife-i Seccadiye';

  @override
  String get catZiyarat => 'Ziyaretnameler';

  @override
  String get catRamadhan => 'Ramazan';

  @override
  String get catSalaat => 'Namazlar';

  @override
  String get catFamous => 'Meşhur Dualar';

  @override
  String get catDhulhijjah => 'Zilhicce';

  @override
  String get catDaily => 'Günlük Dualar';

  @override
  String get catRajab => 'Recep';

  @override
  String get catShaban => 'Şaban';

  @override
  String get catMuharramEid => 'Muharrem ve Bayramlar';

  @override
  String get catWeek => 'Haftanın Günleri';

  @override
  String get sources => 'Kaynaklar';

  @override
  String sourceLabel(String source) {
    return 'Kaynak: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'Urduca: $source';
  }

  @override
  String get tasbihTitle => 'Tesbih';

  @override
  String get unlimited => 'Sınırsız';

  @override
  String ofTarget(String target) {
    return '/ $target';
  }

  @override
  String get completed => 'Tamamlandı!';

  @override
  String nextDhikr(int count, String name) {
    return 'Sıradaki: $name  ×$count';
  }

  @override
  String get tapToBegin => 'Başlamak için dokunun';

  @override
  String remainingCount(int count) {
    return '$count kaldı';
  }

  @override
  String get dhikrNoLimit => 'Zikrullah · Sınırsız';

  @override
  String get tapToCount => 'Saymak için dokunun';

  @override
  String get chooseDhikr => 'Zikir seç';

  @override
  String get customDhikr => 'Kişisel zikir';

  @override
  String get addCustomDhikr => 'Kişisel zikir ekle';

  @override
  String get dhikrText => 'Zikir metni';

  @override
  String get target => 'Hedef';

  @override
  String get noLimit => 'Sınırsız';

  @override
  String get targetReached => 'Hedefe ulaşıldı';

  @override
  String get delete => 'Sil';

  @override
  String get meaningAllahuAkbar => 'Allah en büyüktür';

  @override
  String get meaningAlhamdulillah => 'Hamd Allah\'a mahsustur';

  @override
  String get meaningSubhanAllah => 'Allah her türlü noksanlıktan münezzehtir';

  @override
  String get meaningSalawat =>
      'Allah\'ım, Muhammed\'e ve Muhammed\'in Ehl-i Beyti\'ne salat eyle';

  @override
  String get meaningIstighfar =>
      'Rabbim Allah\'tan bağışlanma diler ve O\'na tövbe ederim';

  @override
  String get meaningTahlil => 'Allah\'tan başka ilah yoktur';

  @override
  String get meaningHawqala => 'Güç ve kuvvet ancak Allah\'ladır';

  @override
  String get meaningSubhanAllahWaBihamdihi =>
      'Allah münezzehtir ve hamd O\'na mahsustur';

  @override
  String get meaningAfw => 'Af (dilerim)';

  @override
  String get meaningFaraj => 'Allah\'ım, velinin ferecini çabuklaştır';

  @override
  String get meaningDhikrullah => 'Allah\'ı anmak';

  @override
  String get jafariCalendar => 'Caferi İslami Takvim';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year H  —  Önemli Günler';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count önemli gün',
      one: '1 önemli gün',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'Bu günde önemli bir gün yok';

  @override
  String get noEventsMonth => 'Bu ay önemli bir gün yok';

  @override
  String get typeEid => 'Bayram';

  @override
  String get typeMartyrdom => 'Şehadet';

  @override
  String get typeBirth => 'Viladet';

  @override
  String get typeFasting => 'Oruç';

  @override
  String get typeSpecial => 'Özel';

  @override
  String get desc_1_1 =>
      'Hicri kameri yılın ilk günü, yas ve anma ayı olan mübarek Muharrem\'in başlangıcıdır.';

  @override
  String get desc_1_10 =>
      'Aşura Günü. Peygamberin sevgili torunu İmam Hüseyin bin Ali (a.s.), hak ve adalet için Kerbela\'da şehit edildi.';

  @override
  String get desc_3_17 =>
      'Hz. Muhammed\'in (s.a.a.) ve İmam Cafer Sadık\'ın (a.s.) doğum yıldönümü.';

  @override
  String get desc_10_1 =>
      'Ramazan Bayramı, mübarek Ramazan ayının ardından orucun sona ermesinin bayramıdır.';

  @override
  String get desc_12_10 =>
      'Kurban Bayramı, Hz. İbrahim\'in (a.s.) Allah\'a itaat için oğlu İsmail\'i (a.s.) kurban etmeye hazır oluşunu anar.';

  @override
  String get desc_12_18 =>
      'Gadir Bayramı, İmam Ali\'nin (a.s.) Hz. Muhammed\'in (s.a.a.) halifesi olarak ilan edilişini kutlar.';

  @override
  String get descMartyrdom =>
      'Ehl-i Beyt\'in (a.s.) mübarek şahsiyetlerinden birini anma ve yas günü.';

  @override
  String get descBirth =>
      'Peygamber hanedanının (a.s.) mübarek şahsiyetlerinden birinin doğumunu kutlama günü.';

  @override
  String get descEid =>
      'İslami takvimde namaz ve şükürle kutlanan mübarek bir bayram.';

  @override
  String get descSpecial =>
      'İslami takvimde namaz ve zikirle anılan özel bir gün.';

  @override
  String get hijriMonth1 => 'Muharrem';

  @override
  String get hijriMonth2 => 'Safer';

  @override
  String get hijriMonth3 => 'Rebiülevvel';

  @override
  String get hijriMonth4 => 'Rebiülahir';

  @override
  String get hijriMonth5 => 'Cemaziyelevvel';

  @override
  String get hijriMonth6 => 'Cemaziyelahir';

  @override
  String get hijriMonth7 => 'Recep';

  @override
  String get hijriMonth8 => 'Şaban';

  @override
  String get hijriMonth9 => 'Ramazan';

  @override
  String get hijriMonth10 => 'Şevval';

  @override
  String get hijriMonth11 => 'Zilkade';

  @override
  String get hijriMonth12 => 'Zilhicce';

  @override
  String get settings => 'Ayarlar';

  @override
  String get showTranslation => 'Meali Göster';

  @override
  String get arabicFont => 'Arapça Yazı Tipi';

  @override
  String get translationFont => 'Meal Yazı Tipi';

  @override
  String get enableAzan => 'Ezanı Etkinleştir (Namaz Alarmı)';

  @override
  String get enableAzanSubtitle => 'Namaz vakitlerinde ezanı otomatik çal';

  @override
  String get eventNotifications => 'İslami Gün Bildirimleri';

  @override
  String get eventNotificationsSubtitle =>
      'Yaklaşan önemli günlerden haberdar olun';

  @override
  String get termsAndConditions => 'Şartlar ve Koşullar';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get appLanguage => 'Uygulama dili';

  @override
  String get systemDefault => 'Sistem varsayılanı';

  @override
  String azanNotificationTitle(String prayer) {
    return '$prayer Ezanı';
  }

  @override
  String azanNotificationBody(String prayer) {
    return '$prayer namazı vakti girdi';
  }

  @override
  String get stop => 'Durdur';

  @override
  String get islamicEventsChannel => 'İslami Günler';

  @override
  String get islamicEventsChannelDescription =>
      'Önemli İslami gün ve tarihler için bildirimler';

  @override
  String get ziyaratProphet => 'Ziyaret - Hz. Muhammed ﷺ';

  @override
  String get ziyaratFatima => 'Ziyaret - Hz. Fatıma (s.a.)';

  @override
  String get ziyaratAli => 'Ziyaret - İmam Ali (a.s.)';

  @override
  String get ziyaratHasan => 'Ziyaret - İmam Hasan (a.s.)';

  @override
  String get ziyaratAshura => 'Aşura Ziyareti';

  @override
  String get ziyaratShuhada => 'Ziyaret - Kerbela Şehitleri';

  @override
  String get ziyaratSajjad => 'Ziyaret - İmam Zeynelabidin (a.s.)';

  @override
  String get ziyaratBaqir => 'Ziyaret - İmam Bakır (a.s.)';

  @override
  String get ziyaratSadiq => 'Ziyaret - İmam Cafer Sadık (a.s.)';

  @override
  String get ziyaratKazim => 'Ziyaret - İmam Musa Kazım (a.s.)';

  @override
  String get ziyaratRida => 'Ziyaret - İmam Ali Rıza (a.s.)';

  @override
  String get ziyaratTaqi => 'Ziyaret - İmam Muhammed Taki (a.s.)';

  @override
  String get ziyaratNaqi => 'Ziyaret - İmam Ali Naki (a.s.)';

  @override
  String get ziyaratAskari => 'Ziyaret - İmam Hasan Askeri (a.s.)';

  @override
  String get ziyaratMahdi => 'Ziyaret - İmam Mehdi (a.f.)';

  @override
  String get duaMarifatImam => 'İmam\'ı Tanıma Duası';

  @override
  String get event_1_1 => 'Hicri Yılbaşı';

  @override
  String get event_1_2 => 'İmam Hüseyin\'in (a.s.) Kerbela\'ya Varışı';

  @override
  String get event_1_7 => 'Ehl-i Beyt\'e Suyun Kesilmesi';

  @override
  String get event_1_9 => 'Tasua — Aşura Arifesi';

  @override
  String get event_1_10 => 'Aşura — İmam Hüseyin\'in (a.s.) Şehadeti';

  @override
  String get event_1_25 => 'İmam Ali Seccad\'ın (a.s.) Şehadeti';

  @override
  String get event_2_7 => 'İmam Hasan Müçteba\'nın (a.s.) Şehadeti';

  @override
  String get event_2_13 => 'Hz. Sekine\'nin (s.a.) Şehadeti';

  @override
  String get event_2_20 => 'Erbain — Aşura\'nın 40. Günü';

  @override
  String get event_2_28 => 'Hz. Muhammed\'in (s.a.a.) Vefatı';

  @override
  String get event_2_30 => 'İmam Ali Rıza\'nın (a.s.) Şehadeti';

  @override
  String get event_3_8 => 'İmam Hasan Askeri\'nin (a.s.) Şehadeti';

  @override
  String get event_3_9 =>
      'Zehra Bayramı — İmam Mehdi\'nin İmametinin Başlangıcı';

  @override
  String get event_3_17 =>
      'Hz. Muhammed (s.a.a.) ve İmam Sadık\'ın (a.s.) Viladeti';

  @override
  String get event_4_8 => 'İmam Hasan Askeri\'nin (a.s.) Viladeti';

  @override
  String get event_4_10 => 'Hz. Fatıma Masume\'nin (s.a.) Şehadeti';

  @override
  String get event_5_5 => 'Hz. Zeynep\'in (s.a.) Viladeti';

  @override
  String get event_5_13 =>
      'Hz. Fatımatüzzehra\'nın (s.a.) Şehadeti - 1. rivayet';

  @override
  String get event_6_3 => 'Hz. Fatımatüzzehra\'nın (s.a.) Şehadeti';

  @override
  String get event_6_20 => 'Hz. Fatımatüzzehra\'nın (s.a.) Viladeti';

  @override
  String get event_7_1 => 'İmam Muhammed Bakır\'ın (a.s.) Viladeti';

  @override
  String get event_7_3 => 'İmam Ali Hadi\'nin (a.s.) Şehadeti';

  @override
  String get event_7_10 => 'İmam Muhammed Cevad\'ın (a.s.) Viladeti';

  @override
  String get event_7_13 =>
      'İmam Ali bin Ebu Talib\'in (a.s.) Kâbe\'de Viladeti';

  @override
  String get event_7_25 => 'İmam Musa Kazım\'ın (a.s.) Şehadeti';

  @override
  String get event_7_27 => 'Mebas — Peygamberliğin Başlangıcı';

  @override
  String get event_8_3 => 'İmam Hüseyin\'in (a.s.) Viladeti';

  @override
  String get event_8_4 => 'Hz. Abbas\'ın (a.s.) Viladeti';

  @override
  String get event_8_5 => 'İmam Ali bin Hüseyin\'in (a.s.) Viladeti';

  @override
  String get event_8_11 => 'Hz. Ali Ekber\'in (a.s.) Viladeti';

  @override
  String get event_8_15 => 'İmam Mehdi\'nin (a.f.) Viladeti';

  @override
  String get event_9_1 => 'Ramazan\'ın Başlangıcı';

  @override
  String get event_9_10 => 'Hz. Hatice\'nin (s.a.) Vefatı';

  @override
  String get event_9_15 => 'İmam Hasan Müçteba\'nın (a.s.) Viladeti';

  @override
  String get event_9_19 => 'İmam Ali\'nin (a.s.) Kufe Mescidinde Yaralanması';

  @override
  String get event_9_21 => 'İmam Ali\'nin (a.s.) Şehadeti';

  @override
  String get event_9_23 => 'Kadir Gecesi';

  @override
  String get event_10_1 => 'Ramazan Bayramı';

  @override
  String get event_10_8 => 'Baki Mezarlığının Yıkılışı';

  @override
  String get event_10_25 => 'İmam Cafer Sadık\'ın (a.s.) Şehadeti';

  @override
  String get event_11_1 => 'Hz. Fatıma Masume\'nin (s.a.) Viladeti';

  @override
  String get event_11_11 => 'İmam Ali Rıza\'nın (a.s.) Viladeti';

  @override
  String get event_11_29 => 'İmam Muhammed Cevad\'ın (a.s.) Şehadeti';

  @override
  String get event_12_1 => 'İmam Ali ile Hz. Fatıma\'nın (s.a.) Evliliği';

  @override
  String get event_12_7 => 'İmam Muhammed Bakır\'ın (a.s.) Şehadeti';

  @override
  String get event_12_9 => 'Arefe Günü ve Müslim bin Akil\'in Şehadeti';

  @override
  String get event_12_10 => 'Kurban Bayramı';

  @override
  String get event_12_15 => 'İmam Ali Hadi\'nin (a.s.) Viladeti';

  @override
  String get event_12_18 => 'Gadir Bayramı — İmam Ali\'nin Tayini';

  @override
  String get event_12_24 => 'Mübahele Bayramı';
}
