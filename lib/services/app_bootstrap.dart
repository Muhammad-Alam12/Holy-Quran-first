import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ad_manager/ads_remote_config.dart';
import '../firebase_options.dart';
import '../models/islamic_event.dart';
import 'notification_alarm_service.dart';

/// v1.1.0 startup optimisation: Firebase, Remote Config, AdMob and the
/// notification plugin used to be awaited before `runApp`, so the first frame
/// waited for network I/O (up to 10 s offline). They now start right after the
/// first frame; screens that need ad ids (the splash app-open ad) await
/// [ready]. Same order and same error handling as v1.0.4.
class AppBootstrap {
  AppBootstrap._();

  static final Completer<void> _ads = Completer<void>();
  static bool _started = false;

  /// Completes once Firebase + Remote Config + AdMob init have finished
  /// (successfully or not).
  static Future<void> get ready => _ads.future;

  static void start() {
    if (_started) return;
    _started = true;
    unawaited(_run());
  }

  static Future<void> _run() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      }
    } catch (e) {
      debugPrint('Firebase init error (offline?): $e');
    }
    try {
      await Config.initConfig().timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Remote config error (offline?): $e');
    }
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('AdMob init error: $e');
    }
    if (!_ads.isCompleted) _ads.complete();

    try {
      final notificationService = NotificationAlarmService();
      await notificationService.init();
      notificationService.scheduleEventNotifications(islamicEvents);
    } catch (e) {
      debugPrint('Notification init error: $e');
    }
  }
}
