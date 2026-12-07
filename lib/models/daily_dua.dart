/// A subsection within a DailyDuaItem (for duas that have multiple parts).
class DailyDuaSubsection {
  final String? subtitleUrdu;
  final String? subtitle;
  final String? arabicText;
  final String? urduTranslation;
  final String? englishTranslation;

  DailyDuaSubsection({
    this.subtitleUrdu,
    this.subtitle,
    this.arabicText,
    this.urduTranslation,
    this.englishTranslation,
  });

  factory DailyDuaSubsection.fromJson(Map<String, dynamic> json) {
    return DailyDuaSubsection(
      subtitleUrdu: json['subtitle_urdu'],
      subtitle: json['subtitle'],
      arabicText: json['arabic_text'],
      urduTranslation: json['urdu_translation'],
      englishTranslation: json['english_translation'],
    );
  }
}

class DailyDuaItem {
  final String number;
  final String titleUrdu;
  final String title;

  // Primary arabic text
  final String? arabicText;
  // Some duas have arabic_text_1 and arabic_text_2
  final String? arabicText1;
  final String? arabicText2;

  final String? urduTranslation;
  final String? urduTranslation1;
  final String? urduTranslation2;
  final String? englishTranslation;
  final String? englishTranslation1;
  final String? englishTranslation2;

  final String? importanceUrdu;
  final String? importanceEnglish;
  final String? instructions;
  final String? instructionsUrdu;
  final String? instructionsEnglish;
  final String? sourceUrdu;
  final String? sourceEnglish;

  final List<String> benefitsUrdu;
  final List<String> benefitsEnglish;
  final List<DailyDuaSubsection> subsections;

  DailyDuaItem({
    required this.number,
    required this.titleUrdu,
    required this.title,
    this.arabicText,
    this.arabicText1,
    this.arabicText2,
    this.urduTranslation,
    this.urduTranslation1,
    this.urduTranslation2,
    this.englishTranslation,
    this.englishTranslation1,
    this.englishTranslation2,
    this.importanceUrdu,
    this.importanceEnglish,
    this.instructions,
    this.instructionsUrdu,
    this.instructionsEnglish,
    this.sourceUrdu,
    this.sourceEnglish,
    this.benefitsUrdu = const [],
    this.benefitsEnglish = const [],
    this.subsections = const [],
  });

  /// Returns true if this dua has any arabic content to display.
  bool get hasArabic =>
      (arabicText?.isNotEmpty ?? false) ||
      (arabicText1?.isNotEmpty ?? false) ||
      subsections.any((s) => s.arabicText?.isNotEmpty ?? false);

  /// Gets effective instructions based on availability.
  String? get effectiveInstructionsUrdu => instructionsUrdu ?? instructions;
  String? get effectiveInstructionsEnglish => instructionsEnglish ?? instructions;

  String get effectiveTitleUrdu =>
      titleUrdu.trim().isNotEmpty ? titleUrdu : title;

  static List<String> _parseList(dynamic val) {
    if (val == null) return [];
    if (val is List) return val.map((e) => e.toString()).toList();
    return [];
  }

  factory DailyDuaItem.fromJson(Map<String, dynamic> json) {
    final subsectionsRaw = json['subsections'] as List?;
    return DailyDuaItem(
      number: json['number']?.toString() ?? '',
      titleUrdu: json['title_urdu'] ?? '',
      title: json['title'] ?? '',
      arabicText: json['arabic_text'],
      arabicText1: json['arabic_text_1'],
      arabicText2: json['arabic_text_2'],
      urduTranslation: json['urdu_translation'],
      urduTranslation1: json['urdu_translation_1'],
      urduTranslation2: json['urdu_translation_2'],
      englishTranslation: json['english_translation'],
      englishTranslation1: json['english_translation_1'],
      englishTranslation2: json['english_translation_2'],
      importanceUrdu: json['importance_urdu'],
      importanceEnglish: json['importance_english'],
      instructions: json['instructions'],
      instructionsUrdu: json['instructions_urdu'],
      instructionsEnglish: json['instructions_english'],
      sourceUrdu: json['source_urdu'],
      sourceEnglish: json['source_english'],
      benefitsUrdu: _parseList(json['benefits_urdu']),
      benefitsEnglish: _parseList(json['benefits_english']),
      subsections: subsectionsRaw != null
          ? subsectionsRaw
              .map((e) => DailyDuaSubsection.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}

class DailyDuaCollection {
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionEnglish;
  final List<DailyDuaItem> sections;
  final String? sourceUrdu;
  final String? sourceEnglish;
  final String? referenceUrdu;
  final String? referenceEnglish;

  DailyDuaCollection({
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionEnglish,
    required this.sections,
    this.sourceUrdu,
    this.sourceEnglish,
    this.referenceUrdu,
    this.referenceEnglish,
  });

  factory DailyDuaCollection.fromJson(Map<String, dynamic> json) {
    return DailyDuaCollection(
      title: json['title'] ?? '',
      titleUrdu: json['title_urdu'] ?? '',
      description: json['description'] ?? '',
      descriptionEnglish: json['description_english'] ?? '',
      sections: (json['sections'] as List? ?? [])
          .map((e) => DailyDuaItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      sourceUrdu: json['source_urdu'],
      sourceEnglish: json['source_english'],
      referenceUrdu: json['reference_urdu'],
      referenceEnglish: json['reference_english'],
    );
  }
}
