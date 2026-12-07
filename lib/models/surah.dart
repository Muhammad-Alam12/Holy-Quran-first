class Surah {
  final int id;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String revelationType;

  Surah({
    required this.id,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'],
      name: json['name'], // Arabic Name
      englishName: json['transliteration'], // Using Transliteration as English Name
      englishNameTranslation: json['transliteration'], // For now same as transliteration
      numberOfAyahs: json['total_verses'],
      revelationType: json['type'],
    );
  }
}
