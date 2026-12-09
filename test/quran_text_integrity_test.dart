import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/constants/quran_translations.dart';
import 'package:quran_app/features/quran/data/datasources/quran_text_service.dart';

/// Verifies the deduplicated v1.1.0 Qur'an data against the v1.0.4 per-surah
/// JSON (via a fingerprint fixture, since those files were removed).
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
    // The v1.0.4 per-surah files were removed from the bundle (size), so the
    // comparison uses a fingerprint of them (test/fixtures/quran_v104_fingerprint.json,
    // generated from tag v1.0.4-original) plus the old/new text of the 3 fixes.
    final fx = json.decode(File('test/fixtures/quran_v104_fingerprint.json').readAsStringSync()) as Map<String, dynamic>;
    final hashes = (fx['surah_fnv1a32'] as List).cast<int>();
    final corrections = (fx['corrections'] as Map).cast<String, dynamic>();
    expect(corrections.keys.toSet(), {'2:72', '37:164', '41:47'});
    final ar = await QuranTextService.instance.arabic();
    expect(hashes.length, 114);
    for (var s = 1; s <= 114; s++) {
      final ayahs = List<String>.of(ar[s - 1]);
      for (final e in corrections.entries) {
        final p = e.key.split(':').map(int.parse).toList();
        if (p[0] != s) continue;
        expect(ayahs[p[1] - 1], e.value['new'], reason: 'corrected text of ${e.key}');
        expect(e.value['new'], isNot(e.value['old']));
        ayahs[p[1] - 1] = e.value['old'] as String;
      }
      expect(_fnv1a32(ayahs.join('\n')), hashes[s - 1], reason: 'surah $s differs from v1.0.4');
    }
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

/// FNV-1a 32-bit over UTF-16 code units (same as the fixture generator).
int _fnv1a32(String s) {
  var h = 0x811c9dc5;
  for (final cu in s.codeUnits) {
    h ^= cu;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}
