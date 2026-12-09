import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/services/tts_service.dart';
import 'package:quran_app/core/theme/app_fonts.dart';
import 'package:quran_app/core/utils/script_text.dart';

/// v1.3.0 (v4 UI): Urdu and Arabic in one string are drawn (and read
/// aloud) each in its own face, locale and voice.
void main() {
  // An Urdu sentence (Al-Kafi, Urdu translation) quoting Arabic.
  const mixed =
      'آپ نے فرمایا: جو بھی قُلْ هُوَ اللَّهُ أَحَدٌ پڑھے اور اس پر ایمان لائے';
  // An Arabic dua typed with the Urdu heh (ہ), from Mafatih a'mal.
  const arabicWithUrduHeh = 'وَلَا اِلٰہَ اِلَّا ﷲُ، وَﷲُ ٲَكْبَرُ';
  // Urdu prose with honorifics and occasional marks only.
  const urduOnly = 'اور اللہ تعالیٰ نے امام علیؑ کو یقیناً قُربِ خدا عطا کیا';

  group('ScriptText.split', () {
    test('Urdu with an Arabic quotation gives Urdu / Arabic / Urdu runs', () {
      final runs = ScriptText.split(mixed);
      expect(runs.map((r) => r.kind).toList(), [
        ScriptKind.urdu,
        ScriptKind.arabic,
        ScriptKind.urdu,
      ]);
      expect(runs[1].text.trim(), 'قُلْ هُوَ اللَّهُ أَحَدٌ');
      // Nothing added or removed.
      expect(runs.map((r) => r.text).join(), mixed);
    });

    test('Arabic typed with Urdu letters stays one Arabic run', () {
      final runs = ScriptText.split(arabicWithUrduHeh);
      expect(runs, [const ScriptRun(arabicWithUrduHeh, ScriptKind.arabic)]);
    });

    test('Urdu with honorifics / izafat / tanween stays Urdu', () {
      final runs = ScriptText.split(urduOnly);
      expect(runs, [const ScriptRun(urduOnly, ScriptKind.urdu)]);
    });

    test('Latin text is untouched', () {
      expect(ScriptText.split('Hello 123'), [
        const ScriptRun('Hello 123', ScriptKind.other),
      ]);
      expect(ScriptText.isMixed(mixed), isTrue);
      expect(ScriptText.isMixed(urduOnly), isFalse);
    });

    test('direction follows the first strong character', () {
      expect(ScriptText.directionOf(mixed), TextDirection.rtl);
      expect(ScriptText.directionOf('12 Muharram محرم'), TextDirection.ltr);
      expect(ScriptText.directionOf('۱۲ محرم'), TextDirection.rtl);
    });
  });

  testWidgets('MixedScriptText draws each run in its own face and locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MixedScriptText(
            mixed,
            style: TextStyle(fontFamily: AppFonts.urduReading, fontSize: 18),
          ),
        ),
      ),
    );
    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(MixedScriptText),
        matching: find.byType(RichText),
      ),
    );
    expect(rich.textDirection, TextDirection.rtl);
    // Text.rich wraps our span in one carrying the default text style.
    final outer = rich.text as TextSpan;
    expect(outer.toPlainText(), mixed);
    final root = outer.children!.single as TextSpan;
    expect(root.style!.locale, const Locale('ur'));
    expect(root.style!.fontFamily, AppFonts.urduReading);
    expect(root.style!.fontFamilyFallback, contains('NotoNaskhArabic'));
    final arabic = root.children!
        .cast<TextSpan>()
        .firstWhere((s) => s.text!.contains('هُوَ'));
    expect(arabic.style!.fontFamily, AppFonts.arabic);
    expect(arabic.style!.locale, const Locale('ar'));
    expect(arabic.style!.fontFamilyFallback, contains('NotoNaskhArabic'));
    expect(tester.takeException(), isNull);
  });

  test('Quran / Urdu / Arabic styles carry fallbacks covering both scripts', () {
    final arabic = AppFonts.arabicStyle(size: 20);
    expect(arabic.locale, const Locale('ar'));
    expect(arabic.fontFamilyFallback, contains('NotoNaskhArabic'));
    final q = AppFonts.quranStyle(size: 20);
    expect(q.locale, const Locale('ar'));
    // Amiri / Naskh (full Urdu + Arabic coverage) before Amiri Quran.
    expect(q.fontFamilyFallback!.first, AppFonts.arabic);
    final u = AppFonts.urduReadingStyle(null);
    expect(u.locale, const Locale('ur'));
    expect(u.fontFamilyFallback, contains('NotoNaskhArabic'));
  });

  test('TTS reads a mixed string run by run, each in its own voice', () {
    final plan = TtsService.voicePlan(mixed);
    expect(plan.map((p) => p.$2).toList(), ['ur-PK', 'ar-SA', 'ur-PK']);
    expect(TtsService.voicePlan(urduOnly).single.$2, 'ur-PK');
    expect(TtsService.detectLanguage(arabicWithUrduHeh), 'ar-SA');
    expect(TtsService.voicePlan('Hello', language: 'en-US').single.$2, 'en-US');
  });
}
