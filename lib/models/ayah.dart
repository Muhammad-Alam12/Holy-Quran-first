class AyahTranslation {
  const AyahTranslation({required this.translationId, required this.text, required this.rtl});
  final String translationId;
  final String text;
  final bool rtl;
}

class Ayah {
  final int number;
  final String text;
  final String? translation; // primary translation (null when unavailable)
  final String? transliteration;
  final List<AyahTranslation> extraTranslations;

  Ayah({
    required this.number,
    required this.text,
    this.translation,
    this.transliteration,
    this.extraTranslations = const [],
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      number: json['id'],
      text: json['text'],
      translation: json['translation'], // If available in merged data
      transliteration: json['transliteration'],
    );
  }
}
