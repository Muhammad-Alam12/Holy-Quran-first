import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/i18n/app_translations.dart';

import 'i18n_test.dart' as i18n;

/// v1.4.0: every English UI string passed to `.tr` / `.trParams` in lib/
/// (including the features ported from SECOND v1.7.0) exists in all ten
/// non-English UI languages, so no screen falls back to English.
void main() {
  test('every UI string exists in all 11 UI languages', () {
    final keys = {...i18n.sourceKeys(), ...i18n.dynamicKeys()};
    final tables = AppTranslations().keys;
    expect(tables.length, 11);
    for (final e in tables.entries) {
      if (e.key == 'en_US') continue;
      final missing = keys.where((k) => !e.value.containsKey(k)).toList();
      expect(missing, isEmpty, reason: '${e.key} lacks: $missing');
    }
  });

  test('v1.4.0 drafts keep every @placeholder', () {
    final ph = RegExp(r'@\w+');
    for (final e in AppTranslations().keys.entries) {
      for (final k in [
        'Support @app',
        'I would like to support @app',
        'Explain this hadith (@ref) in simple words: its meaning and lessons.',
        'Tell me about @name: their life, teachings and virtues.',
      ]) {
        final v = e.value[k];
        if (v == null) continue;
        for (final m in ph.allMatches(k)) {
          expect(v, contains(m.group(0)), reason: '${e.key}: $k');
        }
      }
    }
  });
}
