// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Aplikasi Al-Qur\'an dan Doa Syiah';

  @override
  String get splashSubtitle => 'Al-Qur\'an, Doa & Waktu Salat';

  @override
  String get quickAccess => 'Akses Cepat';

  @override
  String get navQuran => 'Al-Qur\'an';

  @override
  String get navDua => 'Doa';

  @override
  String get navTasbih => 'Tasbih';

  @override
  String get navQibla => 'Kiblat';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get comingSoon => 'Segera Hadir';

  @override
  String get comingSoonBody => 'Mohon bersabar,\nfitur ini akan segera hadir.';

  @override
  String get ok => 'OK';

  @override
  String get upcomingEvent => 'PERINGATAN MENDATANG';

  @override
  String get nextEvent => 'Peringatan Berikutnya';

  @override
  String get viewCalendar => 'Lihat Kalender';

  @override
  String get nextPrayer => 'Salat Berikutnya';

  @override
  String get today => 'Hari ini';

  @override
  String get specialDay => 'Hari Istimewa';

  @override
  String yearAH(int year) {
    return '$year H';
  }

  @override
  String get hijriDateTitle => 'Tanggal Islam (Hijriah)';

  @override
  String get hijriDate => 'Tanggal Hijriah';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerFajr => 'Subuh';

  @override
  String get prayerSunrise => 'Terbit';

  @override
  String get prayerDhuhr => 'Zuhur';

  @override
  String get prayerAsr => 'Asar';

  @override
  String get prayerSunset => 'Terbenam';

  @override
  String get prayerMaghrib => 'Magrib';

  @override
  String get prayerIsha => 'Isya';

  @override
  String get prayerMidnight => 'Tengah Malam';

  @override
  String get prayerTimes => 'Waktu Salat';

  @override
  String get detectingLocation => 'Mendeteksi lokasi...';

  @override
  String get retry => 'Coba lagi';

  @override
  String get calculatingTimes => 'Menghitung waktu...';

  @override
  String get canCombineWithAsr => 'Dapat digabung dengan Asar';

  @override
  String get canCombineWithIsha => 'Dapat digabung dengan Isya';

  @override
  String get customAlarms => 'Alarm pribadi';

  @override
  String get add => 'Tambah';

  @override
  String get customAlarmsHint =>
      'Atur pengingat harian Anda sendiri. Alarm azan waktu salat tetap terpisah.';

  @override
  String get noCustomAlarms => 'Belum ada alarm pribadi.';

  @override
  String get reminder => 'Pengingat';

  @override
  String get newAlarm => 'Alarm baru';

  @override
  String get label => 'Label';

  @override
  String get time => 'Waktu';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get jafariFiqh => 'Fikih Ja\'fari';

  @override
  String get location => 'Lokasi';

  @override
  String get locationNotSet => 'Lokasi belum diatur';

  @override
  String get locationNotSetBody =>
      'Pilih kota Anda atau izinkan akses lokasi untuk melihat waktu salat dan arah kiblat.';

  @override
  String get useMyLocation => 'Gunakan lokasi saya saat ini';

  @override
  String get chooseCity => 'Pilih kota secara manual';

  @override
  String get searchCity => 'Cari kota atau negara';

  @override
  String get noCitiesFound => 'Kota tidak ditemukan';

  @override
  String get searching => 'Mencari...';

  @override
  String get offlineCitiesOnly => 'Offline – hanya menampilkan kota bawaan';

  @override
  String get locationServicesOff =>
      'Layanan lokasi mati. Nyalakan, atau pilih kota Anda secara manual.';

  @override
  String get locationPermissionDenied =>
      'Izin lokasi ditolak. Izinkan, atau pilih kota Anda secara manual.';

  @override
  String get locationPermissionDeniedForever =>
      'Izin lokasi ditolak permanen. Aktifkan di pengaturan aplikasi, atau pilih kota Anda secara manual.';

  @override
  String get locationApproximate =>
      'Lokasi perkiraan sedang digunakan. Waktu bisa berbeda satu atau dua menit.';

  @override
  String get locationUnavailable =>
      'Lokasi Anda tidak dapat ditemukan. Silakan pilih kota Anda secara manual.';

  @override
  String get openLocationSettings => 'Buka Pengaturan Lokasi';

  @override
  String get openAppSettings => 'Buka Pengaturan Aplikasi';

  @override
  String get locationSourceGps => 'Terdeteksi melalui GPS';

  @override
  String get locationSourceManual => 'Dipilih manual';

  @override
  String get prayerSettings => 'Pengaturan waktu salat';

  @override
  String get calculationMethod => 'Metode perhitungan';

  @override
  String get methodJafari => 'Syiah Itsna Asyariyah (Ja\'fari, Qom)';

  @override
  String get methodTehran => 'Institut Geofisika, Teheran';

  @override
  String get manualAdjustments => 'Penyesuaian manual';

  @override
  String minutesValue(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get resetAdjustments => 'Atur ulang penyesuaian';

  @override
  String get qiblaCompass => 'Kompas Kiblat';

  @override
  String get locationServicesDisabledTitle => 'Layanan Lokasi Nonaktif';

  @override
  String get locationPermissionDeniedTitle => 'Izin Lokasi Ditolak';

  @override
  String get connectionError => 'Kesalahan Koneksi';

  @override
  String get compassImageMissing => 'Gambar Kompas Tidak Ada';

  @override
  String get qibla => 'Kiblat';

  @override
  String get heading => 'Arah';

  @override
  String get faceQibla => 'Menghadaplah ke arah kiblat';

  @override
  String get calibrateCompass =>
      'Jika arah tampak salah, gerakkan ponsel membentuk angka 8 untuk mengkalibrasi kompas.';

  @override
  String get compassUnavailable =>
      'Perangkat ini tidak memiliki sensor kompas. Sudut kiblat dari utara ditampilkan sebagai gantinya.';

  @override
  String get holyQuran => 'Al-Qur\'an Al-Karim';

  @override
  String get tabSurah => 'Surah';

  @override
  String get tabParah => 'Juz';

  @override
  String get noSurahsFound => 'Surah tidak ditemukan.';

  @override
  String get noVersesFound => 'Ayat tidak ditemukan.';

  @override
  String errorPlayingAudio(String error) {
    return 'Gagal memutar audio: $error';
  }

  @override
  String parahNumber(int number) {
    return 'Juz $number';
  }

  @override
  String surahNumber(int number) {
    return 'Surah $number';
  }

  @override
  String get surahPrefix => 'Surah';

  @override
  String get quranTranslation => 'Terjemahan Al-Qur\'an';

  @override
  String get translationLanguage => 'Bahasa Terjemahan';

  @override
  String get additionalTranslations => 'Tampilkan juga (opsional)';

  @override
  String translatorName(String name) {
    return 'Penerjemah: $name';
  }

  @override
  String get translationSourceNote =>
      'Terjemahan ditampilkan apa adanya dari Tanzil.net (tanzil.net/trans). Teks Arab: Kompleks Raja Fahd, rasm Utsmani, riwayat Hafs.';

  @override
  String get translationSources => 'Sumber terjemahan';

  @override
  String get holyDuas => 'Doa-doa Suci';

  @override
  String get duasSubtitle => 'Kumpulan & Doa Klasik';

  @override
  String get searchDuasTitles => 'Cari doa, judul...';

  @override
  String get searchDuas => 'Cari doa...';

  @override
  String get noDuasFound => 'Doa tidak ditemukan';

  @override
  String get duaCollections => 'Kumpulan Doa';

  @override
  String get supplications => 'Doa';

  @override
  String get duasForEveryOccasion => 'Doa untuk setiap kesempatan';

  @override
  String get taqeebatNamaz => 'Ta\'qibat Salat';

  @override
  String get postPrayerSupplications => 'Doa setelah salat';

  @override
  String get postPrayerSupplicationsTitle => 'Doa Setelah Salat';

  @override
  String get adhkarAfterPrayer =>
      'Zikir dan doa yang dibaca setelah setiap salat';

  @override
  String get daywiseDuas => 'Doa Harian per Hari';

  @override
  String get weeklySupplications => 'Doa hari-hari dalam sepekan';

  @override
  String get famousDuas => 'Doa-doa Terkenal';

  @override
  String get famousDuasSubtitle => 'Kumail, Nudbah, Jausyan & lainnya';

  @override
  String get otherDuas => 'Doa Lainnya';

  @override
  String get favorites => 'Favorit';

  @override
  String get dailyDua => 'Doa Harian';

  @override
  String get duaNabi => 'Doa Nabi';

  @override
  String get ziyarat => 'Ziarah';

  @override
  String get otherImportant => 'Penting Lainnya';

  @override
  String get otherImportantDuas => 'Doa Penting Lainnya';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doa',
      one: '1 doa',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doa',
      one: '1 doa',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 Doa';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baris',
      one: '1 baris',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'Bagian $number';
  }

  @override
  String get noFavoritesYet => 'Belum ada favorit';

  @override
  String get noDuasInCategory => 'Tidak ada doa dalam kategori ini';

  @override
  String get translation => 'Terjemahan';

  @override
  String get transliteration => 'Transliterasi';

  @override
  String get englishTranslation => 'Terjemahan Inggris';

  @override
  String get urduTranslation => 'Terjemahan Urdu';

  @override
  String get importance => 'Keutamaan';

  @override
  String get instructions => 'Petunjuk';

  @override
  String get benefits => 'Manfaat';

  @override
  String get failedToLoadDuas => 'Gagal memuat doa';

  @override
  String get noTaqeebatLoaded => 'Ta\'qibat tidak dimuat';

  @override
  String get noData => 'Tidak ada data';

  @override
  String get fajrDawn => 'Subuh (Fajar)';

  @override
  String get dhuhrAsr => 'Zuhur / Asar';

  @override
  String get asrAfternoon => 'Asar (Sore)';

  @override
  String get maghribSunset => 'Magrib (Terbenam)';

  @override
  String get ishaNight => 'Isya (Malam)';

  @override
  String get duaLibrary => 'Perpustakaan Mafatih';

  @override
  String get duaLibrarySubtitle =>
      'Doa, Ziarah & Sahifah – Arab, Urdu, Inggris';

  @override
  String get catSahifa => 'Sahifah Sajjadiyah';

  @override
  String get catZiyarat => 'Ziarah';

  @override
  String get catRamadhan => 'Ramadan';

  @override
  String get catSalaat => 'Salat';

  @override
  String get catFamous => 'Doa Terkenal';

  @override
  String get catDhulhijjah => 'Zulhijah';

  @override
  String get catDaily => 'Doa Harian';

  @override
  String get catRajab => 'Rajab';

  @override
  String get catShaban => 'Syakban';

  @override
  String get catMuharramEid => 'Muharam & Hari Raya';

  @override
  String get catWeek => 'Hari-hari dalam Sepekan';

  @override
  String get sources => 'Sumber';

  @override
  String sourceLabel(String source) {
    return 'Sumber: $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'Urdu: $source';
  }

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get unlimited => 'Tanpa batas';

  @override
  String ofTarget(String target) {
    return 'dari $target';
  }

  @override
  String get completed => 'Selesai!';

  @override
  String nextDhikr(int count, String name) {
    return 'Berikutnya: $name  ×$count';
  }

  @override
  String get tapToBegin => 'Ketuk untuk mulai';

  @override
  String remainingCount(int count) {
    return '$count tersisa';
  }

  @override
  String get dhikrNoLimit => 'Zikrullah · Tanpa batas';

  @override
  String get tapToCount => 'Ketuk untuk menghitung';

  @override
  String get chooseDhikr => 'Pilih zikir';

  @override
  String get customDhikr => 'Zikir pribadi';

  @override
  String get addCustomDhikr => 'Tambah zikir pribadi';

  @override
  String get dhikrText => 'Teks zikir';

  @override
  String get target => 'Target';

  @override
  String get noLimit => 'Tanpa batas';

  @override
  String get targetReached => 'Target tercapai';

  @override
  String get delete => 'Hapus';

  @override
  String get meaningAllahuAkbar => 'Allah Maha Besar';

  @override
  String get meaningAlhamdulillah => 'Segala puji bagi Allah';

  @override
  String get meaningSubhanAllah => 'Maha Suci Allah';

  @override
  String get meaningSalawat =>
      'Ya Allah, limpahkan salawat kepada Muhammad dan keluarga Muhammad';

  @override
  String get meaningIstighfar =>
      'Aku memohon ampun kepada Allah, Tuhanku, dan bertobat kepada-Nya';

  @override
  String get meaningTahlil => 'Tiada tuhan selain Allah';

  @override
  String get meaningHawqala => 'Tiada daya dan kekuatan kecuali dengan Allah';

  @override
  String get meaningSubhanAllahWaBihamdihi =>
      'Maha Suci Allah dan segala puji bagi-Nya';

  @override
  String get meaningAfw => '(Aku memohon) ampunan';

  @override
  String get meaningFaraj => 'Ya Allah, segerakanlah kelapangan bagi wali-Mu';

  @override
  String get meaningDhikrullah => 'Mengingat Allah';

  @override
  String get jafariCalendar => 'Kalender Islam Ja\'fari';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year H  —  Peringatan';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peringatan',
      one: '1 peringatan',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'Tidak ada peringatan pada hari ini';

  @override
  String get noEventsMonth => 'Tidak ada peringatan bulan ini';

  @override
  String get typeEid => 'Hari Raya';

  @override
  String get typeMartyrdom => 'Syahadah';

  @override
  String get typeBirth => 'Kelahiran';

  @override
  String get typeFasting => 'Puasa';

  @override
  String get typeSpecial => 'Istimewa';

  @override
  String get desc_1_1 =>
      'Hari pertama tahun hijriah menandai awal Muharam, bulan suci duka dan peringatan.';

  @override
  String get desc_1_10 =>
      'Hari Asyura. Cucu tercinta Nabi, Imam Husain bin Ali (as), syahid di Karbala demi kebenaran dan keadilan.';

  @override
  String get desc_3_17 =>
      'Peringatan kelahiran Nabi Muhammad (saw) dan Imam Ja\'far ash-Shadiq (as).';

  @override
  String get desc_10_1 =>
      'Idulfitri adalah hari raya berbuka setelah bulan suci Ramadan.';

  @override
  String get desc_12_10 =>
      'Iduladha memperingati kesediaan Nabi Ibrahim (as) mengurbankan putranya Ismail (as) sebagai bentuk ketaatan kepada Allah.';

  @override
  String get desc_12_18 =>
      'Idul Ghadir merayakan pengumuman Imam Ali (as) sebagai penerus Nabi Muhammad (saw).';

  @override
  String get descMartyrdom =>
      'Hari duka dan peringatan bagi salah satu pribadi suci Ahlulbait (as).';

  @override
  String get descBirth =>
      'Hari sukacita memperingati kelahiran salah satu pribadi suci keluarga Nabi (as).';

  @override
  String get descEid =>
      'Hari raya penuh berkah dalam kalender Islam yang dirayakan dengan salat dan syukur.';

  @override
  String get descSpecial =>
      'Kesempatan istimewa dalam kalender Islam yang diperingati dengan salat dan zikir.';

  @override
  String get hijriMonth1 => 'Muharam';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabiulawal';

  @override
  String get hijriMonth4 => 'Rabiulakhir';

  @override
  String get hijriMonth5 => 'Jumadilawal';

  @override
  String get hijriMonth6 => 'Jumadilakhir';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Syakban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Syawal';

  @override
  String get hijriMonth11 => 'Zulkaidah';

  @override
  String get hijriMonth12 => 'Zulhijah';

  @override
  String get settings => 'Pengaturan';

  @override
  String get showTranslation => 'Tampilkan Terjemahan';

  @override
  String get arabicFont => 'Huruf Arab';

  @override
  String get translationFont => 'Huruf Terjemahan';

  @override
  String get enableAzan => 'Aktifkan Azan (Alarm Salat)';

  @override
  String get enableAzanSubtitle => 'Putar azan otomatis pada waktu salat';

  @override
  String get eventNotifications => 'Notifikasi Peringatan Islam';

  @override
  String get eventNotificationsSubtitle =>
      'Dapatkan pemberitahuan peringatan mendatang';

  @override
  String get termsAndConditions => 'Syarat dan Ketentuan';

  @override
  String get privacyPolicy => 'Kebijakan Privasi';

  @override
  String get appLanguage => 'Bahasa aplikasi';

  @override
  String get systemDefault => 'Bawaan sistem';

  @override
  String azanNotificationTitle(String prayer) {
    return 'Azan $prayer';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'Sudah masuk waktu salat $prayer';
  }

  @override
  String get stop => 'Berhenti';

  @override
  String get islamicEventsChannel => 'Peringatan Islam';

  @override
  String get islamicEventsChannelDescription =>
      'Notifikasi peringatan dan tanggal penting Islam';

  @override
  String get ziyaratProphet => 'Ziarah - Nabi Muhammad ﷺ';

  @override
  String get ziyaratFatima => 'Ziarah - Sayyidah Fathimah (sa)';

  @override
  String get ziyaratAli => 'Ziarah - Imam Ali (as)';

  @override
  String get ziyaratHasan => 'Ziarah - Imam Hasan (as)';

  @override
  String get ziyaratAshura => 'Ziarah Asyura';

  @override
  String get ziyaratShuhada => 'Ziarah - Syuhada Karbala';

  @override
  String get ziyaratSajjad => 'Ziarah - Imam Zainal Abidin (as)';

  @override
  String get ziyaratBaqir => 'Ziarah - Imam Baqir (as)';

  @override
  String get ziyaratSadiq => 'Ziarah - Imam Ja\'far Shadiq (as)';

  @override
  String get ziyaratKazim => 'Ziarah - Imam Musa Kazhim (as)';

  @override
  String get ziyaratRida => 'Ziarah - Imam Ali Ridha (as)';

  @override
  String get ziyaratTaqi => 'Ziarah - Imam Muhammad Taqi (as)';

  @override
  String get ziyaratNaqi => 'Ziarah - Imam Ali Naqi (as)';

  @override
  String get ziyaratAskari => 'Ziarah - Imam Hasan Askari (as)';

  @override
  String get ziyaratMahdi => 'Ziarah - Imam Mahdi (ajf)';

  @override
  String get duaMarifatImam => 'Doa Makrifat Imam';

  @override
  String get event_1_1 => 'Tahun Baru Islam';

  @override
  String get event_1_2 => 'Tibanya Imam Husain (as) di Karbala';

  @override
  String get event_1_7 => 'Air Diputus bagi Ahlulbait';

  @override
  String get event_1_9 => 'Tasu\'a — Malam Asyura';

  @override
  String get event_1_10 => 'Asyura — Syahadah Imam Husain (as)';

  @override
  String get event_1_25 => 'Syahadah Imam Ali as-Sajjad (as)';

  @override
  String get event_2_7 => 'Syahadah Imam Hasan al-Mujtaba (as)';

  @override
  String get event_2_13 => 'Syahadah Sayyidah Sakinah (sa)';

  @override
  String get event_2_20 => 'Arbain — Hari ke-40 Asyura';

  @override
  String get event_2_28 => 'Wafat Nabi Muhammad (saw)';

  @override
  String get event_2_30 => 'Syahadah Imam Ali ar-Ridha (as)';

  @override
  String get event_3_8 => 'Syahadah Imam Hasan al-Askari (as)';

  @override
  String get event_3_9 => 'Idul Zahra — Awal Imamah Imam Mahdi';

  @override
  String get event_3_17 => 'Kelahiran Nabi Muhammad (saw) & Imam Shadiq (as)';

  @override
  String get event_4_8 => 'Kelahiran Imam Hasan al-Askari (as)';

  @override
  String get event_4_10 => 'Syahadah Sayyidah Fathimah Maksumah (sa)';

  @override
  String get event_5_5 => 'Kelahiran Sayyidah Zainab (sa)';

  @override
  String get event_5_13 =>
      'Syahadah Sayyidah Fathimah az-Zahra (sa) - riwayat pertama';

  @override
  String get event_6_3 => 'Syahadah Sayyidah Fathimah az-Zahra (sa)';

  @override
  String get event_6_20 => 'Kelahiran Sayyidah Fathimah az-Zahra (sa)';

  @override
  String get event_7_1 => 'Kelahiran Imam Muhammad al-Baqir (as)';

  @override
  String get event_7_3 => 'Syahadah Imam Ali al-Hadi (as)';

  @override
  String get event_7_10 => 'Kelahiran Imam Muhammad al-Jawad (as)';

  @override
  String get event_7_13 => 'Kelahiran Imam Ali bin Abi Thalib (as) di Ka\'bah';

  @override
  String get event_7_25 => 'Syahadah Imam Musa al-Kazhim (as)';

  @override
  String get event_7_27 => 'Mab\'ats — Hari Diutusnya Nabi';

  @override
  String get event_8_3 => 'Kelahiran Imam Husain (as)';

  @override
  String get event_8_4 => 'Kelahiran Abbas (as)';

  @override
  String get event_8_5 => 'Kelahiran Imam Ali bin Husain (as)';

  @override
  String get event_8_11 => 'Kelahiran Ali al-Akbar (as)';

  @override
  String get event_8_15 => 'Kelahiran Imam Mahdi (ajf)';

  @override
  String get event_9_1 => 'Awal Ramadan';

  @override
  String get event_9_10 => 'Wafat Sayyidah Khadijah (sa)';

  @override
  String get event_9_15 => 'Kelahiran Imam Hasan al-Mujtaba (as)';

  @override
  String get event_9_19 => 'Imam Ali (as) Ditebas di Masjid Kufah';

  @override
  String get event_9_21 => 'Syahadah Imam Ali (as)';

  @override
  String get event_9_23 => 'Lailatulqadar (Malam Kemuliaan)';

  @override
  String get event_10_1 => 'Idulfitri';

  @override
  String get event_10_8 => 'Penghancuran Pemakaman Baqi';

  @override
  String get event_10_25 => 'Syahadah Imam Ja\'far ash-Shadiq (as)';

  @override
  String get event_11_1 => 'Kelahiran Sayyidah Fathimah Maksumah (sa)';

  @override
  String get event_11_11 => 'Kelahiran Imam Ali ar-Ridha (as)';

  @override
  String get event_11_29 => 'Syahadah Imam Muhammad al-Jawad (as)';

  @override
  String get event_12_1 => 'Pernikahan Imam Ali & Sayyidah Fathimah (sa)';

  @override
  String get event_12_7 => 'Syahadah Imam Muhammad al-Baqir (as)';

  @override
  String get event_12_9 => 'Hari Arafah & Syahadah Muslim bin Aqil';

  @override
  String get event_12_10 => 'Iduladha';

  @override
  String get event_12_15 => 'Kelahiran Imam Ali al-Hadi (as)';

  @override
  String get event_12_18 => 'Idul Ghadir — Pengangkatan Imam Ali';

  @override
  String get event_12_24 => 'Hari Mubahalah';
}
