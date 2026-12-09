import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/quran_translations.dart';

/// Loads the Qur'an text and translations lazily (only what is needed) and
/// decodes them off the UI thread.
///
/// Arabic: King Fahd Complex (KFGQPC) Uthmanic Hafs text as shipped in
/// v1.0.4, with 3 audited fixes (see docs/upgrade/quran_accuracy_report.md).
class QuranTextService {
  QuranTextService._();
  static final QuranTextService instance = QuranTextService._();

  static const arabicAsset = 'assets/quran_data/text/quran_kfgqpc_hafs.json.gz';
  static const transliterationAsset = 'assets/quran_data/text/transliteration.json.gz';

  Future<List<List<String>>>? _arabic;
  Future<List<List<String>>>? _translit;
  final Map<String, Future<List<List<String>>>> _translations = {};

  Future<List<List<String>>> arabic() => _arabic ??= _loadJson(arabicAsset);
  Future<List<List<String>>> transliteration() => _translit ??= _loadJson(transliterationAsset);

  Future<List<List<String>>> translation(String id) {
    final info = QuranTranslations.resolve(id);
    return _translations[info.id] ??= _loadTanzil(info.assetPath);
  }

  /// Forgets every cached load (tests: a future cached in one test's
  /// fake-async zone never completes in the next test).
  @visibleForTesting
  void resetCache() {
    _arabic = null;
    _translit = null;
    _translations.clear();
  }

  /// Drops cached translations that are not in [keep] to bound memory.
  void trimTranslations(Iterable<String> keep) {
    final k = keep.map((e) => QuranTranslations.resolve(e).id).toSet();
    _translations.removeWhere((id, _) => !k.contains(id));
  }

  Future<List<List<String>>> _loadJson(String asset) async {
    final data = await rootBundle.load(asset);
    return compute(_decodeJsonGz, data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }

  Future<List<List<String>>> _loadTanzil(String asset) async {
    final data = await rootBundle.load(asset);
    return compute(_decodeTanzilGz, data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }
}

List<List<String>> _decodeJsonGz(Uint8List bytes) {
  final map = json.decode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
  return (map['surahs'] as List).map((s) => (s as List).cast<String>().toList()).toList();
}

/// Parses Tanzil "txt-2" format: `surah|ayah|text`, `#` lines are the licence header.
List<List<String>> _decodeTanzilGz(Uint8List bytes) {
  final out = List<List<String>>.generate(114, (_) => <String>[]);
  for (final line in const LineSplitter().convert(utf8.decode(gzip.decode(bytes)))) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final a = line.indexOf('|');
    final b = line.indexOf('|', a + 1);
    if (a < 0 || b < 0) continue;
    final s = int.parse(line.substring(0, a));
    final v = int.parse(line.substring(a + 1, b));
    final list = out[s - 1];
    // Ayahs are in order in the source; guard anyway.
    while (list.length < v - 1) {
      list.add('');
    }
    list.add(line.substring(b + 1));
  }
  return out;
}
