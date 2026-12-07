import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/quran_translations.dart';
import 'package:quran_app/services/quran_text_service.dart';

/// Verifies the deduplicated v1.1.0 Qur'an data against the v1.0.4 per-surah
/// JSON (which is only present in the repository until it is removed).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<dynamic> index;
  setUpAll(() async {
    index = json.decode(await rootBundle.loadString('assets/quran_data/surahs_index.json')) as List;
  });

  test('Arabic text: 114 surahs, ayah counts match the surah index, 6236 ayahs', () async {
    final ar = await QuranTextService.instance.arabic();
    expect(ar.length, 114);
    var total = 0;
    for (var i = 0; i < 114; i++) {
      expect(ar[i].length, index[i]['total_verses'], reason: 'surah ${i + 1}');
      expect(ar[i].every((a) => a.trim().isNotEmpty), isTrue, reason: 'empty ayah in surah ${i + 1}');
      total += ar[i].length;
    }
    expect(total, 6236);
  });

  test('Transliteration aligned with Arabic', () async {
    final ar = await QuranTextService.instance.arabic();
    final tl = await QuranTextService.instance.transliteration();
    for (var i = 0; i < 114; i++) {
      expect(tl[i].length, ar[i].length, reason: 'surah ${i + 1}');
    }
  });

  test('Every bundled Tanzil translation has 6236 aligned, non-empty ayahs', () async {
    final ar = await QuranTextService.instance.arabic();
    for (final t in QuranTranslations.all) {
      final tr = await QuranTextService.instance.translation(t.id);
      expect(tr.length, 114, reason: t.id);
      for (var i = 0; i < 114; i++) {
        expect(tr[i].length, ar[i].length, reason: '${t.id} surah ${i + 1}');
        expect(tr[i].every((a) => a.trim().isNotEmpty), isTrue, reason: '${t.id} surah ${i + 1}');
      }
    }
  });

  test('Arabic equals v1.0.4 text except the 3 audited corrections', () async {
    final legacy = Directory('assets/quran_data/chapters');
    if (!legacy.existsSync()) {
      markTestSkipped('v1.0.4 chapter files already removed');
      return;
    }
    final ar = await QuranTextService.instance.arabic();
    final diffs = <String>[];
    for (var s = 1; s <= 114; s++) {
      final m = json.decode(File('assets/quran_data/chapters/$s.json').readAsStringSync()) as Map<String, dynamic>;
      final verses = m['verses'] as List;
      expect(verses.length, ar[s - 1].length);
      for (var a = 0; a < verses.length; a++) {
        if (verses[a]['text'] != ar[s - 1][a]) diffs.add('$s:${a + 1}');
      }
    }
    expect(diffs.toSet(), {'2:72', '37:164', '41:47'});
  });

  test('Legacy language codes resolve to a translation (settings migration)', () {
    for (final code in ['en', 'bn', 'es', 'fr', 'id', 'ru', 'sv', 'tr', 'ur', 'zh']) {
      expect(QuranTranslations.resolve(code).languageCode, code);
    }
    expect(QuranTranslations.resolve('ur.najafi').translator, contains('Najafi'));
    expect(QuranTranslations.resolve('unknown').id, 'en.sahih');
  });

  test('10 required translation languages are bundled', () {
    final langs = QuranTranslations.all.map((t) => t.languageCode).toSet();
    expect(langs.containsAll(['ur', 'en', 'fa', 'hi', 'bn', 'id', 'tr', 'fr', 'es', 'ml']), isTrue);
  });
}
