import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/constants/quran_translations.dart';
import '../../../../core/utils/arabic_utils.dart';
import '../models/chapter_model.dart';
import '../models/surah_info_model.dart';
import '../models/verse_model.dart';
import 'quran_text_service.dart';

/// Reads the bundled Quran. Nothing here edits the text.
///
/// v1.2.0: Tawalla's reader on FIRST's data. Arabic is the audited KFGQPC
/// Uthmani Hafs text (6,236 ayahs), translations are the 15 verbatim
/// Tanzil.net files; both are decoded lazily off the UI thread by
/// [QuranTextService].
class QuranLocalDataSource {
  QuranLocalDataSource({QuranTextService? text})
    : _text = text ?? QuranTextService.instance;

  final QuranTextService _text;
  List<SurahInfoModel>? _index;
  final Map<String, Map<int, String>> _translatedNames = {};
  final Map<int, ChapterModel> _chapters = {};
  final Map<String, List<SearchEntry>> _searchIndex = {};

  Future<List<SurahInfoModel>> loadIndex() async {
    if (_index != null) return _index!;
    final raw = await rootBundle.loadString(AssetPaths.surahIndex);
    final list = jsonDecode(raw) as List<dynamic>;
    _index = list
        .map((e) => SurahInfoModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _index!;
  }

  /// Surah meanings ("The Opener", "کھولنے والی") for the language of
  /// [lang] (a Tanzil id or a language code). Empty map when not bundled.
  Future<Map<int, String>> loadTranslatedNames(String lang) async {
    final code = lang.split('.').first;
    if (_translatedNames.containsKey(code)) return _translatedNames[code]!;
    try {
      final raw = await rootBundle.loadString(AssetPaths.translatedIndex(code));
      final list = jsonDecode(raw) as List<dynamic>;
      _translatedNames[code] = <int, String>{
        for (final e in list.cast<Map<String, dynamic>>())
          if (e['translation'] != null)
            e['id'] as int: e['translation'] as String,
      };
    } catch (_) {
      _translatedNames[code] = const {};
    }
    return _translatedNames[code]!;
  }

  /// Arabic + transliteration of one surah.
  Future<ChapterModel> loadChapter(int surahId) async {
    final cached = _chapters[surahId];
    if (cached != null) return cached;
    final index = await loadIndex();
    final arabic = (await _text.arabic())[surahId - 1];
    final translit = (await _text.transliteration())[surahId - 1];
    final model = ChapterModel(
      info: index[surahId - 1],
      verses: [
        for (var i = 0; i < arabic.length; i++)
          VerseModel(
            id: i + 1,
            text: arabic[i],
            transliteration: i < translit.length ? translit[i] : null,
          ),
      ],
    );
    _chapters[surahId] = model;
    return model;
  }

  /// verseId -> translation text for a Tanzil id (or a bare language code
  /// from an older version). Never generated text.
  Future<Map<int, String>> loadTranslation(String lang, int surahId) async {
    final id = QuranTranslations.resolve(lang).id;
    try {
      final all = await _text.translation(id);
      final s = all[surahId - 1];
      return {
        for (var i = 0; i < s.length; i++)
          if (s[i].isNotEmpty) i + 1: s[i],
      };
    } catch (_) {
      return const {};
    }
  }

  /// Builds (once per translation) a flat search index of all 6236 ayahs.
  Future<List<SearchEntry>> loadSearchIndex(String lang) async {
    final id = QuranTranslations.resolve(lang).id;
    final cached = _searchIndex[id];
    if (cached != null) return cached;
    final index = await loadIndex();
    final arabic = await _text.arabic();
    final translit = await _text.transliteration();
    final tr = await _text.translation(id);
    final entries = <SearchEntry>[];
    for (final s in index) {
      final ar = arabic[s.id - 1];
      for (var i = 0; i < ar.length; i++) {
        entries.add(
          SearchEntry(
            surahId: s.id,
            ayahId: i + 1,
            arabicKey: ArabicUtils.searchKey(ar[i]),
            translation: (i < tr[s.id - 1].length ? tr[s.id - 1][i] : '')
                .toLowerCase(),
            transliteration:
                (i < translit[s.id - 1].length ? translit[s.id - 1][i] : '')
                    .toLowerCase(),
          ),
        );
      }
    }
    _text.trimTranslations([id]);
    _searchIndex
      ..clear()
      ..[id] = entries;
    return entries;
  }
}

/// Normalised copy of an ayah used only for matching.
class SearchEntry {
  const SearchEntry({
    required this.surahId,
    required this.ayahId,
    required this.arabicKey,
    required this.translation,
    required this.transliteration,
  });

  final int surahId;
  final int ayahId;
  final String arabicKey;
  final String translation;
  final String transliteration;
}
