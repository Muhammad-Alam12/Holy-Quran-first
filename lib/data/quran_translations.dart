/// Catalogue of bundled Qur'an translations.
///
/// Every file in `assets/quran_data/translations/` is a verbatim, gzip-wrapped
/// copy of the Tanzil.net text file (`tanzil.net/trans/?transID=<id>&type=txt-2`)
/// including Tanzil's own header. Nothing is machine-translated or edited.
/// Tanzil terms: non-commercial use; link back to https://tanzil.net/trans/.
class QuranTranslationInfo {
  const QuranTranslationInfo({
    required this.id,
    required this.languageCode,
    required this.languageName,
    required this.translator,
    this.rtl = false,
  });

  /// Tanzil translation id, e.g. `ur.maududi`.
  final String id;
  final String languageCode;

  /// Language name in its own script.
  final String languageName;
  final String translator;
  final bool rtl;

  String get assetPath => 'assets/quran_data/translations/$id.txt.gz';
  String get sourceUrl => 'https://tanzil.net/trans/?transID=$id';
}

class QuranTranslations {
  QuranTranslations._();

  static const all = <QuranTranslationInfo>[
    QuranTranslationInfo(id: 'ur.maududi', languageCode: 'ur', languageName: 'اردو', translator: "Abul A'ala Maududi", rtl: true),
    QuranTranslationInfo(id: 'ur.najafi', languageCode: 'ur', languageName: 'اردو', translator: 'Muhammad Hussain Najafi', rtl: true),
    QuranTranslationInfo(id: 'en.sahih', languageCode: 'en', languageName: 'English', translator: 'Saheeh International'),
    QuranTranslationInfo(id: 'en.qarai', languageCode: 'en', languageName: 'English', translator: 'Ali Quli Qarai'),
    QuranTranslationInfo(id: 'fa.makarem', languageCode: 'fa', languageName: 'فارسی', translator: 'Naser Makarem Shirazi', rtl: true),
    QuranTranslationInfo(id: 'hi.hindi', languageCode: 'hi', languageName: 'हिन्दी', translator: 'Suhel Farooq Khan & Saifur Rahman Nadwi'),
    QuranTranslationInfo(id: 'bn.bengali', languageCode: 'bn', languageName: 'বাংলা', translator: 'Muhiuddin Khan'),
    QuranTranslationInfo(id: 'id.indonesian', languageCode: 'id', languageName: 'Bahasa Indonesia', translator: 'Indonesian Ministry of Religious Affairs'),
    QuranTranslationInfo(id: 'tr.diyanet', languageCode: 'tr', languageName: 'Türkçe', translator: 'Diyanet İşleri'),
    QuranTranslationInfo(id: 'fr.hamidullah', languageCode: 'fr', languageName: 'Français', translator: 'Muhammad Hamidullah'),
    QuranTranslationInfo(id: 'es.garcia', languageCode: 'es', languageName: 'Español', translator: 'Muhammad Isa García'),
    QuranTranslationInfo(id: 'ml.abdulhameed', languageCode: 'ml', languageName: 'മലയാളം', translator: 'Cheriyamundam Abdul Hameed & Kunhi Mohammed Parappoor'),
    // Kept so that users who picked these languages in v1.0.x keep a translation.
    QuranTranslationInfo(id: 'ru.kuliev', languageCode: 'ru', languageName: 'Русский', translator: 'Elmir Kuliev'),
    QuranTranslationInfo(id: 'sv.bernstrom', languageCode: 'sv', languageName: 'Svenska', translator: 'Knut Bernström'),
    QuranTranslationInfo(id: 'zh.jian', languageCode: 'zh', languageName: '中文', translator: 'Ma Jian'),
  ];

  /// Default translation per language code (matches what v1.0.x showed).
  static const _defaults = {
    'ur': 'ur.maududi', 'en': 'en.sahih', 'fa': 'fa.makarem', 'hi': 'hi.hindi',
    'bn': 'bn.bengali', 'id': 'id.indonesian', 'tr': 'tr.diyanet', 'fr': 'fr.hamidullah',
    'es': 'es.garcia', 'ml': 'ml.abdulhameed', 'ru': 'ru.kuliev', 'sv': 'sv.bernstrom', 'zh': 'zh.jian',
  };

  static QuranTranslationInfo? byId(String? id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Accepts either a translation id (`ur.najafi`) or a bare language code
  /// (`ur`, the value stored by v1.0.x) and returns a translation.
  static QuranTranslationInfo resolve(String? idOrLanguage) {
    final direct = byId(idOrLanguage);
    if (direct != null) return direct;
    return byId(_defaults[idOrLanguage] ?? 'en.sahih')!;
  }
}
