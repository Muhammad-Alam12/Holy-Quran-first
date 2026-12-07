class DaywiseDuaItem {
  final String day;
  final String dayUrdu;
  final String dayEnglish;
  final List<String> arabicTextLines;
  final List<String> urduTranslationLines;
  final List<String> englishTranslationLines;
  final String? importanceUrdu;
  final String? importanceEnglish;

  DaywiseDuaItem({
    required this.day,
    required this.dayUrdu,
    required this.dayEnglish,
    required this.arabicTextLines,
    required this.urduTranslationLines,
    required this.englishTranslationLines,
    this.importanceUrdu,
    this.importanceEnglish,
  });

  static List<String> _parseLines(dynamic val) {
    if (val == null) return [];
    if (val is List) return val.map((e) => e.toString()).toList();
    if (val is String && val.isNotEmpty) return [val];
    return [];
  }

  factory DaywiseDuaItem.fromJson(Map<String, dynamic> json) {
    return DaywiseDuaItem(
      day: json['day'] ?? '',
      dayUrdu: json['day_urdu'] ?? json['day'] ?? '',
      dayEnglish: json['day_english'] ?? json['day'] ?? '',
      arabicTextLines: _parseLines(json['arabic_text_lines']),
      urduTranslationLines: _parseLines(json['urdu_translation_lines']),
      englishTranslationLines: _parseLines(json['english_translation_lines']),
      importanceUrdu: json['importance_urdu'],
      importanceEnglish: json['importance_english'],
    );
  }
}

class DaywiseDuaCollection {
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionEnglish;
  final List<DaywiseDuaItem> sections;
  final String? source;
  final String? reference;
  final String? recommendedTime;
  final String? purpose;

  DaywiseDuaCollection({
    required this.title,
    this.titleUrdu = '',
    required this.description,
    required this.descriptionEnglish,
    required this.sections,
    this.source,
    this.reference,
    this.recommendedTime,
    this.purpose,
  });

  factory DaywiseDuaCollection.fromJson(Map<String, dynamic> json) {
    return DaywiseDuaCollection(
      title: json['title'] ?? '',
      titleUrdu: json['title_urdu'] ?? '',
      description: json['description'] ?? '',
      descriptionEnglish: json['description_english'] ?? '',
      sections: (json['sections'] as List? ?? [])
          .map((e) => DaywiseDuaItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      source: json['source'],
      reference: json['reference'],
      recommendedTime: json['recommended_time'],
      purpose: json['purpose'],
    );
  }
}
