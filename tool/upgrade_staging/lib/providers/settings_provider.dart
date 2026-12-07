import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/hijri_date.dart';
import '../data/quran_translations.dart';

class SettingsProvider with ChangeNotifier {
  bool _showTranslation = true;
  bool _showTransliteration = true;
  String _language = 'ur';

  double _arabicFontSize = 32.0;
  double _translationFontSize = 18.0;

  String _arabicFont = 'Amiri';
  String _translationFont = 'Gentium Plus';

  bool _isAzanEnabled = true;
  bool _isEventNotificationEnabled = true;
  int _hijriAdjustment = 0;
  int? _lastApiSyncDay;

  // v1.1.0: app UI language ('' = follow the device), Qur'an translation(s).
  static const supportedUiLanguages = ['en', 'ur', 'ar', 'fa', 'hi', 'bn', 'id', 'tr', 'fr', 'ml'];
  String _appLocale = '';
  String? _quranTranslationId;
  List<String> _extraTranslationIds = [];
  bool _loaded = false;

  bool get showTranslation => _showTranslation;
  bool get showTransliteration => _showTransliteration;
  String get language => _language;
  double get arabicFontSize => _arabicFontSize;
  double get translationFontSize => _translationFontSize;
  String get arabicFont => _arabicFont;
  String get translationFont => _translationFont;
  bool get isAzanEnabled => _isAzanEnabled;
  bool get isEventNotificationEnabled => _isEventNotificationEnabled;
  int get hijriAdjustment => _hijriAdjustment;
  bool get isLoaded => _loaded;

  /// Saved UI language code, or '' to follow the device language.
  String get appLocale => _appLocale;

  /// Locale for MaterialApp; null = follow device (English fallback).
  Locale? get uiLocale => _appLocale.isEmpty ? null : Locale(_appLocale);

  /// Primary Qur'an translation (Tanzil id). Derived from the v1.0.x
  /// `language` value when the user never chose one explicitly.
  QuranTranslationInfo get quranTranslation => QuranTranslations.resolve(_quranTranslationId ?? _language);
  List<String> get extraTranslationIds => List.unmodifiable(_extraTranslationIds);

  final List<String> arabicFonts = [
    'Amiri',
    'Lateef',
    'Scheherazade New',
    'Cairo',
    'Reem Kufi'
  ];

  final List<String> translationFonts = [
    'Gentium Plus',
    'Lato',
    'Roboto',
    'Lora'
  ];

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _showTranslation = prefs.getBool('showTranslation') ?? true;
    _showTransliteration = prefs.getBool('showTransliteration') ?? true;
    _language = prefs.getString('language') ?? 'ur'; // Default to Urdu
    _arabicFontSize = prefs.getDouble('arabicFontSize') ?? 32.0;
    _translationFontSize = prefs.getDouble('translationFontSize') ?? 18.0;
    _arabicFont = prefs.getString('arabicFont') ?? 'Amiri';
    _translationFont = prefs.getString('translationFont') ?? 'Gentium Plus';
    _isAzanEnabled = prefs.getBool('isAzanEnabled') ?? true;
    _isEventNotificationEnabled = prefs.getBool('isEventNotificationEnabled') ?? true;
    _hijriAdjustment = prefs.getInt('hijriAdjustment') ?? 0;
    _appLocale = prefs.getString('app_locale') ?? '';
    if (_appLocale.isNotEmpty && !supportedUiLanguages.contains(_appLocale)) _appLocale = '';
    _quranTranslationId = prefs.getString('quran_translation_id');
    _extraTranslationIds = prefs.getStringList('quran_extra_translations') ?? [];
    _loaded = true;
    notifyListeners();
  }

  Future<void> toggleTranslation(bool value) async {
    _showTranslation = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showTranslation', value);
    notifyListeners();
  }

  Future<void> toggleTransliteration(bool value) async {
    _showTransliteration = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showTransliteration', value);
    notifyListeners();
  }

  /// Content language toggle used by the Dua screens (ur/en) and the v1.0.x
  /// translation dropdown. Keeps the Qur'an translation in the same language.
  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    if (quranTranslation.languageCode != lang) {
      _quranTranslationId = QuranTranslations.resolve(lang).id;
      await prefs.setString('quran_translation_id', _quranTranslationId!);
    }
    notifyListeners();
  }

  Future<void> setQuranTranslation(String id) async {
    final info = QuranTranslations.resolve(id);
    _quranTranslationId = info.id;
    _language = info.languageCode;
    _extraTranslationIds.remove(info.id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_translation_id', info.id);
    await prefs.setString('language', _language);
    await prefs.setStringList('quran_extra_translations', _extraTranslationIds);
    notifyListeners();
  }

  Future<void> toggleExtraTranslation(String id) async {
    if (_extraTranslationIds.contains(id)) {
      _extraTranslationIds.remove(id);
    } else if (id != quranTranslation.id) {
      _extraTranslationIds.add(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('quran_extra_translations', _extraTranslationIds);
    notifyListeners();
  }

  /// '' = follow device language.
  Future<void> setAppLocale(String code) async {
    _appLocale = supportedUiLanguages.contains(code) ? code : '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_locale', _appLocale);
    notifyListeners();
  }

  Future<void> setArabicFont(String font) async {
    _arabicFont = font;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('arabicFont', font);
    notifyListeners();
  }

  Future<void> setTranslationFont(String font) async {
    _translationFont = font;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('translationFont', font);
    notifyListeners();
  }

  Future<void> updateFontSize(double delta) async {
    double newArabic = (_arabicFontSize + delta).clamp(20.0, 60.0);
    double newTranslation = (_translationFontSize + (delta * 0.5)).clamp(12.0, 30.0); // Scale translation less aggressively

    _arabicFontSize = newArabic;
    _translationFontSize = newTranslation;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('arabicFontSize', _arabicFontSize);
    await prefs.setDouble('translationFontSize', _translationFontSize);
    notifyListeners();
  }

  Future<void> toggleAzan(bool value) async {
    _isAzanEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAzanEnabled', value);
    notifyListeners();
  }

  Future<void> toggleEventNotifications(bool value) async {
    _isEventNotificationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isEventNotificationEnabled', value);
    notifyListeners();
  }
  Future<void> setHijriAdjustmentByCountry(String countryCode) async {
    int newAdjustment = 0;
    final code = countryCode.toUpperCase();
    
    // South Asian countries usually 1 day behind Arab world
    const southAsia = ['PK', 'IN', 'BD', 'AF', 'NP', 'LK'];
    if (southAsia.contains(code)) {
      newAdjustment = -1;
    } else {
      newAdjustment = 0; // Default for other regions
    }

    if (newAdjustment != _hijriAdjustment) {
      _hijriAdjustment = newAdjustment;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('hijriAdjustment', _hijriAdjustment);
      notifyListeners();
    }
  }

  Future<void> syncHijriAdjustmentWithApi(double lat, double lng) async {
    final today = DateTime.now().day;
    if (_lastApiSyncDay == today) return; // Only sync once per day

    try {
      final dateStr = "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}";
      // Use Aladhan API to get the current Hijri date for these coordinates
      // Method 3 = Karachi (standard for Pakistan/South Asia)
      final url = 'https://api.aladhan.com/v1/timings/$dateStr?latitude=$lat&longitude=$lng&method=3';
      
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final apiDay = int.parse(data['data']['date']['hijri']['day']);
        
        // Calculate what our local math (offset 0) gives
        final localBase = HijriDate.fromGregorian(DateTime.now(), 0);
        
        int newAdj = apiDay - localBase.day;
        
        // Handle month boundaries (e.g., API says 1st of new month, local says 30th of old)
        if (newAdj > 14) newAdj -= 30;
        if (newAdj < -14) newAdj += 30;

        if (newAdj != _hijriAdjustment) {
          _hijriAdjustment = newAdj;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('hijriAdjustment', _hijriAdjustment);
          notifyListeners();
        }
        _lastApiSyncDay = today;
      }
    } catch (e) {
      debugPrint("Hijri API Sync failed: $e");
    }
  }

  HijriDate getHijriDate(DateTime date) {
    return HijriDate.fromGregorian(date, _hijriAdjustment);
  }
}
