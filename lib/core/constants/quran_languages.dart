import 'quran_translations.dart';

/// A Quran translation the reader can show under the Arabic.
///
/// v1.2.0: Tawalla's reader now reads FIRST's 15 bundled Tanzil
/// translations (see [QuranTranslations]); [code] is the Tanzil id, e.g.
/// `ur.najafi`. Nothing is machine-translated.
class QuranLanguage {
  const QuranLanguage({
    required this.code,
    required this.label,
    required this.isRtl,
    required this.sourceNote,
    required this.languageCode,
    required this.translator,
  });

  /// Tanzil translation id (`en.sahih`).
  final String code;

  /// Language name in its own script (`اردو`, `English`).
  final String label;
  final bool isRtl;
  final String sourceNote;

  /// ISO language code (`ur`).
  final String languageCode;
  final String translator;
}

class QuranLanguages {
  QuranLanguages._();

  /// Default translation (Saheeh International, as in FIRST v1.0.x).
  static const String primaryCode = 'en.sahih';

  static final List<QuranLanguage> all = [
    for (final t in QuranTranslations.all)
      QuranLanguage(
        code: t.id,
        label: t.languageName,
        isRtl: t.rtl,
        sourceNote: '${t.translator} — Tanzil.net (${t.id})',
        languageCode: t.languageCode,
        translator: t.translator,
      ),
  ];

  /// Accepts a Tanzil id or a bare language code saved by an older version
  /// (`ur`, `en`) and returns the matching translation.
  static QuranLanguage byCode(String code) {
    final id = QuranTranslations.resolve(code).id;
    return all.firstWhere((l) => l.code == id, orElse: () => all.first);
  }

  /// Default translation for a UI language, or null when none is bundled
  /// (Arabic).
  static String? defaultFor(String uiLanguage) {
    for (final t in QuranTranslations.all) {
      if (t.languageCode == uiLanguage) {
        return QuranTranslations.resolve(uiLanguage).id;
      }
    }
    return null;
  }
}
