import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/qibla_model.dart';
import '../services/qibala_services.dart';


class QiblaProvider extends ChangeNotifier {
  final QiblaService _service = QiblaService();

  QiblaModel? qiblaData;
  bool isLoading = true;
  String? error;
  String? errorType; // 'location_disabled', 'permission_denied', 'other'

  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<MagnetometerEvent>? _magnetometerSub;

  double? _lastLat;
  double? _lastLng;

  Future<void> initQibla({double? lat, double? lng}) async {
    // Only re-init if location changed significantly
    if (lat != null && lng != null) {
       if (_lastLat != null && _lastLng != null) {
          double dist = (lat - _lastLat!).abs() + (lng - _lastLng!).abs();
          if (dist < 0.001 && qiblaData != null) return; // Ignore tiny changes
       }
       _lastLat = lat;
       _lastLng = lng;
    }

    try {
      isLoading = true;
      error = null;
      errorType = null;
      notifyListeners();

      double qibla;
      if (lat != null && lng != null) {
        qibla = _service.calculateQibla(lat, lng);
      } else {
        qibla = await _service.getQiblaDirection();
      }
      qiblaData = QiblaModel(qiblaDirection: qibla, heading: 0);
      isLoading = false;
      notifyListeners();

      _listenCompass();
    } catch (e) {
      error = e.toString();
      if (error!.contains('disabled')) {
        errorType = 'location_disabled';
      } else if (error!.contains('permission')) {
        errorType = 'permission_denied';
      } else {
        errorType = 'other';
      }
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await initQibla();
  }

  void _listenCompass() {
    if (FlutterCompass.events != null) {
      _compassSub = FlutterCompass.events!.listen((event) {
        updateHeading(event.heading ?? 0);
      }, onError: (_) => _startMagnetometerFallback());
    } else {
      _startMagnetometerFallback();
    }
  }

  void _startMagnetometerFallback() {
    _magnetometerSub = magnetometerEvents.listen((event) {
      double heading = (atan2(event.y, event.x) * 180 / pi + 360) % 360;
      updateHeading(heading);
    });
  }

  void updateHeading(double heading) {
    if (qiblaData != null) {
      qiblaData = QiblaModel(
        qiblaDirection: qiblaData!.qiblaDirection,
        heading: heading,
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _magnetometerSub?.cancel();
    super.dispose();
  }
}