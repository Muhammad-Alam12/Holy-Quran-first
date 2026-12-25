import 'package:get/get.dart';

import 'generated/ui_ar.dart';
import 'generated/ui_bn.dart';
import 'generated/ui_es.dart';
import 'generated/ui_fa.dart';
import 'generated/ui_fr.dart';
import 'generated/ui_hi.dart';
import 'generated/ui_id.dart';
import 'generated/ui_ml.dart';
import 'generated/ui_tr.dart';
import 'generated/ui_ur_v120.dart';
import 'onboarding_v4.dart';
import 'strings_v140.dart';
import 'strings_v150.dart';
import 'strings_v151.dart';
import 'urdu_content.dart';
import 'urdu_strings.dart';

/// The app's single localisation table (GetX `Translations`, used through
/// `.tr` / `.trParams`). Keys are the English text: English needs no map
/// because a missing key falls back to the key itself.
///
/// * [urduStrings]: interface strings.
/// * [urduContent]: generated Urdu for text that comes from the bundled data
///   (titles, source details, rubrics, calendar, biographies).
///
/// Recited Arabic and the published Urdu translations of the Quran, duas and
/// ziyarat are never translated here; they are shown from the data as is.
///
/// v1.2.0: 11 interface languages. Arabic, Persian, Hindi, Bengali,
/// Indonesian, Turkish, French, Spanish and Malayalam come from
/// generated/ui_<lang>.dart (v1.4.0: plus strings_v140.dart; v1.5.x: strings_v150.dart, strings_v151.dart) (strings reused from FIRST v1.1.0's ARB files
/// where they existed, the rest machine-drafted, plus calendar events and
/// Masumeen names). Any key missing in a language falls back to English.
class AppTranslations extends Translations {
  static final Map<String, String> urdu = {
    // v1.5.0 / v1.5.1 drafts first: any reviewed Urdu below wins.
    ...stringsV150['ur']!,
    ...stringsV151['ur']!,
    ...uiUrV120,
    ...urduContent,
    ...urduStrings,
    ...onboardingV4['ur']!,
  };

  /// Id-style keys whose English differs from the key itself.
  static const Map<String, String> english = {
    'language.en': 'English',
    'language.ur': 'Urdu',
    'Shia Quran and Dua App': 'Shia Quran and Dua App',
    'compass.N': 'N',
    'compass.E': 'E',
    'compass.S': 'S',
    'compass.W': 'W',
    'compass.NE': 'NE',
    'compass.SE': 'SE',
    'compass.SW': 'SW',
    'compass.NW': 'NW',
    'list.comma': ',',
    'daypart.morning': 'AM',
    'daypart.noon': 'PM',
    'daypart.afternoon': 'PM',
    'daypart.evening': 'PM',
    'daypart.night': 'PM',
    'duration.hm': '@hh @mm',
    'duration.m': '@mm',
  };

  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': english,
    'ur_PK': urdu,
    'ar_SA': {
      ...contentAr,
      ...uiAr,
      ...onboardingV4['ar']!,
      ...stringsV140['ar']!,
      ...stringsV150['ar']!,
      ...stringsV151['ar']!,
    },
    'fa_IR': {
      ...contentFa,
      ...uiFa,
      ...onboardingV4['fa']!,
      ...stringsV140['fa']!,
      ...stringsV150['fa']!,
      ...stringsV151['fa']!,
    },
    'hi_IN': {
      ...contentHi,
      ...uiHi,
      ...onboardingV4['hi']!,
      ...stringsV140['hi']!,
      ...stringsV150['hi']!,
      ...stringsV151['hi']!,
    },
    'bn_BD': {
      ...contentBn,
      ...uiBn,
      ...onboardingV4['bn']!,
      ...stringsV140['bn']!,
      ...stringsV150['bn']!,
      ...stringsV151['bn']!,
    },
    'id_ID': {
      ...contentId,
      ...uiId,
      ...onboardingV4['id']!,
      ...stringsV140['id']!,
      ...stringsV150['id']!,
      ...stringsV151['id']!,
    },
    'tr_TR': {
      ...contentTr,
      ...uiTr,
      ...onboardingV4['tr']!,
      ...stringsV140['tr']!,
      ...stringsV150['tr']!,
      ...stringsV151['tr']!,
    },
    'fr_FR': {
      ...contentFr,
      ...uiFr,
      ...onboardingV4['fr']!,
      ...stringsV140['fr']!,
      ...stringsV150['fr']!,
      ...stringsV151['fr']!,
    },
    'es_ES': {
      ...contentEs,
      ...uiEs,
      ...onboardingV4['es']!,
      ...stringsV140['es']!,
      ...stringsV150['es']!,
      ...stringsV151['es']!,
    },
    'ml_IN': {
      ...contentMl,
      ...uiMl,
      ...onboardingV4['ml']!,
      ...stringsV140['ml']!,
      ...stringsV150['ml']!,
      ...stringsV151['ml']!,
    },
  };
}
