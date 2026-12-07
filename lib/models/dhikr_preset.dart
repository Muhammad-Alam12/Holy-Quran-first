import 'package:quran_app/l10n/app_localizations.dart';

/// One dhikr phrase for the Tasbih "Dhikr" tab.
///
/// Built-in phrases and default counts are taken from the reference app's
/// Tasbeeh presets (Salawat, Istighfar, Tahlil, Hawqala, Subhan Allah wa
/// bihamdihi, al-'Afw, Faraj). Meanings are localized via ARB keys.
class DhikrPreset {
  const DhikrPreset({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.defaultTarget,
    this.meaningKey,
    this.custom = false,
  });

  final String id;
  final String arabic;
  final String transliteration;

  /// 0 = no limit.
  final int defaultTarget;
  final String? meaningKey;
  final bool custom;

  String meaning(AppLocalizations l) {
    switch (meaningKey) {
      case 'salawat': return l.meaningSalawat;
      case 'istighfar': return l.meaningIstighfar;
      case 'tahlil': return l.meaningTahlil;
      case 'hawqala': return l.meaningHawqala;
      case 'tasbih': return l.meaningSubhanAllahWaBihamdihi;
      case 'afw': return l.meaningAfw;
      case 'faraj': return l.meaningFaraj;
      case 'dhikrullah': return l.meaningDhikrullah;
    }
    return '';
  }

  Map<String, dynamic> toJson() => {'id': id, 'a': arabic, 't': transliteration, 'n': defaultTarget};

  factory DhikrPreset.fromJson(Map<String, dynamic> j) => DhikrPreset(
        id: j['id'] as String,
        arabic: j['a'] as String? ?? '',
        transliteration: j['t'] as String? ?? '',
        defaultTarget: j['n'] as int? ?? 0,
        custom: true,
      );

  /// Free count – the original v1.0.4 "Dhikrullah · No limit" counter.
  static const free = DhikrPreset(
      id: 'free', arabic: 'ذِكْرُ اللَّهِ', transliteration: 'Dhikrullah', defaultTarget: 0, meaningKey: 'dhikrullah');

  static const builtIn = <DhikrPreset>[
    free,
    DhikrPreset(id: 'salawat', arabic: 'اللّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَآلِ مُحَمَّدٍ', transliteration: "Allahumma salli 'ala Muhammadin wa ali Muhammad", defaultTarget: 100, meaningKey: 'salawat'),
    DhikrPreset(id: 'istighfar', arabic: 'أَسْتَغْفِرُ اللّٰهَ رَبِّي وَأَتُوبُ إِلَيْهِ', transliteration: 'Astaghfirullaha rabbi wa atubu ilayh', defaultTarget: 70, meaningKey: 'istighfar'),
    DhikrPreset(id: 'tahlil', arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ', transliteration: 'La ilaha illallah', defaultTarget: 100, meaningKey: 'tahlil'),
    DhikrPreset(id: 'hawqala', arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ', transliteration: 'La hawla wa la quwwata illa billah', defaultTarget: 100, meaningKey: 'hawqala'),
    DhikrPreset(id: 'tasbih', arabic: 'سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ', transliteration: 'Subhan Allahi wa bihamdihi', defaultTarget: 100, meaningKey: 'tasbih'),
    DhikrPreset(id: 'afw', arabic: 'الْعَفْوَ', transliteration: "Al-'Afw", defaultTarget: 300, meaningKey: 'afw'),
    DhikrPreset(id: 'faraj', arabic: 'اللّٰهُمَّ عَجِّلْ لِوَلِيِّكَ الْفَرَجَ', transliteration: "Allahumma 'ajjil li-waliyyika al-faraj", defaultTarget: 100, meaningKey: 'faraj'),
  ];

  /// Targets offered in the target row (0 = no limit).
  static const targets = [33, 34, 100, 1000, 0];
}
