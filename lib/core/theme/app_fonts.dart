import 'package:flutter/widgets.dart';

import 'app_typography.dart';

/// Font family names declared in pubspec.yaml.
class AppFonts {
  AppFonts._();

  /// Used ONLY for Quranic Arabic text (supports Uthmani marks).
  static const String quran = 'AmiriQuran';

  /// General Arabic UI text (surah names, headings).
  static const String arabic = 'Amiri';

  /// Urdu interface text (buttons, navigation, labels, chips): Noto Naskh
  /// Arabic stays legible at small sizes where Nastaliq does not.
  static const String urdu = 'NotoNaskhArabic';

  /// Urdu reading text (translations of Quran, duas, ziyarat, Nahj al-Balagha,
  /// hadith; biographies and calendar descriptions): Noto Nastaliq Urdu.
  static const String urduReading = 'NotoNastaliqUrdu';

  /// v1.3.0 (v4 UI): fallbacks so a glyph missing from one Arabic-script
  /// face comes from one that has BOTH Arabic marks and Urdu letters.
  /// (Amiri Quran has no ہ ے ٹ ڈ ڑ ھ ک ؑ ؐ.)
  static const List<String> arabicFallback = [
    'Amiri',
    'NotoNaskhArabic',
    'ScheherazadeNew',
  ];

  /// Urdu: Nastaliq first, then Naskh faces that carry every Urdu letter
  /// and full Arabic harakat.
  static const List<String> urduFallback = [
    'NotoNastaliqUrdu',
    'NotoNaskhArabic',
    'Amiri',
  ];

  /// Shaping locales: HarfBuzz applies Arabic vs Urdu language rules
  /// (digit forms, heh / yeh variants, Nastaliq features) from these.
  static const Locale arabicLocale = Locale('ar');
  static const Locale urduLocale = Locale('ur');

  /// Non-Quranic Arabic (dua, ziyarat, hadith, names): Amiri, which covers
  /// Arabic marks and the Urdu letters some sources type Arabic with.
  static TextStyle arabicStyle({
    double? size,
    Color? color,
    double? height,
    FontWeight? fontWeight,
  }) => TextStyle(
    fontFamily: arabic,
    fontFamilyFallback: arabicFallback,
    fontSize: size,
    height: height,
    color: color,
    fontWeight: fontWeight,
    locale: arabicLocale,
  );

  /// Drop-in for AppFonts.amiri(...) with the bundled face, the
  /// Arabic/Urdu fallback chain and the Arabic shaping locale (so Arabic
  /// digits and month names are not shaped with Urdu rules in the Urdu UI).
  static TextStyle amiri({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) => arabicStyle(
    size: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );

  /// Nastaliq needs a tall line box: the font's own ascent+descent is 2.5 em.
  static const double nastaliqHeight = 2.25;

  /// Nastaliq looks about two sizes smaller than Naskh at the same size.
  static const double nastaliqBoost = 2;

  /// Style for a block of Urdu reading text in the reader's chosen Urdu
  /// font. Without [size] it uses the Urdu text size from Settings; a fixed
  /// [size] (the size a Latin text would use) moves with that slider.
  static TextStyle urduReadingStyle(double? size, {Color? color}) =>
      AppTypography.fromSettings().urdu(size: size, color: color);

  /// English reading text (translations) in the chosen English font.
  static TextStyle englishReadingStyle({
    double? size,
    Color? color,
    FontStyle? fontStyle,
  }) => AppTypography.fromSettings().english(
    size: size,
    color: color,
    fontStyle: fontStyle,
  );

  /// Quranic Arabic in the chosen Quran font.
  static TextStyle quranStyle({double? size, Color? color, double? height}) =>
      AppTypography.fromSettings().quran(
        size: size,
        color: color,
        height: height,
      );

  /// v1.2.0: style for a Quran translation in any of the 15 bundled
  /// languages. Urdu uses the reader's Urdu (Nastaliq) font, Persian a
  /// Naskh face, every other language the chosen reading font (Hindi,
  /// Bengali and Malayalam glyphs come from the system's Noto fonts).
  static TextStyle translationStyle(
    String languageCode, {
    double? size,
    Color? color,
  }) {
    if (languageCode == 'ur') return urduReadingStyle(null, color: color);
    if (languageCode == 'fa') {
      return TextStyle(
        fontFamily: urdu,
        fontFamilyFallback: arabicFallback,
        locale: const Locale('fa'),
        fontSize: (size ?? 16) + 2,
        height: 1.9,
        color: color,
      );
    }
    return englishReadingStyle(size: size, color: color);
  }
}
