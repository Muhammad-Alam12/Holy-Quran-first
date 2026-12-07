import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart' hide Config;
import 'package:quran_app/providers/qibala.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/screens/splash.dart';

import 'firebase_options.dart';
import 'providers/jafari_prayer_time_controller.dart';
import 'providers/manual_alarm_provider.dart';
import 'package:quran_app/ad_manager/ads_remote_config.dart';
import 'package:quran_app/ad_manager/banner_ads.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/ad_manager/ad_manager_class.dart';

import 'services/notification_alarm_service.dart';
import 'package:quran_app/models/islamic_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1. Firebase — guard against duplicate-app on hot reload ─────────────────
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint("Firebase init error (offline?): $e");
  }

  // ── 2. Remote Config — MUST be awaited before ads load ───────────────────
  //    Without this, ad unit IDs are empty and AdMob returns HTTP 403.
  try {
    await Config.initConfig().timeout(const Duration(seconds: 10));
  } catch (e) {
    debugPrint("Remote config error (offline?): $e");
  }

  // ── 3. AdMob — safe offline, just won't load ads ───────────────────────────
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint("AdMob init error: $e");
  }

  // ── 4. Notifications — local, no network needed ────────────────────────────
  try {
    final notificationService = NotificationAlarmService();
    await notificationService.init();
    notificationService.scheduleEventNotifications(islamicEvents);
  } catch (e) {
    debugPrint("Notification init error: $e");
  }

  // ── Always reach runApp ────────────────────────────────────────────────────
  runApp(const QuranApp());
}

class QuranApp extends StatefulWidget {
  const QuranApp({super.key});

  @override
  State<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends State<QuranApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdManager.appOpenAdManager.showAppOpenAdIfAvailable();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuranProvider()..loadSurahList()),
        ChangeNotifierProvider(create: (_) => PrayerTimesProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => ManualAlarmProvider()),
        ChangeNotifierProxyProvider<PrayerTimesProvider, SettingsProvider>(
          create: (_) => SettingsProvider(),
          update: (_, prayerTimes, settings) {
            if (prayerTimes.countryCode != null) {
              settings!.setHijriAdjustmentByCountry(prayerTimes.countryCode!);
              settings.syncHijriAdjustmentWithApi(
                  prayerTimes.latitude, prayerTimes.longitude);
            }
            return settings!;
          },
        ),
        ChangeNotifierProxyProvider<PrayerTimesProvider, QiblaProvider>(
          create: (_) => QiblaProvider(),
          update: (_, prayerTimes, qibla) {
            if (!prayerTimes.isLoading) {
              qibla!.initQibla(
                  lat: prayerTimes.latitude, lng: prayerTimes.longitude);
            }
            return qibla!;
          },
        ),
        ChangeNotifierProvider(create: (_) => BannerAdManager()),
        ChangeNotifierProvider(create: (_) => InterAdController()),
        ChangeNotifierProvider(create: (_) => Dua2Provider()),
      ],
      child: MaterialApp(
        title: 'Quran App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1B4332),
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.amiriTextTheme(),
        ),
        home: SplashScreen(),
      ),
    );
  }
}