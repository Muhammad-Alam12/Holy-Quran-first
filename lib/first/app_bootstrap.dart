import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_manager/ad_manager_class.dart';
import 'ad_manager/ads_remote_config.dart';
import 'firebase_options.dart';
import 'hijri_remote.dart';

/// FIRST's deferred start-up (kept from v1.1.0): Firebase, the Realtime
/// Database ad config and the Mobile Ads SDK start after the first frame,
/// never blocking it. Prayer alerts and reminders are Tawalla's
/// NotificationService / PrayerService now.
class AppBootstrap {
  AppBootstrap._();

  static final Completer<void> _ads = Completer<void>();
  static bool _started = false;

  static Future<void> get ready => _ads.future;

  /// True once main() started the deferred init (false in widget tests).
  static bool get started => _started;

  static void start() {
    if (_started) return;
    _started = true;
    unawaited(_run());
  }

  static Future<void> _run() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
    } catch (e) {
      debugPrint('Firebase init error (offline?): $e');
    }
    try {
      await Config.initConfig().timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Remote config error (offline?): $e');
    }
    // v1.5.1: optional Hijri offsets (read only, never blocks the ads).
    unawaited(HijriRemote.fetch());
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('AdMob init error: $e');
    }
    if (!_ads.isCompleted) _ads.complete();
    try {
      AdManager.initializeAds();
    } catch (e) {
      debugPrint('Ad preload error: $e');
    }
  }
}
