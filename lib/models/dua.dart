class Dua {
  final String slug;
  final String title;
  /// Urdu title for menus (optional).
  final String? titleUr;
  final String? arabicTitle;
  final String? description;
  final List<String> tags;
  final List<DuaLine> lines;
  final String? reference;
  final String? authenticitySource;

  Dua({
    required this.slug,
    required this.title,
    this.titleUr,
    this.arabicTitle,
    this.description,
    required this.tags,
    required this.lines,
    this.reference,
    this.authenticitySource,
  });

  factory Dua.fromJson(Map<String, dynamic> json) {
    // Check if it's a short dua format or a long dua format
    final hasLines = json.containsKey('lines');
    final hasSections = json.containsKey('sections');
    
    List<DuaLine> parsedLines = [];
    if (hasLines) {
      parsedLines = (json['lines'] as List? ?? [])
          .map((i) => DuaLine.fromJson(i))
          .toList();
    } else if (hasSections) {
      parsedLines = (json['sections'] as List? ?? [])
          .asMap()
          .entries
          .map((entry) => DuaLine.fromJson(entry.value, index: entry.key + 1))
          .toList();
    } else {
      // It's a short dua, create a single line
      parsedLines = [
        DuaLine(
          lineNumber: 1,
          type: 'text',
          ar: json['arabic'] ?? json['ar'],
          en: json['english_translation'] ?? json['translation'] ?? json['en'],
          ur: json['urdu_translation'] ?? json['ur'],
          transliteration: json['transliteration'],
        )
      ];
    }

    // Determine tags
    List<String> tags = [];
    if (json.containsKey('tags')) {
      tags = List<String>.from(json['tags']);
    } else if (json.containsKey('category')) {
      tags = [json['category'] as String];
    }

    return Dua(
      slug: json['slug'] ?? json['id']?.toString() ?? json['title']?.toString() ?? '',
      title: json['title'] ?? json['title_en'] ?? '',
      titleUr: json['title_urdu'] ?? json['title_ur'],
      arabicTitle: json['arabicTitle'] ?? json['arabic_title'],
      description: json['description'],
      tags: tags,
      lines: parsedLines,
      reference: json['reference'],
      authenticitySource: json['authenticity_source'],
    );
  }

  /// Title shown when UI language is Urdu (prefers explicit Urdu title, then falls back).
  String localizedTitleUrdu() {
    final u = titleUr?.trim();
    if (u != null && u.isNotEmpty) return u;
    return title;
  }
}

class DuaLine {
  final int lineNumber;
  final String type;
  final String? ar;
  final String? en;
  final String? ur;
  final String? transliteration;
  final String? titleEn;
  final String? titleUr;

  DuaLine({
    required this.lineNumber,
    required this.type,
    this.ar,
    this.en,
    this.ur,
    this.transliteration,
    this.titleEn,
    this.titleUr,
  });

  factory DuaLine.fromJson(Map<String, dynamic> json, {int? index}) {
    return DuaLine(
      lineNumber: json['line_number'] ?? index ?? 0,
      type: json['type'] ?? 'text',
      ar: json['ar'] ?? json['arabic'],
      en: json['en'] ?? json['english_translation'] ?? json['translation'] ?? json['english_title'],
      ur: json['ur'] ?? json['urdu_translation'] ?? json['urdu_title'],
      transliteration: json['transliteration'],
      titleEn: json['english_title'],
      titleUr: json['urdu_title'],
    );
  }
}
