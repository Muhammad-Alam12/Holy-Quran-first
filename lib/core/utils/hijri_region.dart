import 'dart:convert';

import '../../features/prayer/cities.dart';

/// v1.5.1: the automatic Hijri (moon-sighting) adjustment.
///
/// The Hijri dates come from the `hijri` package (Umm al-Qura tables, i.e.
/// Saudi Arabia). Where the month starts with a local sighting the date is
/// often one day behind: Pakistan, India, Bangladesh, Sri Lanka and Nepal
/// usually see the new moon a day after Makkah. SECOND (v1.7.0-shia) only
/// has a manual -2..+2 day setting (default 0); FIRST keeps that manual
/// setting and adds this automatic default, chosen by the user's region:
///
/// 1. the saved prayer location (nearest built-in city within 400 km),
/// 2. the phone's time zone offset (+5:00 Pakistan, +5:30 India, +5:45
///    Nepal, +6:00 Bangladesh) together with the phone's region,
/// 3. the phone's region (locale country code).
///
/// An optional key `hijriAdjustment` in FIRST's Realtime Database config
/// JSON (read only, see lib/first/hijri_remote.dart) can override the
/// offsets without an app update: an int applies to every region, a map
/// `{"PK": -1, "IN": -1, "default": 0}` per ISO country code.
class HijriRegion {
  HijriRegion._();

  /// Built-in automatic offsets (days) by ISO country code. Every other
  /// region: 0 (Umm al-Qura as calculated).
  static const Map<String, int> defaultOffsets = {
    'PK': -1,
    'IN': -1,
    'BD': -1,
    'LK': -1,
    'NP': -1,
  };

  /// Country names used by [Cities] -> ISO 3166 codes.
  static const Map<String, String> isoByName = {
    // v1.5.1: no built-in city, listed for the region label.
    'Sri Lanka': 'LK',
    'Nepal': 'NP',
    'Afghanistan': 'AF',
    'Australia': 'AU',
    'Azerbaijan': 'AZ',
    'Bahrain': 'BH',
    'Bangladesh': 'BD',
    'Canada': 'CA',
    'Egypt': 'EG',
    'France': 'FR',
    'Germany': 'DE',
    'India': 'IN',
    'Iran': 'IR',
    'Iraq': 'IQ',
    'Kenya': 'KE',
    'Kuwait': 'KW',
    'Lebanon': 'LB',
    'Malaysia': 'MY',
    'Norway': 'NO',
    'Oman': 'OM',
    'Pakistan': 'PK',
    'Qatar': 'QA',
    'Saudi Arabia': 'SA',
    'Sweden': 'SE',
    'Syria': 'SY',
    'Tanzania': 'TZ',
    'Turkey': 'TR',
    'UAE': 'AE',
    'UK': 'GB',
    'USA': 'US',
  };

  /// ISO code -> English country name (a translation key) for the UI.
  static String? nameOf(String? iso) {
    if (iso == null) return null;
    for (final e in isoByName.entries) {
      if (e.value == iso) return e.key;
    }
    return null;
  }

  /// The user's region as an ISO country code, or null when unknown.
  static String? detectCountry({
    double? lat,
    double? lng,
    Duration? tzOffset,
    String? localeCountry,
  }) {
    if (lat != null && lng != null) {
      final c = Cities.nearest(lat, lng, maxKm: 400);
      final iso = c == null ? null : isoByName[c.country];
      if (iso != null) return iso;
    }
    final loc = (localeCountry == null || localeCountry.isEmpty)
        ? null
        : localeCountry.toUpperCase();
    if (tzOffset != null) {
      final m = tzOffset.inMinutes;
      if (m == 300) {
        // +5:00: Pakistan, unless the phone's region is a +5:00 neighbour.
        const others = {'UZ', 'TJ', 'TM', 'MV', 'KZ', 'RU', 'TF'};
        return (loc != null && others.contains(loc)) ? loc : 'PK';
      }
      if (m == 330) return loc == 'LK' ? 'LK' : 'IN';
      if (m == 345) return 'NP';
      if (m == 360) {
        const others = {'KZ', 'KG', 'BT', 'RU', 'CN', 'IO'};
        return (loc != null && others.contains(loc)) ? loc : 'BD';
      }
    }
    return loc;
  }

  /// The automatic offset for [country]: the remote override when there is
  /// one, else the built-in default, else 0. Clamped to -2..+2.
  static int autoOffset(String? country, {Map<String, int>? remote}) {
    int? v;
    if (remote != null) {
      v = (country == null ? null : remote[country]) ?? remote['default'];
    }
    v ??= country == null ? 0 : (defaultOffsets[country] ?? 0);
    return v.clamp(-2, 2);
  }

  /// Parses the optional remote `hijriAdjustment` value (an int, a numeric
  /// string, a map of country -> offset, or a JSON string of either).
  /// Returns null when absent or unusable.
  static Map<String, int>? parseRemote(Object? raw) {
    if (raw == null) return null;
    if (raw is String) {
      final s = raw.replaceAll('"', '').trim();
      final n = int.tryParse(s);
      if (n != null) return {'default': n.clamp(-2, 2)};
      try {
        return parseRemote(jsonDecode(raw));
      } catch (_) {
        return null;
      }
    }
    if (raw is num) return {'default': raw.toInt().clamp(-2, 2)};
    if (raw is Map) {
      final out = <String, int>{};
      raw.forEach((k, v) {
        final n = v is num ? v.toInt() : int.tryParse('$v'.trim());
        if (n == null) return;
        final key = '$k'.trim();
        out[key.toLowerCase() == 'default' ? 'default' : key.toUpperCase()] = n
            .clamp(-2, 2);
      });
      return out.isEmpty ? null : out;
    }
    return null;
  }
}
