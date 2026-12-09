/// All bundled asset paths live here so content files can be
/// swapped or extended without touching feature code.
class AssetPaths {
  AssetPaths._();

  /// v1.2.0: FIRST's audited Quran data (KFGQPC Uthmani Hafs text and the
  /// 15 Tanzil translations, gzip, lazily loaded; see QuranTextService).
  static const String quranRoot = 'assets/quran_data';

  /// Index of all 114 surahs (id, name, transliteration, type, total_verses).
  static const String surahIndex = '$quranRoot/surahs_index.json';

  /// Surah-name meanings for a language (en, ur), e.g. names/en.json.
  static String translatedIndex(String lang) => '$quranRoot/names/$lang.json';

  static const String duaRoot = 'assets/duas';

  /// Dua library index: id, name, category, lines, opening.
  static const String duaIndex = '$duaRoot/index.json';

  /// Curated collections (ordered dua ids) shown on the Duas home.
  static const String duaCollections = '$duaRoot/collections.json';

  /// One dua / ziyarat text.
  static String duaText(int id) => '$duaRoot/texts/$id.json';

  static const String dataRoot = 'assets/data';
  static const String masumeen = '$dataRoot/masumeen.json';
  static const String shiaEvents = '$dataRoot/shia_events.json';
}
