import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_time_model.dart';
import '../services/notification_alarm_service.dart';

class PrayerTimesProvider extends ChangeNotifier {
  List<PrayerTime> prayers = [];
  bool isLoading = true;
  String? errorMessage;
  // Shared keys for consistency across the app
  static const String keyLat = 'prayer_lat';
  static const String keyLng = 'prayer_lng';
  static const String keyLabel = 'prayer_location_label';
  static const String keyCountryCode = 'prayer_country_code';
  static const String keyAlarmsMap = 'prayer_alarms_map';

  double latitude = 33.6844; // Islamabad center
  double longitude = 73.0479;
  String locationLabel = 'Islamabad, PK';
  String? countryCode = 'PK';

  // Memoization cache for calculated days to avoid UI lag
  final Map<int, Map<String, String>> _calcCache = {};

  PrayerTimesProvider() {
    _prePopulate();
  }

  void _prePopulate() {
    final now = DateTime.now();
    _prayersForDate(now);
  }

  void _prayersForDate(DateTime date) {
    final tz = date.timeZoneOffset.inMinutes / 60.0;
    final raw = _calcTimes(latitude, longitude, tz, date);

    final nowMin = date.hour * 60 + date.minute;
    bool foundNext = false;

    prayers = raw.map((p) {
      final min = _toMinutes(p.time);
      if (min == null) return p;
      final past = min < nowMin;
      // Skip Imsak, Sunrise, and Sunset for "Next Prayer" logic usually, but keep Imsak if desired
      final isRealPrayer = p.name != 'Sunrise' && p.name != 'Sunset' && p.name != 'Imsak' && p.name != 'Midnight';
      final next = !foundNext && !past && isRealPrayer;
      if (next) foundNext = true;
      return p.copyWith(isNext: next, isPast: past, isAlarmEnabled: true);
    }).toList();
  }

  PrayerTime? get nextPrayer {
    final idx = prayers.indexWhere((p) => p.isNext);
    if (idx != -1) return prayers[idx];

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final tz = tomorrow.timeZoneOffset.inMinutes / 60.0;
    final tomorrowPrayers = _calcTimes(latitude, longitude, tz, tomorrow);
    if (tomorrowPrayers.isNotEmpty) {
      return tomorrowPrayers.firstWhere((p) => p.name == 'Fajr').copyWith(isNext: true);
    }
    return null;
  }

  // Exposed for UI to get times for any date without lag
  Map<String, String> getTimesForDate(DateTime date) {
    final key = date.year * 10000 + date.month * 100 + date.day;
    if (_calcCache.containsKey(key)) return _calcCache[key]!;

    final tz = date.timeZoneOffset.inMinutes / 60.0;
    final res = _calcTimesInternal(latitude, longitude, tz, date);
    _calcCache[key] = res;
    return res;
  }

  Future<void> initialize() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    await _loadFromCache();

    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        isLoading = false;
        notifyListeners();
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }

      if (perm == LocationPermission.deniedForever || perm == LocationPermission.denied) {
        isLoading = false;
        notifyListeners();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      await _compute(pos);
    } catch (e) {
      debugPrint("Initialize error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedLat = prefs.getDouble(keyLat);
      final cachedLng = prefs.getDouble(keyLng);
      final cachedLabel = prefs.getString(keyLabel);

      if (cachedLat != null && cachedLng != null) {
        latitude = cachedLat;
        longitude = cachedLng;
        locationLabel = cachedLabel ?? locationLabel;
        countryCode = prefs.getString(keyCountryCode);

        final alarmsJson = prefs.getString(keyAlarmsMap);
        if (alarmsJson != null) {
          final Map<String, dynamic> map = jsonDecode(alarmsJson);
          for (int i = 0; i < prayers.length; i++) {
            final name = prayers[i].name;
            if (map.containsKey(name)) {
              prayers[i] = prayers[i].copyWith(isAlarmEnabled: map[name] == true);
            }
          }
        }

        _calcCache.clear();
        _prePopulate();
      }
    } catch (_) {}
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(keyLat, latitude);
      await prefs.setDouble(keyLng, longitude);
      await prefs.setString(keyLabel, locationLabel);
      if (countryCode != null) {
        await prefs.setString(keyCountryCode, countryCode!);
      }

      final Map<String, bool> map = { for (var p in prayers) p.name : p.isAlarmEnabled };
      await prefs.setString(keyAlarmsMap, jsonEncode(map));

      final isAzanEnabled = prefs.getBool('isAzanEnabled') ?? true;
      await NotificationAlarmService().schedulePrayerAlarms(prayers, isAzanEnabled: isAzanEnabled);
    } catch (_) {}
  }

  Future<void> _compute(Position pos) async {
    latitude = pos.latitude;
    longitude = pos.longitude;
    _calcCache.clear();

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        pos.latitude, pos.longitude
      ).timeout(const Duration(seconds: 5), onTimeout: () => []);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String city = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea ?? '';
        String country = place.country ?? '';
        
        // Clean up city name if it contains redundant info (e.g. "Islamabad, PK")
        if (city.contains(',')) {
          city = city.split(',').first.trim();
        }

        if (city.isNotEmpty) {
          // If country is already in city name, avoid doubling it
          bool hasCountry = country.isNotEmpty && city.toLowerCase().contains(country.toLowerCase());
          bool hasShortCountry = country.isNotEmpty && country.length <= 3 && city.toLowerCase().endsWith(country.toLowerCase());
          
          if (country.isNotEmpty && !hasCountry && !hasShortCountry) {
            locationLabel = '$city, $country';
          } else {
            locationLabel = city;
          }
        }
        countryCode = place.isoCountryCode;
      }
    } catch (e) {
      debugPrint("Geocoding error: $e");
    }

    _prePopulate();
    await _saveToCache();
    notifyListeners();
  }

  Future<void> toggleAlarm(String name, {required bool isAzanEnabled}) async {
    final idx = prayers.indexWhere((p) => p.name == name);
    if (idx != -1) {
      prayers[idx] = prayers[idx].copyWith(isAlarmEnabled: !prayers[idx].isAlarmEnabled);
      await _saveToCache();
      NotificationAlarmService().schedulePrayerAlarms(prayers, isAzanEnabled: isAzanEnabled);
      notifyListeners();
    }
  }

  int? _toMinutes(String time) {
    try {
      final parts = time.split(RegExp(r'[: ]'));
      if (parts.length < 3) return null;
      int h = int.parse(parts[0]);
      int m = int.parse(parts[1]);
      if (parts[2] == 'PM' && h != 12) h += 12;
      if (parts[2] == 'AM' && h == 12) h = 0;
      return h * 60 + m;
    } catch (_) { return null; }
  }

  Map<String, String> _calcTimesInternal(double lat, double lng, double tz, DateTime date) {
    final jd = _julianDay(date.year, date.month, date.day);
    final d = jd - 2451545.0;
    final g = _norm(357.529 + 0.98560028 * d);
    final q = _norm(280.459 + 0.98564736 * d);
    final l = _norm(q + 1.915 * _sind(g) + 0.020 * _sind(2 * g));
    final e = 23.439 - 0.00000036 * d;
    final ra = _atan2d(_cosd(e) * _sind(l), _cosd(l)) / 15.0;
    final decl = _asind(_sind(e) * _sind(l));
    final eqt = q / 15.0 - _norm24(ra);
    final noon = 12.0 - lng / 15.0 - eqt + tz;

    double ha(double angle) {
      final cos_v = (-_sind(angle) - _sind(decl) * _sind(lat)) / (_cosd(decl) * _cosd(lat));
      if (cos_v.abs() >= 1) return double.nan;
      return _acosd(cos_v) / 15.0;
    }

    double asr() {
      final a = _atand(1.0 / (1.0 + _tand((lat - decl).abs())));
      final cos_v = (_sind(a) - _sind(decl) * _sind(lat)) / (_cosd(decl) * _cosd(lat));
      if (cos_v.abs() >= 1) return double.nan;
      return noon + _acosd(cos_v) / 15.0;
    }

    final tFajr = noon - ha(16);
    final tSunrise = noon - ha(0.833);
    final tDhuhr = noon + 0.017;
    final tAsr = asr();
    final tSunset = noon + ha(0.833);
    final tMaghrib = noon + ha(4);
    final tIsha = noon + ha(14);

    // Shia Midnight (halfway between Maghrib and Fajr)
    // Needs next day Fajr for precise calculation, but using current day range is common
    final tMidnight = tMaghrib + (tFajr + 24 - tMaghrib) / 2;
    // Imsak (10 mins before Fajr)
    final tImsak = tFajr - (10 / 60.0);

    return {
      'Imsak':   _fmt(tImsak),
      'Fajr':    _fmt(tFajr),
      'Sunrise': _fmt(tSunrise),
      'Dhuhr':   _fmt(tDhuhr),
      'Asr':     _fmt(tAsr),
      'Sunset':  _fmt(tSunset),
      'Maghrib': _fmt(tMaghrib),
      'Isha':    _fmt(tIsha),
      'Midnight': _fmt(tMidnight),
    };
  }

  List<PrayerTime> _calcTimes(double lat, double lng, double tz, DateTime date) {
    final res = _calcTimesInternal(lat, lng, tz, date);
    return [
      PrayerTime(name: 'Imsak', arabicName: 'إمساك', time: res['Imsak']!, icon: Icons.timer_outlined, color: Colors.blueGrey),
      PrayerTime(name: 'Fajr', arabicName: 'الفجر', time: res['Fajr']!, icon: Icons.brightness_3, color: const Color(0xFF5B8FBF)),
      PrayerTime(name: 'Sunrise', arabicName: 'الشروق', time: res['Sunrise']!, icon: Icons.wb_twilight, color: const Color(0xFFC8973A)),
      PrayerTime(name: 'Dhuhr', arabicName: 'الظهر', time: res['Dhuhr']!, icon: Icons.wb_sunny, color: const Color(0xFFB85C00)),
      PrayerTime(name: 'Asr', arabicName: 'العصر', time: res['Asr']!, icon: Icons.wb_cloudy, color: const Color(0xFF5A8A5A)),
      PrayerTime(name: 'Sunset', arabicName: 'الغروب', time: res['Sunset']!, icon: Icons.wb_twilight, color: const Color(0xFFB85C38)),
      PrayerTime(name: 'Maghrib', arabicName: 'المغرب', time: res['Maghrib']!, icon: Icons.stars, color: const Color(0xFF8B5E8B)),
      PrayerTime(name: 'Isha', arabicName: 'العشاء', time: res['Isha']!, icon: Icons.brightness_2, color: const Color(0xFF3D7A72)),
      PrayerTime(name: 'Midnight', arabicName: 'منتصف الليل', time: res['Midnight']!, icon: Icons.nightlight_round, color: Colors.indigo),
    ];
  }

  String _fmt(double t) {
    if (t.isNaN || t.isInfinite) return '--:--';
    t = _norm24(t);
    final h = t.floor();
    final m = ((t - h) * 60).round();
    final hh = m == 60 ? h + 1 : h;
    final mm = m == 60 ? 0 : m;
    final per = (hh % 24) >= 12 ? 'PM' : 'AM';
    final dh = hh % 12 == 0 ? 12 : hh % 12;
    return '${dh.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')} $per';
  }

  double _julianDay(int y, int m, int d) {
    if (m <= 2) { y--; m += 12; }
    final a = y ~/ 100;
    final b = 2 - a + a ~/ 4;
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
  }

  double _norm(double d) => d - 360 * (d / 360).floor();
  double _norm24(double d) => d - 24 * (d / 24).floor();
  double _sind(double d) => sin(d * pi / 180);
  double _cosd(double d) => cos(d * pi / 180);
  double _tand(double d) => tan(d * pi / 180);
  double _asind(double v) => asin(v.clamp(-1.0, 1.0)) * 180 / pi;
  double _acosd(double v) => acos(v.clamp(-1.0, 1.0)) * 180 / pi;
  double _atand(double v) => atan(v) * 180 / pi;
  double _atan2d(double y, double x) => atan2(y, x) * 180 / pi;
}