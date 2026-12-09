import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/quran_translations.dart';
import '../core/constants/storage_keys.dart';
import '../core/i18n/app_locales.dart';

/// One-time move of FIRST v1.0.x / v1.1.0 settings into the v1.2.0 (Tawalla
/// architecture) keys. Runs before any service reads SharedPreferences.
/// Only copies values the new keys do not have yet; old keys are left in
/// place (harmless) so a downgrade still finds them.
///
/// Migrated: interface language, Quran translation, Arabic/translation
/// sizes, translation/transliteration switches, Hijri adjustment, prayer
/// location (lat/lng are the same keys), its label and GPS/manual source,
/// calculation method, per-prayer minute offsets and the azan on/off switch.
/// Not migrated: FIRST dua favourites (`favoriteDuaSlugs`) and manual alarms
/// (`manual_alarms_v1`): the dua library and alarm system are Tawalla's and
/// use different ids (see docs/upgrade/LIMITATIONS.md).
class FirstMigration {
  FirstMigration._();

  static const doneKey = 'first_migration_v120';

  static Future<void> run([SharedPreferences? given]) async {
    try {
      final p = given ?? await SharedPreferences.getInstance();
      if (p.getBool(doneKey) ?? false) return;
      await migrate(p);
      await p.setBool(doneKey, true);
    } catch (e) {
      debugPrint('FirstMigration: $e');
    }
  }

  @visibleForTesting
  static Future<void> migrate(SharedPreferences p) async {
    Future<void> copyString(String from, String to, [String? Function(String)? map]) async {
      final v = p.get(from);
      if (v is! String || v.isEmpty || p.containsKey(to)) return;
      final m = map == null ? v : map(v);
      if (m != null) await p.setString(to, m);
    }

    Future<void> copyDouble(String from, String to) async {
      final v = p.get(from);
      if (v is num && !p.containsKey(to)) await p.setDouble(to, v.toDouble());
    }

    Future<void> copyBool(String from, String to) async {
      final v = p.get(from);
      if (v is bool && !p.containsKey(to)) await p.setBool(to, v);
    }

    // Interface language ('' in FIRST meant "follow the phone").
    await copyString('app_locale', StorageKeys.language,
        (v) => AppLocales.isSupported(v) ? v : null);
    // Quran translation: v1.1.0 saved a Tanzil id, v1.0.x a language code.
    final tr = p.get('quran_translation_id') ?? p.get('language');
    if (tr is String && tr.isNotEmpty && !p.containsKey(StorageKeys.translationLang)) {
      await p.setString(StorageKeys.translationLang, QuranTranslations.resolve(tr).id);
    }
    await copyDouble('arabicFontSize', StorageKeys.arabicFontSize);
    await copyDouble('translationFontSize', StorageKeys.translationFontSize);
    await copyBool('showTranslation', StorageKeys.showTranslation);
    await copyBool('showTransliteration', StorageKeys.showTransliteration);
    final adj = p.get('hijriAdjustment');
    if (adj is int && !p.containsKey(StorageKeys.hijriAdjustment)) {
      await p.setInt(StorageKeys.hijriAdjustment, adj.clamp(-2, 2));
    }

    // Prayer location. prayer_lat / prayer_lng are the same keys and type.
    await copyString('prayer_location_label', StorageKeys.prayerCity);
    final src = p.get('prayer_location_source');
    if (src is String && !p.containsKey('prayer_loc_source')) {
      await p.setString('prayer_loc_source', src == 'gps' ? 'gps' : 'manual');
      if (src != 'gps') await p.setBool('prayer_loc_auto', false);
    }
    if (p.containsKey(StorageKeys.prayerLat)) {
      // A FIRST user already chose a location: skip the first-run prompt.
      if (!p.containsKey('prayer_loc_asked')) await p.setBool('prayer_loc_asked', true);
    }
    await copyString('prayer_calc_method', 'prayer_method',
        (v) => const {'jafari', 'tehran', 'karachi', 'mwl', 'isna', 'egypt', 'makkah'}.contains(v) ? v : null);
    final rawAdj = p.get('prayer_adjustments');
    if (rawAdj is String && !p.containsKey('prayer_offsets')) {
      try {
        final m = (jsonDecode(rawAdj) as Map).map((k, v) => MapEntry('$k', (v as num).toInt().clamp(-30, 30)));
        m.removeWhere((k, v) => v == 0);
        if (m.isNotEmpty) await p.setString('prayer_offsets', jsonEncode(m));
      } catch (_) {}
    }
    await copyBool('isAzanEnabled', 'alarm_enabled');
  }
}
