import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart' hide Config;
import 'package:quran_app/providers/qibala.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/providers/settings_provider.dart';
import 'package:quran_app/providers/dua2_provider.dart';
import 'package:quran_app/screens/splash.dart';

import 'l10n/app_localizations.dart';
import 'services/app_bootstrap.dart';
import 'providers/jafari_prayer_time_controller.dart';
import 'providers/manual_alarm_provider.dart';
import 'package:quran_app/ad_manager/banner_ads.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
import 'package:quran_app/ad_manager/ad_manager_class.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // v1.1.0: Firebase, Remote Config, AdMob and notifications start right
  // after the first frame instead of blocking it (see AppBootstrap).
  WidgetsBinding.instance.addPostFrameCallback((_) => AppBootstrap.start());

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
            if (!prayerTimes.isLoading && prayerTimes.hasLocation) {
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
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
        title: 'Quran App',
        debugShowCheckedModeBanner: false,
        locale: settings.uiLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeResolutionCallback: (device, supported) {
          if (device != null) {
            for (final l in supported) {
              if (l.languageCode == device.languageCode) return l;
            }
          }
          return const Locale('en');
        },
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
      ),
    );
  }
}