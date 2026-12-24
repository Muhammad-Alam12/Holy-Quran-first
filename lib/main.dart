import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/i18n/app_translations.dart';
import 'core/i18n/app_locales.dart';
import 'core/i18n/l10n.dart';
import 'core/services/database_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/onboarding_service.dart';
import 'core/services/settings_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'features/alarms/custom_alarm_service.dart';
import 'features/calendar/calendar.dart';
import 'features/legal/legal_links.dart';
import 'features/library/library.dart';
import 'features/prayer/location_service.dart';
import 'features/prayer/prayer_service.dart';
import 'first/ad_manager/ad_manager_class.dart';
import 'first/ad_manager/banner_ads.dart';
import 'first/ad_manager/controller_ads.dart';
import 'first/app_bootstrap.dart';
import 'first/migration_v1x.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts used through GoogleFonts are bundled in assets/google_fonts/ (and
  // assets/fonts/ for Amiri); never download fonts at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  // v1.3.1: independent start-up work runs in parallel (it used to run one
  // step after another) while the native splash is on screen.
  // v1.5.0 (Android 15 edge-to-edge): draw behind transparent system
  // bars on every Android version; screens pad themselves with the insets.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final orientation = SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Must be checked before DatabaseService opens (and so creates) the file.
  final hadDatabase = OnboardingService.databaseExists();
  // v1.2.0: carry FIRST v1.0.x/v1.1.0 settings over before services read
  // them.
  await FirstMigration.run();

  final settings = SettingsService().init();
  final calendar = CalendarService().init();
  final notifications = NotificationService().init();
  Get.put<SettingsService>(await settings, permanent: true);
  final prefs = Get.find<SettingsService>().prefs;
  await Get.putAsync<OnboardingService>(
    () async =>
        OnboardingService(prefs).init(existingInstall: await hadDatabase),
    permanent: true,
  );
  await Get.putAsync<DatabaseService>(
    () => DatabaseService().init(),
    permanent: true,
  );
  Get.put<CalendarService>(await calendar, permanent: true);
  Get.put<LocationService>(LocationService().init(), permanent: true);
  Get.put<LibraryService>(LibraryService().init(), permanent: true);
  Get.put<NotificationService>(await notifications, permanent: true);
  Get.put<PrayerService>(PrayerService().init(), permanent: true);
  Get.put<CustomAlarmService>(CustomAlarmService().init(), permanent: true);
  // FIRST's ads (Firebase Realtime Database config + AdMob), as ChangeNotifiers.
  Get.put<BannerAdManager>(AdManager.bannerAdManager, permanent: true);
  Get.put<InterAdController>(InterAdController(), permanent: true);
  await orientation;

  // FIRST v1.1.0 deferred init: Firebase, ad config and the Mobile Ads SDK
  // start after the first frame instead of blocking it.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    AppBootstrap.start();
    // v1.5.0: keep the Firebase legal links for offline use.
    AppBootstrap.ready.then((_) => LegalLinks.remember());
  });

  runApp(const ShiaCompanionApp());

  // Location, permissions and alarm scheduling run after the first frame
  // so the app opens immediately.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void>.delayed(const Duration(milliseconds: 600), () async {
      await Get.find<PrayerService>().start();
      await Get.find<CustomAlarmService>().start();
    });
  });
}

class ShiaCompanionApp extends StatefulWidget {
  const ShiaCompanionApp({super.key});

  @override
  State<ShiaCompanionApp> createState() => _ShiaCompanionAppState();
}

class _ShiaCompanionAppState extends State<ShiaCompanionApp>
    with WidgetsBindingObserver {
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

  // FIRST: app-open ad when the app returns to the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdManager.appOpenAdManager.showAppOpenAdIfAvailable();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsService>();
    // Rebuilt when the language changes so the Urdu UI gets its own font
    // metrics; GetX switches the strings and the direction itself.
    return Obx(() {
      // v1.3.0: every right-to-left UI (ur, ar, fa) uses the Naskh face
      // and its taller line boxes.
      final urdu = settings.isRtl;
      settings.language.value; // rebuild on any language change
      // Reading the font choices here rebuilds the theme (and with it
      // every screen) the moment one changes in Settings.
      final typography = AppTypography.fromSettings();
      return GetMaterialApp(
        onGenerateTitle: (_) => L10n.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(urdu: urdu, typography: typography),
        darkTheme: AppTheme.dark(urdu: urdu, typography: typography),
        themeMode: settings.themeMode.value,
        translations: AppTranslations(),
        locale: settings.locale,
        fallbackLocale: AppLocales.english,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: InitialBinding(),
        // v1.3.1: a short branded splash, then the introduction on the first
        // launch or Home.
        // v1.5.0: transparent status / navigation bars with icons that
        // match the theme (screens with an AppBar set their own).
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: edgeToEdgeStyle(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        defaultTransition: Transition.cupertino,
      );
    });
  }
}

/// Transparent system bars for edge-to-edge drawing, with dark icons on the
/// light theme and light icons on the dark one.
SystemUiOverlayStyle edgeToEdgeStyle(Brightness theme) {
  final dark = theme == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    systemNavigationBarColor: const Color(0x00000000),
    systemNavigationBarContrastEnforced: false,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
    systemNavigationBarIconBrightness: dark
        ? Brightness.light
        : Brightness.dark,
  );
}
