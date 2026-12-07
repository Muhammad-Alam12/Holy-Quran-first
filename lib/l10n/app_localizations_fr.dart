// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Application Coran et Douas chiite';

  @override
  String get splashSubtitle => 'Coran, douas et horaires de prière';

  @override
  String get quickAccess => 'Accès rapide';

  @override
  String get navQuran => 'Coran';

  @override
  String get navDua => 'Doua';

  @override
  String get navTasbih => 'Tasbih';

  @override
  String get navQibla => 'Qibla';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get comingSoonBody =>
      'Merci de patienter,\ncette fonctionnalité arrivera très bientôt.';

  @override
  String get ok => 'OK';

  @override
  String get upcomingEvent => 'ÉVÉNEMENT À VENIR';

  @override
  String get nextEvent => 'Prochain événement';

  @override
  String get viewCalendar => 'Voir le calendrier';

  @override
  String get nextPrayer => 'Prochaine prière';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get specialDay => 'Jour particulier';

  @override
  String yearAH(int year) {
    return '$year H';
  }

  @override
  String get hijriDateTitle => 'Date islamique (hégirienne)';

  @override
  String get hijriDate => 'Date hégirienne';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Lever du soleil';

  @override
  String get prayerDhuhr => 'Dhohr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerSunset => 'Coucher du soleil';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Icha';

  @override
  String get prayerMidnight => 'Minuit';

  @override
  String get prayerTimes => 'Horaires de prière';

  @override
  String get detectingLocation => 'Détection de la position...';

  @override
  String get retry => 'Réessayer';

  @override
  String get calculatingTimes => 'Calcul des horaires...';

  @override
  String get canCombineWithAsr => 'Peut être regroupée avec Asr';

  @override
  String get canCombineWithIsha => 'Peut être regroupée avec Icha';

  @override
  String get customAlarms => 'Alarmes personnelles';

  @override
  String get add => 'Ajouter';

  @override
  String get customAlarmsHint =>
      'Programmez vos propres rappels quotidiens. Les alarmes d\'adhan des prières restent séparées.';

  @override
  String get noCustomAlarms => 'Aucune alarme personnelle pour l\'instant.';

  @override
  String get reminder => 'Rappel';

  @override
  String get newAlarm => 'Nouvelle alarme';

  @override
  String get label => 'Libellé';

  @override
  String get time => 'Heure';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get jafariFiqh => 'Fiqh jafarite';

  @override
  String get location => 'Position';

  @override
  String get locationNotSet => 'Position non définie';

  @override
  String get locationNotSetBody =>
      'Choisissez votre ville ou autorisez l\'accès à la position pour voir les horaires de prière et la direction de la Qibla.';

  @override
  String get useMyLocation => 'Utiliser ma position actuelle';

  @override
  String get chooseCity => 'Choisir la ville manuellement';

  @override
  String get searchCity => 'Rechercher une ville ou un pays';

  @override
  String get noCitiesFound => 'Aucune ville trouvée';

  @override
  String get searching => 'Recherche...';

  @override
  String get offlineCitiesOnly =>
      'Hors ligne – seules les villes intégrées sont affichées';

  @override
  String get locationServicesOff =>
      'La localisation est désactivée. Activez-la ou choisissez votre ville manuellement.';

  @override
  String get locationPermissionDenied =>
      'L\'autorisation de localisation a été refusée. Autorisez-la ou choisissez votre ville manuellement.';

  @override
  String get locationPermissionDeniedForever =>
      'L\'autorisation de localisation est refusée définitivement. Activez-la dans les paramètres de l\'application ou choisissez votre ville manuellement.';

  @override
  String get locationApproximate =>
      'Une position approximative est utilisée. Les horaires peuvent différer d\'une ou deux minutes.';

  @override
  String get locationUnavailable =>
      'Votre position est introuvable. Veuillez choisir votre ville manuellement.';

  @override
  String get openLocationSettings => 'Ouvrir les paramètres de localisation';

  @override
  String get openAppSettings => 'Ouvrir les paramètres de l\'application';

  @override
  String get locationSourceGps => 'Détectée par GPS';

  @override
  String get locationSourceManual => 'Choisie manuellement';

  @override
  String get prayerSettings => 'Réglages des horaires de prière';

  @override
  String get calculationMethod => 'Méthode de calcul';

  @override
  String get methodJafari => 'Chiite duodécimain (jafarite, Qom)';

  @override
  String get methodTehran => 'Institut de géophysique, Téhéran';

  @override
  String get manualAdjustments => 'Ajustements manuels';

  @override
  String minutesValue(int minutes) {
    return '$minutes min';
  }

  @override
  String get resetAdjustments => 'Réinitialiser les ajustements';

  @override
  String get qiblaCompass => 'Boussole de la Qibla';

  @override
  String get locationServicesDisabledTitle => 'Localisation désactivée';

  @override
  String get locationPermissionDeniedTitle =>
      'Autorisation de localisation refusée';

  @override
  String get connectionError => 'Erreur de connexion';

  @override
  String get compassImageMissing => 'Image de la boussole manquante';

  @override
  String get qibla => 'Qibla';

  @override
  String get heading => 'Cap';

  @override
  String get faceQibla => 'Tournez-vous vers la Qibla';

  @override
  String get calibrateCompass =>
      'Si la direction semble fausse, déplacez votre téléphone en forme de 8 pour calibrer la boussole.';

  @override
  String get compassUnavailable =>
      'Cet appareil n\'a pas de capteur de boussole. L\'angle de la Qibla par rapport au nord est affiché à la place.';

  @override
  String get holyQuran => 'Le Saint Coran';

  @override
  String get tabSurah => 'Sourate';

  @override
  String get tabParah => 'Juz';

  @override
  String get noSurahsFound => 'Aucune sourate trouvée.';

  @override
  String get noVersesFound => 'Aucun verset trouvé.';

  @override
  String errorPlayingAudio(String error) {
    return 'Erreur de lecture audio : $error';
  }

  @override
  String parahNumber(int number) {
    return 'Juz $number';
  }

  @override
  String surahNumber(int number) {
    return 'Sourate $number';
  }

  @override
  String get surahPrefix => 'Sourate';

  @override
  String get quranTranslation => 'Traduction du Coran';

  @override
  String get translationLanguage => 'Langue de traduction';

  @override
  String get additionalTranslations => 'Afficher aussi (facultatif)';

  @override
  String translatorName(String name) {
    return 'Traducteur : $name';
  }

  @override
  String get translationSourceNote =>
      'Les traductions sont affichées telles quelles depuis Tanzil.net (tanzil.net/trans). Texte arabe : Complexe du Roi Fahd, graphie othmanienne, lecture Hafs.';

  @override
  String get translationSources => 'Sources des traductions';

  @override
  String get holyDuas => 'Douas sacrées';

  @override
  String get duasSubtitle => 'Recueils et invocations classiques';

  @override
  String get searchDuasTitles => 'Rechercher douas, titres...';

  @override
  String get searchDuas => 'Rechercher des douas...';

  @override
  String get noDuasFound => 'Aucune doua trouvée';

  @override
  String get duaCollections => 'Recueils de douas';

  @override
  String get supplications => 'Invocations';

  @override
  String get duasForEveryOccasion => 'Des douas pour chaque occasion';

  @override
  String get taqeebatNamaz => 'Taqibat de la prière';

  @override
  String get postPrayerSupplications => 'Invocations après la prière';

  @override
  String get postPrayerSupplicationsTitle => 'Invocations après la prière';

  @override
  String get adhkarAfterPrayer => 'Adhkar et douas récités après chaque prière';

  @override
  String get daywiseDuas => 'Douas des jours';

  @override
  String get weeklySupplications => 'Invocations des jours de la semaine';

  @override
  String get famousDuas => 'Douas célèbres';

  @override
  String get famousDuasSubtitle => 'Koumayl, Noudba, Jawshan et plus';

  @override
  String get otherDuas => 'Autres douas';

  @override
  String get favorites => 'Favoris';

  @override
  String get dailyDua => 'Doua quotidienne';

  @override
  String get duaNabi => 'Doua du Prophète';

  @override
  String get ziyarat => 'Ziyarat';

  @override
  String get otherImportant => 'Autres importantes';

  @override
  String get otherImportantDuas => 'Autres douas importantes';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count douas',
      one: '1 doua',
    );
    return '$_temp0';
  }

  @override
  String supplicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invocations',
      one: '1 invocation',
    );
    return '$_temp0';
  }

  @override
  String get supplications103 => '103 invocations';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return '$_temp0';
  }

  @override
  String sectionNumber(int number) {
    return 'Section $number';
  }

  @override
  String get noFavoritesYet => 'Pas encore de favoris';

  @override
  String get noDuasInCategory => 'Aucune doua dans cette catégorie';

  @override
  String get translation => 'Traduction';

  @override
  String get transliteration => 'Translittération';

  @override
  String get englishTranslation => 'Traduction anglaise';

  @override
  String get urduTranslation => 'Traduction ourdoue';

  @override
  String get importance => 'Importance';

  @override
  String get instructions => 'Instructions';

  @override
  String get benefits => 'Bienfaits';

  @override
  String get failedToLoadDuas => 'Échec du chargement des douas';

  @override
  String get noTaqeebatLoaded => 'Aucun taqibat chargé';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get fajrDawn => 'Fajr (aube)';

  @override
  String get dhuhrAsr => 'Dhohr / Asr';

  @override
  String get asrAfternoon => 'Asr (après-midi)';

  @override
  String get maghribSunset => 'Maghrib (coucher du soleil)';

  @override
  String get ishaNight => 'Icha (nuit)';

  @override
  String get duaLibrary => 'Bibliothèque Mafatih';

  @override
  String get duaLibrarySubtitle =>
      'Douas, ziyarat et Sahifa – arabe, ourdou, anglais';

  @override
  String get catSahifa => 'Sahifa Sajjadiyya';

  @override
  String get catZiyarat => 'Ziyarat';

  @override
  String get catRamadhan => 'Ramadan';

  @override
  String get catSalaat => 'Prières (salat)';

  @override
  String get catFamous => 'Douas célèbres';

  @override
  String get catDhulhijjah => 'Dhou al-Hijja';

  @override
  String get catDaily => 'Douas quotidiennes';

  @override
  String get catRajab => 'Rajab';

  @override
  String get catShaban => 'Chaabane';

  @override
  String get catMuharramEid => 'Mouharram et Aïds';

  @override
  String get catWeek => 'Jours de la semaine';

  @override
  String get sources => 'Sources';

  @override
  String sourceLabel(String source) {
    return 'Source : $source';
  }

  @override
  String urduSourceLabel(String source) {
    return 'Ourdou : $source';
  }

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String get unlimited => 'Illimité';

  @override
  String ofTarget(String target) {
    return 'sur $target';
  }

  @override
  String get completed => 'Terminé !';

  @override
  String nextDhikr(int count, String name) {
    return 'Suivant : $name  ×$count';
  }

  @override
  String get tapToBegin => 'Touchez pour commencer';

  @override
  String remainingCount(int count) {
    return '$count restants';
  }

  @override
  String get dhikrNoLimit => 'Dhikr d\'Allah · Sans limite';

  @override
  String get tapToCount => 'Touchez pour compter';

  @override
  String get chooseDhikr => 'Choisir un dhikr';

  @override
  String get customDhikr => 'Dhikr personnel';

  @override
  String get addCustomDhikr => 'Ajouter un dhikr personnel';

  @override
  String get dhikrText => 'Texte du dhikr';

  @override
  String get target => 'Objectif';

  @override
  String get noLimit => 'Sans limite';

  @override
  String get targetReached => 'Objectif atteint';

  @override
  String get delete => 'Supprimer';

  @override
  String get meaningAllahuAkbar => 'Allah est le plus Grand';

  @override
  String get meaningAlhamdulillah => 'Louange à Allah';

  @override
  String get meaningSubhanAllah => 'Gloire à Allah';

  @override
  String get meaningSalawat =>
      'Ô Allah, prie sur Muhammad et la famille de Muhammad';

  @override
  String get meaningIstighfar =>
      'Je demande pardon à Allah, mon Seigneur, et je me repens auprès de Lui';

  @override
  String get meaningTahlil => 'Il n\'y a de dieu qu\'Allah';

  @override
  String get meaningHawqala =>
      'Il n\'y a de force ni de puissance qu\'en Allah';

  @override
  String get meaningSubhanAllahWaBihamdihi => 'Gloire et louange à Allah';

  @override
  String get meaningAfw => '(Je demande) le pardon';

  @override
  String get meaningFaraj => 'Ô Allah, hâte la délivrance de Ton wali';

  @override
  String get meaningDhikrullah => 'Le rappel d\'Allah';

  @override
  String get jafariCalendar => 'Calendrier islamique jafarite';

  @override
  String monthEventsTitle(String month, int year) {
    return '$month $year H  —  Événements';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
    );
    return '$_temp0';
  }

  @override
  String get noEventsDay => 'Aucun événement ce jour';

  @override
  String get noEventsMonth => 'Aucun événement ce mois-ci';

  @override
  String get typeEid => 'Aïd';

  @override
  String get typeMartyrdom => 'Martyre';

  @override
  String get typeBirth => 'Naissance';

  @override
  String get typeFasting => 'Jeûne';

  @override
  String get typeSpecial => 'Particulier';

  @override
  String get desc_1_1 =>
      'Le premier jour de l\'année lunaire islamique marque le début de Mouharram, mois sacré de deuil et de commémoration.';

  @override
  String get desc_1_10 =>
      'Le jour d\'Achoura. Le petit-fils bien-aimé du Prophète, l\'Imam Husayn ibn Ali (as), fut martyrisé à Karbala pour la vérité et la justice.';

  @override
  String get desc_3_17 =>
      'L\'anniversaire de la naissance du Saint Prophète Muhammad (psl) et de l\'Imam Jafar al-Sadiq (as).';

  @override
  String get desc_10_1 =>
      'L\'Aïd al-Fitr est la fête de la rupture du jeûne après le mois béni du Ramadan.';

  @override
  String get desc_12_10 =>
      'L\'Aïd al-Adha commémore la disposition du Prophète Ibrahim (as) à sacrifier son fils Ismaïl (as) par obéissance à Allah.';

  @override
  String get desc_12_18 =>
      'L\'Aïd al-Ghadir célèbre la désignation de l\'Imam Ali (as) comme successeur du Prophète Muhammad (psl).';

  @override
  String get descMartyrdom =>
      'Un jour de deuil et de commémoration pour l\'une des saintes personnalités des Ahl al-Bayt (as).';

  @override
  String get descBirth =>
      'Un jour de joie marquant la naissance bénie de l\'une des saintes personnalités de la famille du Prophète (as).';

  @override
  String get descEid =>
      'Une fête bénie du calendrier islamique, célébrée par la prière et la gratitude.';

  @override
  String get descSpecial =>
      'Une occasion particulière du calendrier islamique, observée par la prière et le rappel.';

  @override
  String get hijriMonth1 => 'Mouharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Joumada al-Oula';

  @override
  String get hijriMonth6 => 'Joumada al-Thania';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Chaabane';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Chawwal';

  @override
  String get hijriMonth11 => 'Dhou al-Qi\'da';

  @override
  String get hijriMonth12 => 'Dhou al-Hijja';

  @override
  String get settings => 'Paramètres';

  @override
  String get showTranslation => 'Afficher la traduction';

  @override
  String get arabicFont => 'Police arabe';

  @override
  String get translationFont => 'Police de traduction';

  @override
  String get enableAzan => 'Activer l\'adhan (alarme de prière)';

  @override
  String get enableAzanSubtitle =>
      'Jouer l\'adhan automatiquement aux heures de prière';

  @override
  String get eventNotifications => 'Notifications des événements islamiques';

  @override
  String get eventNotificationsSubtitle => 'Être averti des événements à venir';

  @override
  String get termsAndConditions => 'Conditions générales';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get appLanguage => 'Langue de l\'application';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String azanNotificationTitle(String prayer) {
    return 'Adhan de $prayer';
  }

  @override
  String azanNotificationBody(String prayer) {
    return 'C\'est l\'heure de la prière de $prayer';
  }

  @override
  String get stop => 'Arrêter';

  @override
  String get islamicEventsChannel => 'Événements islamiques';

  @override
  String get islamicEventsChannelDescription =>
      'Notifications des dates et événements islamiques importants';

  @override
  String get ziyaratProphet => 'Ziyarat - Prophète Muhammad ﷺ';

  @override
  String get ziyaratFatima => 'Ziyarat - Sayyida Fatima (sa)';

  @override
  String get ziyaratAli => 'Ziyarat - Imam Ali (as)';

  @override
  String get ziyaratHasan => 'Ziyarat - Imam Hasan (as)';

  @override
  String get ziyaratAshura => 'Ziyarat d\'Achoura';

  @override
  String get ziyaratShuhada => 'Ziyarat - Martyrs de Karbala';

  @override
  String get ziyaratSajjad => 'Ziyarat - Imam Zayn al-Abidin (as)';

  @override
  String get ziyaratBaqir => 'Ziyarat - Imam al-Baqir (as)';

  @override
  String get ziyaratSadiq => 'Ziyarat - Imam Jafar al-Sadiq (as)';

  @override
  String get ziyaratKazim => 'Ziyarat - Imam Moussa al-Kazim (as)';

  @override
  String get ziyaratRida => 'Ziyarat - Imam Ali al-Rida (as)';

  @override
  String get ziyaratTaqi => 'Ziyarat - Imam Muhammad al-Taqi (as)';

  @override
  String get ziyaratNaqi => 'Ziyarat - Imam Ali al-Naqi (as)';

  @override
  String get ziyaratAskari => 'Ziyarat - Imam Hasan al-Askari (as)';

  @override
  String get ziyaratMahdi => 'Ziyarat - Imam al-Mahdi (aj)';

  @override
  String get duaMarifatImam => 'Doua de la connaissance de l\'Imam';

  @override
  String get event_1_1 => 'Nouvel An islamique';

  @override
  String get event_1_2 => 'Arrivée de l\'Imam Hussain (as) à Karbala';

  @override
  String get event_1_7 => 'Privation d\'eau imposée aux Ahl al-Bayt';

  @override
  String get event_1_9 => 'Tasoua — veille d\'Achoura';

  @override
  String get event_1_10 => 'Achoura — martyre de l\'Imam Hussain (as)';

  @override
  String get event_1_25 => 'Martyre de l\'Imam Ali al-Sajjad (as)';

  @override
  String get event_2_7 => 'Martyre de l\'Imam Hasan al-Mujtaba (as)';

  @override
  String get event_2_13 => 'Martyre de Sayyida Sakina (sa)';

  @override
  String get event_2_20 => 'Arbaïn — 40e jour après Achoura';

  @override
  String get event_2_28 => 'Décès du Prophète Muhammad (psl)';

  @override
  String get event_2_30 => 'Martyre de l\'Imam Ali al-Rida (as)';

  @override
  String get event_3_8 => 'Martyre de l\'Imam Hasan al-Askari (as)';

  @override
  String get event_3_9 =>
      'Aïd al-Zahra — début de l\'imamat de l\'Imam al-Mahdi';

  @override
  String get event_3_17 =>
      'Naissance du Prophète Muhammad (psl) et de l\'Imam al-Sadiq (as)';

  @override
  String get event_4_8 => 'Naissance de l\'Imam Hasan al-Askari (as)';

  @override
  String get event_4_10 => 'Martyre de Sayyida Fatima Masuma (sa)';

  @override
  String get event_5_5 => 'Naissance de Sayyida Zaynab (sa)';

  @override
  String get event_5_13 =>
      'Martyre de Sayyida Fatima al-Zahra (sa) - 1re narration';

  @override
  String get event_6_3 => 'Martyre de Sayyida Fatima al-Zahra (sa)';

  @override
  String get event_6_20 => 'Naissance de Sayyida Fatima al-Zahra (sa)';

  @override
  String get event_7_1 => 'Naissance de l\'Imam Muhammad al-Baqir (as)';

  @override
  String get event_7_3 => 'Martyre de l\'Imam Ali al-Hadi (as)';

  @override
  String get event_7_10 => 'Naissance de l\'Imam Muhammad al-Jawad (as)';

  @override
  String get event_7_13 =>
      'Naissance de l\'Imam Ali ibn Abi Talib (as) dans la Kaaba';

  @override
  String get event_7_25 => 'Martyre de l\'Imam Moussa al-Kadhim (as)';

  @override
  String get event_7_27 => 'Mab\'ath — jour de la mission du Prophète';

  @override
  String get event_8_3 => 'Naissance de l\'Imam Husayn (as)';

  @override
  String get event_8_4 => 'Naissance de Hazrat Abbas (as)';

  @override
  String get event_8_5 => 'Naissance de l\'Imam Ali ibn Husayn (as)';

  @override
  String get event_8_11 => 'Naissance de Hazrat Ali al-Akbar (as)';

  @override
  String get event_8_15 => 'Naissance de l\'Imam al-Mahdi (aj)';

  @override
  String get event_9_1 => 'Début du Ramadan';

  @override
  String get event_9_10 => 'Décès de Sayyida Khadija (sa)';

  @override
  String get event_9_15 => 'Naissance de l\'Imam Hasan al-Mujtaba (as)';

  @override
  String get event_9_19 => 'L\'Imam Ali (as) frappé dans la mosquée de Koufa';

  @override
  String get event_9_21 => 'Martyre de l\'Imam Ali (as)';

  @override
  String get event_9_23 => 'Laylat al-Qadr (la Nuit du Destin)';

  @override
  String get event_10_1 => 'Aïd al-Fitr';

  @override
  String get event_10_8 => 'Démolition du cimetière d\'al-Baqi';

  @override
  String get event_10_25 => 'Martyre de l\'Imam Jafar al-Sadiq (as)';

  @override
  String get event_11_1 => 'Naissance de Sayyida Fatima Masuma (sa)';

  @override
  String get event_11_11 => 'Naissance de l\'Imam Ali al-Rida (as)';

  @override
  String get event_11_29 => 'Martyre de l\'Imam Muhammad al-Jawad (as)';

  @override
  String get event_12_1 => 'Mariage de l\'Imam Ali et de Sayyida Fatima (sa)';

  @override
  String get event_12_7 => 'Martyre de l\'Imam Muhammad al-Baqir (as)';

  @override
  String get event_12_9 => 'Jour d\'Arafat et martyre de Muslim ibn Aqil';

  @override
  String get event_12_10 => 'Aïd al-Adha';

  @override
  String get event_12_15 => 'Naissance de l\'Imam Ali al-Hadi (as)';

  @override
  String get event_12_18 => 'Aïd al-Ghadir — désignation de l\'Imam Ali';

  @override
  String get event_12_24 => 'Aïd al-Moubahala';
}
