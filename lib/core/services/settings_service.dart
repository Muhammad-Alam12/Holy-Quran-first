import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/quran_languages.dart';
import '../constants/storage_keys.dart';
import '../i18n/app_locales.dart';
import '../utils/hijri_region.dart';

/// Simple, reactive user settings backed by SharedPreferences.
class SettingsService extends GetxService {
  late final SharedPreferences _prefs;

  static const double minArabicSize = 20;
  static const double maxArabicSize = 44;
  static const double minTranslationSize = 12;
  static const double maxTranslationSize = 26;
  static const double minUrduSize = 12;
  static const double maxUrduSize = 28;
  static const double defaultArabicSize = 28;
  static const double defaultTranslationSize = 16;
  static const double defaultUrduSize = 16;

  /// Font family keys (see AppFontChoices): pubspec family names.
  static const String defaultUrduFont = 'NotoNastaliqUrdu';
  static const String defaultEnglishFont = 'Roboto';
  static const String defaultQuranFont = 'KFGQPCHafsUthmanicScript';

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  /// Quranic Arabic (and dua Arabic) size.
  final RxDouble arabicFontSize = defaultArabicSize.obs;

  /// English text size (translations, English reading text).
  final RxDouble translationFontSize = defaultTranslationSize.obs;

  /// Urdu reading text size (translations, duas, biographies).
  final RxDouble urduFontSize = defaultUrduSize.obs;

  final RxString urduFont = defaultUrduFont.obs;
  final RxString englishFont = defaultEnglishFont.obs;
  final RxString quranFont = defaultQuranFont.obs;
  final RxString translationLang = QuranLanguages.primaryCode.obs;
  final RxBool showTranslation = true.obs;
  final RxBool showTransliteration = false.obs;

  /// Dua translation shown under the Arabic: 'en', 'ur' or 'both'.
  final RxString duaTranslation = 'both'.obs;

  /// Show the Arabic text of duas and library texts.
  final RxBool showArabic = true.obs;

  /// App interface language: one of AppLocales.languages (11 codes).
  final RxString language = 'en'.obs;

  /// Days added to the calculated Hijri date (-2..+2) for local moon
  /// sighting: the value every screen, the calendar and the notifications
  /// use. v1.5.1: the automatic regional value ([hijriAuto], see
  /// HijriRegion) or the user's own manual value ([hijriManual]).
  final RxInt hijriAdjustment = 0.obs;

  /// v1.5.1: follow the region's moon sighting automatically (default for
  /// anyone who never chose a manual adjustment).
  final RxBool hijriAuto = true.obs;

  /// The manual adjustment (kept under SECOND's key 'hijri_adjustment').
  final RxInt hijriManual = 0.obs;

  /// The region the automatic value was chosen for (ISO code, '' unknown).
  final RxString hijriRegion = ''.obs;

  /// Optional offsets from FIRST's Realtime Database config (cached).
  Map<String, int>? _hijriRemote;
  Map<String, int>? get hijriRemote => _hijriRemote;

  /// Test hooks: the phone's time-zone offset and region.
  @visibleForTesting
  static Duration Function() tzOffsetOf = () => DateTime.now().timeZoneOffset;
  @visibleForTesting
  static String? Function() localeCountryOf = () =>
      PlatformDispatcher.instance.locale.countryCode;

  Future<SettingsService> init() async {
    _prefs = await SharedPreferences.getInstance();
    themeMode.value =
        ThemeMode.values[_prefs.getInt(StorageKeys.themeMode) ?? 0];
    arabicFontSize.value =
        _prefs.getDouble(StorageKeys.arabicFontSize) ?? defaultArabicSize;
    translationFontSize.value =
        _prefs.getDouble(StorageKeys.translationFontSize) ??
        defaultTranslationSize;
    urduFontSize.value =
        _prefs.getDouble(StorageKeys.urduFontSize) ?? defaultUrduSize;
    urduFont.value = _prefs.getString(StorageKeys.urduFont) ?? defaultUrduFont;
    englishFont.value =
        _prefs.getString(StorageKeys.englishFont) ?? defaultEnglishFont;
    quranFont.value =
        _prefs.getString(StorageKeys.quranFont) ?? defaultQuranFont;
    translationLang.value =
        _prefs.getString(StorageKeys.translationLang) ??
        QuranLanguages.primaryCode;
    showTranslation.value = _prefs.getBool(StorageKeys.showTranslation) ?? true;
    showTransliteration.value =
        _prefs.getBool(StorageKeys.showTransliteration) ?? false;
    _loadHijri();
    final savedLang = _prefs.getString(StorageKeys.language);
    // No saved choice: follow the phone's language when it is one of the
    // 11 (as FIRST did), otherwise English.
    final device = PlatformDispatcher.instance.locale.languageCode;
    language.value = AppLocales.isSupported(savedLang)
        ? savedLang!
        : AppLocales.isSupported(device)
        ? device
        : 'en';
    // Without a saved choice the translations follow the UI language.
    duaTranslation.value =
        _prefs.getString(StorageKeys.duaTranslation) ??
        (language.value == 'ur' ? 'ur' : 'both');
    if (_prefs.getString(StorageKeys.translationLang) == null) {
      translationLang.value =
          QuranLanguages.defaultFor(language.value) ??
          QuranLanguages.primaryCode;
    }
    showArabic.value = _prefs.getBool(StorageKeys.showArabic) ?? true;
    return this;
  }

  SharedPreferences get prefs => _prefs;

  bool get isUrdu => language.value == 'ur';

  /// Urdu, Arabic or Persian interface (right-to-left).
  bool get isRtl => AppLocales.rtlCodes.contains(language.value);

  Locale get locale => AppLocales.byCode(language.value).locale;

  /// Switches the interface language at once (no restart) and saves it.
  /// The Quran translation follows the new language when one is bundled
  /// for it (FIRST's 15 Tanzil translations); dua translations show Urdu
  /// with the Urdu UI and English + Urdu otherwise. Bookmarks, reading
  /// progress, favourites and other settings are untouched.
  Future<void> setLanguage(String code) async {
    final next = AppLocales.isSupported(code) ? code : 'en';
    if (next != language.value) {
      if (next == 'ur') {
        if (duaTranslation.value != 'ur') await setDuaTranslation('ur');
        await setShowTranslation(true);
      } else if (duaTranslation.value == 'ur') {
        await setDuaTranslation('both');
      }
      final tr = QuranLanguages.defaultFor(next);
      final current = QuranLanguages.byCode(translationLang.value);
      if (tr != null && current.languageCode != next) {
        await setTranslationLang(tr);
      }
    }
    language.value = next;
    await _prefs.setString(StorageKeys.language, language.value);
    await Get.updateLocale(locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    await _prefs.setInt(StorageKeys.themeMode, mode.index);
  }

  Future<void> setArabicFontSize(double size) async {
    arabicFontSize.value = size.clamp(minArabicSize, maxArabicSize);
    await _prefs.setDouble(StorageKeys.arabicFontSize, arabicFontSize.value);
  }

  Future<void> setTranslationFontSize(double size) async {
    translationFontSize.value = size.clamp(
      minTranslationSize,
      maxTranslationSize,
    );
    await _prefs.setDouble(
      StorageKeys.translationFontSize,
      translationFontSize.value,
    );
  }

  Future<void> setUrduFontSize(double size) async {
    urduFontSize.value = size.clamp(minUrduSize, maxUrduSize);
    await _prefs.setDouble(StorageKeys.urduFontSize, urduFontSize.value);
  }

  /// Urdu reading font; never touches the Quran or English font.
  Future<void> setUrduFont(String key) async {
    urduFont.value = key;
    await _prefs.setString(StorageKeys.urduFont, key);
  }

  /// English font; never touches the Quran or Urdu font.
  Future<void> setEnglishFont(String key) async {
    englishFont.value = key;
    await _prefs.setString(StorageKeys.englishFont, key);
  }

  /// Quranic Arabic font; never touches the Urdu or English font.
  Future<void> setQuranFont(String key) async {
    quranFont.value = key;
    await _prefs.setString(StorageKeys.quranFont, key);
  }

  /// Back to the bundled default fonts and sizes.
  Future<void> resetTypography() async {
    await setUrduFont(defaultUrduFont);
    await setEnglishFont(defaultEnglishFont);
    await setQuranFont(defaultQuranFont);
    await setArabicFontSize(defaultArabicSize);
    await setTranslationFontSize(defaultTranslationSize);
    await setUrduFontSize(defaultUrduSize);
  }

  Future<void> setTranslationLang(String code) async {
    translationLang.value = code;
    await _prefs.setString(StorageKeys.translationLang, code);
  }

  Future<void> setShowTranslation(bool value) async {
    showTranslation.value = value;
    await _prefs.setBool(StorageKeys.showTranslation, value);
  }

  Future<void> setShowTransliteration(bool value) async {
    showTransliteration.value = value;
    await _prefs.setBool(StorageKeys.showTransliteration, value);
  }

  /// Sets a manual adjustment (turns the automatic one off).
  Future<void> setHijriAdjustment(int days) async {
    hijriManual.value = days.clamp(-2, 2);
    hijriAuto.value = false;
    await _prefs.setInt(StorageKeys.hijriAdjustment, hijriManual.value);
    await _prefs.setBool(StorageKeys.hijriAdjustmentAuto, false);
    refreshHijri();
  }

  /// Turns the automatic regional adjustment on or off. Off keeps the
  /// manual value (0 when none was ever chosen).
  Future<void> setHijriAuto(bool auto) async {
    hijriAuto.value = auto;
    await _prefs.setBool(StorageKeys.hijriAdjustmentAuto, auto);
    if (!auto) {
      await _prefs.setInt(StorageKeys.hijriAdjustment, hijriManual.value);
    }
    refreshHijri();
  }

  /// Saves the optional remote offsets (RTDB `hijriAdjustment`) and
  /// applies them; null clears the cache (key removed remotely).
  Future<void> setHijriRemote(Map<String, int>? remote) async {
    _hijriRemote = remote;
    if (remote == null) {
      await _prefs.remove(StorageKeys.hijriRemote);
    } else {
      await _prefs.setString(StorageKeys.hijriRemote, jsonEncode(remote));
    }
    refreshHijri();
  }

  void _loadHijri() {
    final p = _prefs;
    // A saved manual value from an earlier version (or SECOND's key) means
    // the user chose it: keep it. Otherwise follow the region.
    hijriManual.value = (p.getInt(StorageKeys.hijriAdjustment) ?? 0).clamp(
      -2,
      2,
    );
    hijriAuto.value =
        p.getBool(StorageKeys.hijriAdjustmentAuto) ??
        !p.containsKey(StorageKeys.hijriAdjustment);
    try {
      final raw = p.getString(StorageKeys.hijriRemote);
      _hijriRemote = raw == null ? null : HijriRegion.parseRemote(raw);
    } catch (_) {
      _hijriRemote = null;
    }
    refreshHijri();
  }

  /// Recomputes [hijriAdjustment] (after a location, time-zone or remote
  /// change). Screens listening to it redraw only when the value changes.
  void refreshHijri() {
    String? region;
    try {
      region = HijriRegion.detectCountry(
        lat: _prefs.getDouble(StorageKeys.prayerLat),
        lng: _prefs.getDouble(StorageKeys.prayerLng),
        tzOffset: tzOffsetOf(),
        localeCountry: localeCountryOf(),
      );
    } catch (_) {
      region = null;
    }
    hijriRegion.value = region ?? '';
    hijriAdjustment.value = hijriAuto.value
        ? HijriRegion.autoOffset(region, remote: _hijriRemote)
        : hijriManual.value;
  }

  bool get showEnglishTr =>
      showTranslation.value && duaTranslation.value != 'ur';
  bool get showUrduTr => showTranslation.value && duaTranslation.value != 'en';

  /// Turns the English and Urdu translations on or off independently.
  Future<void> setTranslations({
    required bool english,
    required bool urdu,
  }) async {
    if (!english && !urdu) {
      await setShowTranslation(false);
      return;
    }
    await setShowTranslation(true);
    await setDuaTranslation(
      english && urdu
          ? 'both'
          : english
          ? 'en'
          : 'ur',
    );
  }

  Future<void> setShowArabic(bool v) async {
    showArabic.value = v;
    await _prefs.setBool(StorageKeys.showArabic, v);
  }

  Future<void> setDuaTranslation(String mode) async {
    duaTranslation.value = mode;
    await _prefs.setString(StorageKeys.duaTranslation, mode);
  }
}
