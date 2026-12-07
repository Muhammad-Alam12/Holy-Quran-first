import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quran_app/models/daily_dua.dart';
import 'package:quran_app/models/daywise_dua.dart';
import 'package:quran_app/models/taqeebat.dart';

/// A generic "other dua" loaded from dua2 folder (excluding daily_dua_short101.json and daywise_dua.json)
class OtherDua2Section {
  final String sectionNumber;
  final String sectionTitle;
  final String? sectionTitleUr;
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
  final String? backgroundUrdu;
  final String? backgroundEnglish;

  OtherDua2Section({
    required this.sectionNumber,
    required this.sectionTitle,
    this.sectionTitleUr,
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
    this.backgroundUrdu,
    this.backgroundEnglish,
  });

  static List<String> _lines(dynamic v) {
    if (v == null) return [];
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String && v.isNotEmpty) return [v];
    return [];
  }

  List<String> get effectiveArabicLines =>
      arabicTextLines.isNotEmpty ? arabicTextLines : (arabicText != null ? [arabicText!] : []);
  List<String> get effectiveUrduLines =>
      urduTranslationLines.isNotEmpty ? urduTranslationLines : (urduTranslation != null ? [urduTranslation!] : []);
  List<String> get effectiveEnglishLines =>
      englishTranslationLines.isNotEmpty ? englishTranslationLines : (englishTranslation != null ? [englishTranslation!] : []);

  factory OtherDua2Section.fromJson(Map<String, dynamic> json, int fallbackIndex) {
    return OtherDua2Section(
      sectionNumber: json['section_number']?.toString() ?? fallbackIndex.toString(),
      sectionTitle: json['section_title'] ?? json['title'] ?? '',
      sectionTitleUr: json['section_title_urdu'] ?? json['section_title_ur'],
      arabicText: json['arabic_text'] ?? json['ar'],
      arabicTextLines: _lines(json['arabic_text_lines'] ?? json['arabic_lines']),
      urduTranslation: json['urdu_translation'] ?? json['ur'],
      urduTranslationLines: _lines(json['urdu_translation_lines'] ?? json['urdu_lines']),
      englishTranslation: json['english_translation'] ?? json['en'],
      englishTranslationLines: _lines(json['english_translation_lines'] ?? json['english_lines']),
      importanceUrdu: json['importance_urdu'],
      importanceEnglish: json['importance_english'],
      source: json['source'],
      sourceUrdu: json['source_urdu'],
      sourceEnglish: json['source_english'],
      instructions: json['instructions'],
      backgroundUrdu: json['background_urdu'],
      backgroundEnglish: json['background_english'],
    );
  }
}

class OtherDua2Collection {
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionEnglish;
  final String assetKey;
  final List<OtherDua2Section> sections;
  final String? source;
  final String? reference;
  final String? backgroundUrdu;
  final String? backgroundEnglish;

  OtherDua2Collection({
    required this.title,
    this.titleUrdu = '',
    required this.description,
    required this.descriptionEnglish,
    required this.assetKey,
    required this.sections,
    this.source,
    this.reference,
    this.backgroundUrdu,
    this.backgroundEnglish,
  });

  factory OtherDua2Collection.fromJson(Map<String, dynamic> json, String assetKey) {
    final rawSections = json['sections'] as List? ?? [];
    return OtherDua2Collection(
      title: json['title'] ?? assetKey,
      titleUrdu: json['title_urdu'] ?? '',
      description: json['description'] ?? '',
      descriptionEnglish: json['description_english'] ?? '',
      assetKey: assetKey,
      sections: rawSections
          .asMap()
          .entries
          .map((e) => OtherDua2Section.fromJson(e.value as Map<String, dynamic>, e.key + 1))
          .toList(),
      source: json['source'],
      reference: json['reference'],
      backgroundUrdu: json['background_urdu'],
      backgroundEnglish: json['background_english'],
    );
  }
}

class Dua2Provider with ChangeNotifier {
  DailyDuaCollection? _dailyDuas;
  DaywiseDuaCollection? _daywiseDuas;
  List<TaqeebatCollection> _taqeebatList = [];
  List<OtherDua2Collection> _otherDuas = [];
  bool _isLoading = false;
  String? _error;

  DailyDuaCollection? get dailyDuas => _dailyDuas;
  DaywiseDuaCollection? get daywiseDuas => _daywiseDuas;
  List<TaqeebatCollection> get taqeebatList => _taqeebatList;
  List<OtherDua2Collection> get otherDuas => _otherDuas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  static const Map<String, String> _taqeebatFiles = {
    'assets/taqeebat/fajar_taqeebat.json': 'Fajr',
    'assets/taqeebat/dhur_taqeebar.json': 'Dhuhr/Asr',
    'assets/taqeebat/asha_taqeebat.json': 'Asr',
    'assets/taqeebat/magrib_taqeebat.json': 'Maghrib',
    'assets/taqeebat/isha_taqeebat.json': 'Isha',
  };

  static const List<String> _otherDua2Files = [
    'assets/dua2/Ahad.json',
    'assets/dua2/Allahumma Kun li-waliyyik.json',
    'assets/dua2/dua_daith_kisa.json',
    'assets/dua2/dua_faraz.json',
    'assets/dua2/dua_jawshan.json',
    'assets/dua2/dua_kumayl.json',
    'assets/dua2/dua_marifat_imam_mehdi.json',
    'assets/dua2/dua_nudba.json',
    'assets/dua2/dua_tawassul.json',
  ];

  Future<void> loadAll() async {
    if (_dailyDuas != null) return; // Already loaded
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        _loadDailyDuas(),
        _loadDaywiseDuas(),
        _loadTaqeebat(),
        _loadOtherDua2(),
      ]);
      _error = null;
    } catch (e) {
      _error = e.toString();
      debugPrint('Dua2Provider error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadDailyDuas() async {
    try {
      final raw = await rootBundle.loadString('assets/dailydua/daily_dua_short101.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _dailyDuas = DailyDuaCollection.fromJson(json);
    } catch (e) {
      debugPrint('Error loading daily_dua_short101: $e');
    }
  }

  Future<void> _loadDaywiseDuas() async {
    try {
      final raw = await rootBundle.loadString('assets/dua2/daywise_dua.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _daywiseDuas = DaywiseDuaCollection.fromJson(json);
    } catch (e) {
      debugPrint('Error loading daywise_dua: $e');
    }
  }

  Future<void> _loadTaqeebat() async {
    final List<TaqeebatCollection> result = [];
    for (final entry in _taqeebatFiles.entries) {
      try {
        final raw = await rootBundle.loadString(entry.key);
        final json = jsonDecode(raw) as Map<String, dynamic>;
        result.add(TaqeebatCollection.fromJson(json, entry.value, entry.key));
      } catch (e) {
        debugPrint('Error loading taqeebat ${entry.key}: $e');
      }
    }
    _taqeebatList = result;
  }

  Future<void> _loadOtherDua2() async {
    final List<OtherDua2Collection> result = [];
    for (final path in _otherDua2Files) {
      try {
        final raw = await rootBundle.loadString(path);
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          result.add(OtherDua2Collection.fromJson(decoded, path));
        }
      } catch (e) {
        debugPrint('Error loading $path: $e');
      }
    }
    _otherDuas = result;
  }
}
