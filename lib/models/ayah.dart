class Ayah {
  final int number;
  final String text;
  final String? translation; // Nullable for now

  Ayah({
    required this.number,
    required this.text,
    this.translation,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      number: json['id'],
      text: json['text'],
      translation: json['translation'], // If available in merged data
    );
  }
}
