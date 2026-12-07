import 'dart:async';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QiblaService {
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  // Shared keys from PrayerTimesProvider
  static const String keyLat = 'prayer_lat';
  static const String keyLng = 'prayer_lng';
  static const String keyLastFetch = 'qibla_last_fetch';

  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<MagnetometerEvent>? _magnetometerSub;

  double? _compassHeading;

  // ── Calculate Qibla from coordinates (pure math, offline) ──
  double calculateQibla(double userLat, double userLng) {
    double lat1 = userLat * pi / 180;
    double lon1 = userLng * pi / 180;
    double lat2 = kaabaLat * pi / 180;
    double lon2 = kaabaLng * pi / 180;

    double dLon = lon2 - lon1;
    double y = sin(dLon) * cos(lat2);
    double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);

    double bearing = atan2(y, x) * 180 / pi;
    return (bearing + 360) % 360;
  }

  Future<double> getQiblaDirection() async {
    // ── Step 1: Try cached coordinates first (instant) ──────
    final prefs = await SharedPreferences.getInstance();
    final cachedLat = prefs.getDouble(keyLat);
    final cachedLng = prefs.getDouble(keyLng);

    if (cachedLat != null && cachedLng != null) {
      // Calculate Qibla instantly from cache — no GPS needed
      final qibla = calculateQibla(cachedLat, cachedLng);

      // Refresh GPS in background (don't await)
      _refreshLocationInBackground(prefs);

      return qibla; // ✅ Returns instantly
    }

    // ── Step 2: No cache — must get GPS (first launch only) ──
    return await _getFromGPS(prefs);
  }

  // ── Refresh GPS silently in background ───────────────────
  void _refreshLocationInBackground(SharedPreferences prefs) async {
    try {
      final lastFetch = prefs.getInt('qibla_last_fetch') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final oneDay = 24 * 60 * 60 * 1000;

      // Only refresh once per day — location doesn't change much
      if (now - lastFetch < oneDay) return;

      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) return;

      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      await prefs.setDouble(keyLat, pos.latitude);
      await prefs.setDouble(keyLng, pos.longitude);
      await prefs.setInt(keyLastFetch, now);
    } catch (_) {
      // Silently ignore — cached value is still used
    }
  }

  // ── First launch: get GPS and cache it ───────────────────
  Future<double> _getFromGPS(SharedPreferences prefs) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    // Try last known position first (faster)
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) {
      await prefs.setDouble(keyLat, last.latitude);
      await prefs.setDouble(keyLng, last.longitude);
      await prefs.setInt(keyLastFetch,
          DateTime.now().millisecondsSinceEpoch);
      return calculateQibla(last.latitude, last.longitude);
    }

    // Full GPS fix as last resort
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
      timeLimit: const Duration(seconds: 15),
    );

    await prefs.setDouble(keyLat, position.latitude);
    await prefs.setDouble(keyLng, position.longitude);
    await prefs.setInt(
        keyLastFetch, DateTime.now().millisecondsSinceEpoch);

    return calculateQibla(position.latitude, position.longitude);
  }

  Stream<double> getCompassStream() async* {
    if (FlutterCompass.events != null) {
      _compassSub = FlutterCompass.events!.listen((event) {
        _compassHeading = event.heading;
      });
    } else {
      _startMagnetometerFallback();
    }
  }

  void _startMagnetometerFallback() {
    _magnetometerSub = magnetometerEvents.listen((event) {
      double heading = (atan2(event.y, event.x) * 180 / pi + 360) % 360;
      _compassHeading = heading;
    });
  }

  void dispose() {
    _compassSub?.cancel();
    _magnetometerSub?.cancel();
  }
}