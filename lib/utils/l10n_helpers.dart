import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/models/islamic_event.dart';

/// Localized names for values that are stored in English in the data layer.
String prayerName(AppLocalizations l, String name) {
  switch (name) {
    case 'Imsak': return l.prayerImsak;
    case 'Fajr': return l.prayerFajr;
    case 'Sunrise': return l.prayerSunrise;
    case 'Dhuhr': return l.prayerDhuhr;
    case 'Asr': return l.prayerAsr;
    case 'Sunset': return l.prayerSunset;
    case 'Maghrib': return l.prayerMaghrib;
    case 'Isha': return l.prayerIsha;
    case 'Midnight': return l.prayerMidnight;
  }
  return name;
}

String hijriMonthName(AppLocalizations l, int month) {
  switch (month) {
    case 1: return l.hijriMonth1;
    case 2: return l.hijriMonth2;
    case 3: return l.hijriMonth3;
    case 4: return l.hijriMonth4;
    case 5: return l.hijriMonth5;
    case 6: return l.hijriMonth6;
    case 7: return l.hijriMonth7;
    case 8: return l.hijriMonth8;
    case 9: return l.hijriMonth9;
    case 10: return l.hijriMonth10;
    case 11: return l.hijriMonth11;
    case 12: return l.hijriMonth12;
  }
  return '';
}

/// Title of a calendar event in the UI language (falls back to the English title).
String eventTitle(AppLocalizations l, IslamicEvent e) {
  switch ('${e.month}_${e.day}') {
    case '1_1': return l.event_1_1;
    case '1_2': return l.event_1_2;
    case '1_7': return l.event_1_7;
    case '1_9': return l.event_1_9;
    case '1_10': return l.event_1_10;
    case '1_25': return l.event_1_25;
    case '2_7': return l.event_2_7;
    case '2_13': return l.event_2_13;
    case '2_20': return l.event_2_20;
    case '2_28': return l.event_2_28;
    case '2_30': return l.event_2_30;
    case '3_8': return l.event_3_8;
    case '3_9': return l.event_3_9;
    case '3_17': return l.event_3_17;
    case '4_8': return l.event_4_8;
    case '4_10': return l.event_4_10;
    case '5_5': return l.event_5_5;
    case '5_13': return l.event_5_13;
    case '6_3': return l.event_6_3;
    case '6_20': return l.event_6_20;
    case '7_1': return l.event_7_1;
    case '7_3': return l.event_7_3;
    case '7_10': return l.event_7_10;
    case '7_13': return l.event_7_13;
    case '7_25': return l.event_7_25;
    case '7_27': return l.event_7_27;
    case '8_3': return l.event_8_3;
    case '8_4': return l.event_8_4;
    case '8_5': return l.event_8_5;
    case '8_11': return l.event_8_11;
    case '8_15': return l.event_8_15;
    case '9_1': return l.event_9_1;
    case '9_10': return l.event_9_10;
    case '9_15': return l.event_9_15;
    case '9_19': return l.event_9_19;
    case '9_21': return l.event_9_21;
    case '9_23': return l.event_9_23;
    case '10_1': return l.event_10_1;
    case '10_8': return l.event_10_8;
    case '10_25': return l.event_10_25;
    case '11_1': return l.event_11_1;
    case '11_11': return l.event_11_11;
    case '11_29': return l.event_11_29;
    case '12_1': return l.event_12_1;
    case '12_7': return l.event_12_7;
    case '12_9': return l.event_12_9;
    case '12_10': return l.event_12_10;
    case '12_15': return l.event_12_15;
    case '12_18': return l.event_12_18;
    case '12_24': return l.event_12_24;
  }
  return e.title;
}

String eventDescriptionL10n(AppLocalizations l, IslamicEvent e) {
  switch ('${e.month}_${e.day}') {
    case '1_1': return l.desc_1_1;
    case '1_10': return l.desc_1_10;
    case '3_17': return l.desc_3_17;
    case '10_1': return l.desc_10_1;
    case '12_10': return l.desc_12_10;
    case '12_18': return l.desc_12_18;
  }
  switch (e.type) {
    case 'martyrdom': return l.descMartyrdom;
    case 'birth': return l.descBirth;
    case 'eid': return l.descEid;
  }
  return l.descSpecial;
}

String eventTypeLabel(AppLocalizations l, String type) {
  switch (type) {
    case 'eid': return l.typeEid;
    case 'martyrdom': return l.typeMartyrdom;
    case 'birth': return l.typeBirth;
    case 'fast': return l.typeFasting;
  }
  return l.typeSpecial;
}

/// UI languages offered in Settings, with names in their own script.
const Map<String, String> appLanguageNames = {
  'en': 'English',
  'ur': 'اردو',
  'ar': 'العربية',
  'fa': 'فارسی',
  'hi': 'हिन्दी',
  'bn': 'বাংলা',
  'id': 'Bahasa Indonesia',
  'tr': 'Türkçe',
  'fr': 'Français',
  'ml': 'മലയാളം',
};
