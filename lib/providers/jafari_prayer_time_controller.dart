import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/prayer_time_model.dart';
import '../services/notification_alarm_service.dart';

/// Why the current location could not be (fully) determined by GPS.
enum LocationIssue { none, servicesOff, denied, deniedForever, unavailable, approximate }

/// Shia prayer-time calculation methods (parameters as published by
/// praytimes.org for these two methods).
enum PrayerCalcMethod {
  /// Shia Ithna-Ashari, Leva Institute, Qum: Fajr 16°, Maghrib 4°, Isha 14°.
  jafari(16, 4, 14),

  /// Institute of Geophysics, University of Tehran: Fajr 17.7°, Maghrib 4.5°, Isha 14°.
  tehran(17.7, 4.5, 14);

  const PrayerCalcMethod(this.fajrAngle, this.maghribAngle, this.ishaAngle);
  final double fajrAngle;
  final double maghribAngle;
  final double ishaAngle;
}

class PrayerTimesProvider extends ChangeNotifier {
  List<PrayerTime> prayers = [];
  bool isLoading = true;
  String? errorMessage;
  // Shared keys for consistency across the app (kept from v1.0.x)
  static const String keyLat = 'prayer_lat';
  static const String keyLng = 'prayer_lng';
  static const String keyLabel = 'prayer_location_label';
  static const String keyCountryCode = 'prayer_country_code';
  static const String keyAlarmsMap = 'prayer_alarms_map';
  // New in v1.1.0
  static const String keySource = 'prayer_location_source'; // 'gps' | 'manual'
  static const String keyTimeZone = 'prayer_location_tz'; // IANA, manual only
  static const String keyMethod = 'prayer_calc_method';
  static const String keyAdjustments = 'prayer_adjustments';

  static const List<String> adjustablePrayers = ['Imsak', 'Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Sunset', 'Maghrib', 'Isha', 'Midnight'];

  /// No hard-coded default: until GPS or a manual city provides coordinates
  /// nothing is calculated.
  bool hasLocation = false;
  double latitude = 0;
  double longitude = 0;
  String locationLabel = '';
  String? countryCode;
  String locationSource = 'gps';
  String? timeZoneName;
  LocationIssue locationIssue = LocationIssue.none;
  PrayerCalcMethod method = PrayerCalcMethod.jafari;
  Map<String, int> adjustments = {};

  // Memoization cache for calculated days to avoid UI lag
  final Map<int, Map<String, String>> _calcCache = {};
  static bool _tzReady = false;

  PrayerTimesProvider();

  void _ensureTz() {
    if (_tzReady) return;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {}
    _tzReady = true;
  }

  /// UTC offset (hours) of the selected location on [date]. GPS locations use
  /// the device time zone; manually chosen cities use their own IANA zone.
  double _tzOffsetFor(DateTime date) {
    if (locationSource == 'manual' && timeZoneName != null) {
      try {
        _ensureTz();
        final loc = tz.getLocation(timeZoneName!);
        return tz.TZDateTime(loc, date.year, date.month, date.day, 12).timeZoneOffset.inMinutes / 60.0;
      } catch (_) {}
    }
    return DateTime(date.year, date.month, date.day, 12).timeZoneOffset.inMinutes / 60.0;
  }

  /// "Now" on the wall clock of the selected location.
  DateTime nowAtLocation() {
    final now = DateTime.now();
    if (locationSource == 'manual' && timeZoneName != null) {
      final diffMin = ((_tzOffsetFor(now) * 60) - now.timeZoneOffset.inMinutes).round();
      return now.add(Duration(minutes: diffMin));
    }
    return now;
  }

  void _prePopulate() {
    if (!hasLocation) {
      prayers = [];
      return;
    }
    final now = nowAtLocation();
    final raw = _calcTimes(now);
    final nowMin = now.hour * 60 + now.minute;
    bool foundNext = false;
    final alarmState = {for (final p in prayers) p.name: p.isAlarmEnabled};

    prayers = raw.map((p) {
      final min = _toMinutes(p.time);
      final enabled = alarmState[p.name] ?? true;
      if (min == null) return p.copyWith(isAlarmEnabled: enabled);
      final past = min < nowMin;
      final isRealPrayer = p.name != 'Sunrise' && p.name != 'Sunset' && p.name != 'Imsak' && p.name != 'Midnight';
      final next = !foundNext && !past && isRealPrayer;
      if (next) foundNext = true;
      return p.copyWith(isNext: next, isPast: past, isAlarmEnabled: enabled);
    }).toList();
  }

  PrayerTime? get nextPrayer {
    if (!hasLocation) return null;
    final idx = prayers.indexWhere((p) => p.isNext);
    if (idx != -1) return prayers[idx];

    final tomorrow = nowAtLocation().add(const Duration(days: 1));
    final tomorrowPrayers = _calcTimes(tomorrow);
    if (tomorrowPrayers.isNotEmpty) {
      return tomorrowPrayers.firstWhere((p) => p.name == 'Fajr').copyWith(isNext: true);
    }
    return null;
  }

  // Exposed for UI to get times for any date without lag
  Map<String, String> getTimesForDate(DateTime date) {
    if (!hasLocation) {
      return {for (final n in adjustablePrayers) n: '--:--'};
    }
    final key = date.year * 10000 + date.month * 100 + date.day;
    if (_calcCache.containsKey(key)) return _calcCache[key]!;
    final res = _calcTimesInternal(date);
    _calcCache[key] = res;
    return res;
  }

  /// Loads the saved location and settings; if the user has not chosen a city
  /// manually, tries GPS once (foreground only, no background tracking).
  Future<void> initialize() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    await _loadFromCache();
    if (locationSource == 'manual' && hasLocation) {
      isLoading = false;
      notifyListeners();
      await _scheduleAlarms();
      return;
    }
    await _detectGps();
  }

  /// Explicit "use my current location" (switches back from a manual city).
  Future<void> useCurrentLocation() async {
    isLoading = true;
    notifyListeners();
    await _detectGps(force: true);
  }

  Future<void> _detectGps({bool force = false}) async {
    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        locationIssue = LocationIssue.servicesOff;
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        locationIssue = LocationIssue.deniedForever;
        return;
      }
      if (perm == LocationPermission.denied) {
        locationIssue = LocationIssue.denied;
        return;
      }

      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
      }
      if (pos == null) {
        locationIssue = LocationIssue.unavailable;
        return;
      }

      locationIssue = LocationIssue.none;
      try {
        final acc = await Geolocator.getLocationAccuracy();
        if (acc == LocationAccuracyStatus.reduced) locationIssue = LocationIssue.approximate;
      } catch (_) {}
      await _compute(pos);
    } catch (e) {
      debugPrint("Initialize error: $e");
      locationIssue = LocationIssue.unavailable;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Sets a manually chosen city and stores it.
  Future<void> setManualLocation({
    required String label,
    required double lat,
    required double lng,
    String? isoCountryCode,
    String? ianaTimeZone,
  }) async {
    latitude = lat;
    longitude = lng;
    locationLabel = label;
    countryCode = isoCountryCode;
    timeZoneName = ianaTimeZone;
    locationSource = 'manual';
    hasLocation = true;
    locationIssue = LocationIssue.none;
    _calcCache.clear();
    _prePopulate();
    isLoading = false;
    await _saveToCache();
    notifyListeners();
  }

  Future<void> setMethod(PrayerCalcMethod m) async {
    method = m;
    _calcCache.clear();
    _prePopulate();
    await _saveToCache();
    notifyListeners();
  }

  Future<void> setAdjustment(String prayer, int minutes) async {
    adjustments[prayer] = minutes.clamp(-30, 30);
    if (adjustments[prayer] == 0) adjustments.remove(prayer);
    _calcCache.clear();
    _prePopulate();
    await _saveToCache();
    notifyListeners();
  }

  Future<void> resetAdjustments() async {
    adjustments.clear();
    _calcCache.clear();
    _prePopulate();
    await _saveToCache();
    notifyListeners();
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      method = PrayerCalcMethod.values.firstWhere(
        (m) => m.name == prefs.getString(keyMethod),
        orElse: () => PrayerCalcMethod.jafari,
      );
      final adj = prefs.getString(keyAdjustments);
      if (adj != null) {
        adjustments = (jsonDecode(adj) as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
      }
      final cachedLat = prefs.getDouble(keyLat);
      final cachedLng = prefs.getDouble(keyLng);
      if (cachedLat != null && cachedLng != null) {
        latitude = cachedLat;
        longitude = cachedLng;
        hasLocation = true;
        locationLabel = prefs.getString(keyLabel) ?? '';
        countryCode = prefs.getString(keyCountryCode);
        locationSource = prefs.getString(keySource) ?? 'gps';
        timeZoneName = prefs.getString(keyTimeZone);

        final alarmsJson = prefs.getString(keyAlarmsMap);
        _calcCache.clear();
        _prePopulate();
        if (alarmsJson != null) {
          final Map<String, dynamic> map = jsonDecode(alarmsJson);
          for (int i = 0; i < prayers.length; i++) {
            final name = prayers[i].name;
            if (map.containsKey(name)) {
              prayers[i] = prayers[i].copyWith(isAlarmEnabled: map[name] == true);
            }
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(keyMethod, method.name);
      await prefs.setString(keyAdjustments, jsonEncode(adjustments));
      if (!hasLocation) return;
      await prefs.setDouble(keyLat, latitude);
      await prefs.setDouble(keyLng, longitude);
      await prefs.setString(keyLabel, locationLabel);
      await prefs.setString(keySource, locationSource);
      if (countryCode != null) {
        await prefs.setString(keyCountryCode, countryCode!);
      } else {
        await prefs.remove(keyCountryCode);
      }
      if (timeZoneName != null && locationSource == 'manual') {
        await prefs.setString(keyTimeZone, timeZoneName!);
      } else {
        await prefs.remove(keyTimeZone);
      }

      final Map<String, bool> map = { for (var p in prayers) p.name : p.isAlarmEnabled };
      await prefs.setString(keyAlarmsMap, jsonEncode(map));
      await _scheduleAlarms();
    } catch (_) {}
  }

  /// Alarms are scheduled on the device clock. For a manually chosen city in
  /// another time zone the times are shifted to the device clock first.
  Future<void> _scheduleAlarms() async {
    try {
      if (!hasLocation) return;
      final prefs = await SharedPreferences.getInstance();
      final isAzanEnabled = prefs.getBool('isAzanEnabled') ?? true;
      final now = DateTime.now();
      final shiftMin = (now.timeZoneOffset.inMinutes - _tzOffsetFor(now) * 60).round();
      final forDevice = shiftMin == 0
          ? prayers
          : prayers.map((p) {
              final m = _toMinutes(p.time);
              if (m == null) return p;
              return p.copyWith(time: _fmt(((m + shiftMin) % 1440) / 60.0));
            }).toList();
      await NotificationAlarmService().schedulePrayerAlarms(forDevice, isAzanEnabled: isAzanEnabled);
    } catch (_) {}
  }

  Future<void> _compute(Position pos) async {
    latitude = pos.latitude;
    longitude = pos.longitude;
    hasLocation = true;
    locationSource = 'gps';
    timeZoneName = null;
    _calcCache.clear();
    if (locationLabel.isEmpty) {
      locationLabel = '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
    }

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
        } else {
          locationLabel = '${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)}';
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

  /// Raw (unformatted) times in decimal hours on the location's clock.
  Map<String, double> _rawTimes(DateTime date) {
    final lat = latitude, lng = longitude;
    final tzh = _tzOffsetFor(date);
    final jd = _julianDay(date.year, date.month, date.day);
    final d = jd - 2451545.0;
    final g = _norm(357.529 + 0.98560028 * d);
    final q = _norm(280.459 + 0.98564736 * d);
    final l = _norm(q + 1.915 * _sind(g) + 0.020 * _sind(2 * g));
    final e = 23.439 - 0.00000036 * d;
    final ra = _atan2d(_cosd(e) * _sind(l), _cosd(l)) / 15.0;
    final decl = _asind(_sind(e) * _sind(l));
    final eqt = q / 15.0 - _norm24(ra);
    final noon = 12.0 - lng / 15.0 - eqt + tzh;

    double ha(double angle) {
      final cosV = (-_sind(angle) - _sind(decl) * _sind(lat)) / (_cosd(decl) * _cosd(lat));
      if (cosV.abs() >= 1) return double.nan;
      return _acosd(cosV) / 15.0;
    }

    double asr() {
      final a = _atand(1.0 / (1.0 + _tand((lat - decl).abs())));
      final cosV = (_sind(a) - _sind(decl) * _sind(lat)) / (_cosd(decl) * _cosd(lat));
      if (cosV.abs() >= 1) return double.nan;
      return noon + _acosd(cosV) / 15.0;
    }

    final tFajr = noon - ha(method.fajrAngle);
    final tSunrise = noon - ha(0.833);
    final tDhuhr = noon + 0.017;
    final tAsr = asr();
    final tSunset = noon + ha(0.833);
    final tMaghrib = noon + ha(method.maghribAngle);
    final tIsha = noon + ha(method.ishaAngle);
    // Jafari midnight: halfway between sunset and the following Fajr.
    final tMidnight = tSunset + (tFajr + 24 - tSunset) / 2;
    // Imsak (10 mins before Fajr)
    final tImsak = tFajr - (10 / 60.0);

    final res = {
      'Imsak': tImsak, 'Fajr': tFajr, 'Sunrise': tSunrise, 'Dhuhr': tDhuhr, 'Asr': tAsr,
      'Sunset': tSunset, 'Maghrib': tMaghrib, 'Isha': tIsha, 'Midnight': tMidnight,
    };
    return res.map((k, v) => MapEntry(k, v + (adjustments[k] ?? 0) / 60.0));
  }

  Map<String, String> _calcTimesInternal(DateTime date) =>
      _rawTimes(date).map((k, v) => MapEntry(k, _fmt(v)));

  /// Exact DateTime (location clock) of Maghrib for [date], used by the Hijri day logic.
  DateTime? getMaghribTime(DateTime date) {
    if (!hasLocation) return null;
    final t = _rawTimes(date)['Maghrib']!;
    if (t.isNaN) return null;
    final mins = (_norm24(t) * 60).round();
    return DateTime(date.year, date.month, date.day).add(Duration(minutes: mins));
  }

  List<PrayerTime> _calcTimes(DateTime date) {
    final res = _calcTimesInternal(date);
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
