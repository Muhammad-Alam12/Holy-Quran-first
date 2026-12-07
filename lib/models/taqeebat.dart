class TaqeebatSection {
  final String sectionNumber;
  final String sectionTitle;
  final String? sectionTitleUrdu;
  // Either single string or list — both are supported
  final String? arabicText;
  final List<String> arabicTextLines;
  final String? urduTranslation;
  final List<String> urduTranslationLines;
  final String? englishTranslation;
  final List<String> englishTranslationLines;
  final String? importanceUrdu;
  final String? importanceEnglish;
  final String? source;
  final String? sourceUrdu;
  final String? sourceEnglish;
  final String? instructions;
  final String? instructionsUrdu;
  final String? instructionsEnglish;

  TaqeebatSection({
    required this.sectionNumber,
    required this.sectionTitle,
    this.sectionTitleUrdu,
    this.arabicText,
    required this.arabicTextLines,
    this.urduTranslation,
    required this.urduTranslationLines,
    this.englishTranslation,
    required this.englishTranslationLines,
    this.importanceUrdu,
    this.importanceEnglish,
    this.source,
    this.sourceUrdu,
    this.sourceEnglish,
    this.instructions,
    this.instructionsUrdu,
    this.instructionsEnglish,
  });

  /// Returns arabic lines regardless of whether stored as list or string.
  List<String> get effectiveArabicLines =>
      arabicTextLines.isNotEmpty
          ? arabicTextLines
          : (arabicText != null && arabicText!.isNotEmpty ? [arabicText!] : []);

  List<String> get effectiveUrduLines =>
      urduTranslationLines.isNotEmpty
          ? urduTranslationLines
          : (urduTranslation != null && urduTranslation!.isNotEmpty
              ? [urduTranslation!]
              : []);

  List<String> get effectiveEnglishLines =>
      englishTranslationLines.isNotEmpty
          ? englishTranslationLines
          : (englishTranslation != null && englishTranslation!.isNotEmpty
              ? [englishTranslation!]
              : []);

  static List<String> _parseLines(dynamic val) {
    if (val == null) return [];
    if (val is List) return val.map((e) => e.toString()).toList();
    if (val is String && val.isNotEmpty) return [val];
    return [];
  }

  factory TaqeebatSection.fromJson(Map<String, dynamic> json) {
    return TaqeebatSection(
      sectionNumber: json['section_number']?.toString() ?? '',
      sectionTitle: json['section_title'] ?? '',
      sectionTitleUrdu: json['section_title_urdu'],
      arabicText: json['arabic_text'],
      arabicTextLines: _parseLines(json['arabic_text_lines']),
      urduTranslation: json['urdu_translation'],
      urduTranslationLines: _parseLines(json['urdu_translation_lines']),
      englishTranslation: json['english_translation'],
      englishTranslationLines: _parseLines(json['english_translation_lines']),
      importanceUrdu: json['importance_urdu'],
      importanceEnglish: json['importance_english'],
      source: json['source'],
      sourceUrdu: json['source_urdu'],
      sourceEnglish: json['source_english'],
      instructions: json['instructions'],
      instructionsUrdu: json['instructions_urdu'],
      instructionsEnglish: json['instructions_english'],
    );
  }
}

class TaqeebatCollection {
  final String title;
  final String description;
  final String prayerName; // e.g., "Fajr"
  final String prayerKey;  // asset filename key
  final List<TaqeebatSection> sections;

  TaqeebatCollection({
    required this.title,
    required this.description,
    required this.prayerName,
    required this.prayerKey,
    required this.sections,
  });

  factory TaqeebatCollection.fromJson(
      Map<String, dynamic> json, String prayerName, String prayerKey) {
    return TaqeebatCollection(
      title: json['title'] ?? prayerName,
      description: json['description'] ?? '',
      prayerName: prayerName,
      prayerKey: prayerKey,
      sections: (json['sections'] as List? ?? [])
          .map((e) => TaqeebatSection.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
