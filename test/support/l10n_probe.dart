import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/app/routes/app_pages.dart';
import 'package:quran_app/app/routes/app_routes.dart';
import 'package:quran_app/core/constants/quran_translations.dart';
import 'package:quran_app/core/i18n/app_locales.dart';
import 'package:quran_app/core/i18n/app_translations.dart';
import 'package:quran_app/features/ai_chat/groq_service.dart';
import 'package:quran_app/core/services/database_service.dart';
import 'package:quran_app/core/services/settings_service.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/features/calendar/calendar.dart';
import 'package:quran_app/features/duas/data/dua_repository.dart';
import 'package:quran_app/features/duas/presentation/controllers/duas_controller.dart';
import 'package:quran_app/features/library/library.dart';
import 'package:quran_app/features/prayer/location_service.dart';
import 'package:quran_app/features/prayer/prayer_pages.dart';
import 'package:quran_app/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:quran_app/features/quran/data/datasources/quran_text_service.dart';
import 'package:quran_app/features/quran/data/datasources/quran_user_datasource.dart';
import 'package:quran_app/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:quran_app/features/quran/domain/entities/ayah_bookmark.dart';
import 'package:quran_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:quran_app/features/quran/presentation/controllers/quran_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:quran_app/first/ad_manager/banner_ads.dart';
import 'package:quran_app/first/ad_manager/controller_ads.dart';

/// In-memory bookmarks so Quran screens run without SQLite in tests.
class MemoryUserDataSource extends QuranUserDataSource {
  MemoryUserDataSource(SharedPreferences prefs)
    : super(database: DatabaseService(), prefs: prefs);
  final _bm = <AyahBookmark>[];

  @override
  Future<List<AyahBookmark>> getBookmarks() async => List.of(_bm);

  @override
  Future<void> addBookmark(int surahId, int ayahId) async => _bm.add(
    AyahBookmark(surahId: surahId, ayahId: ayahId, createdAt: DateTime.now()),
  );

  @override
  Future<void> removeBookmark(int surahId, int ayahId) async =>
      _bm.removeWhere((b) => b.surahId == surahId && b.ayahId == ayahId);
}

const _sensors = 'dev.fluttercommunity.plus/sensors';

void mockPlatform() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
    const MethodChannel('$_sensors/method'),
    (_) async => null,
  );
  m.setMockMethodCallHandler(
    const MethodChannel('shia_companion/geomag'),
    (_) async => 2.0,
  );
  for (final (name, values) in [
    ('accelerometer', [0.0, 0.0, 9.8]),
    ('magnetometer', [0.0, 30.0, -40.0]),
  ]) {
    m.setMockStreamHandler(
      EventChannel('$_sensors/$name'),
      MockStreamHandler.inline(
        onListen: (args, sink) {
          for (var i = 0; i < 5; i++) {
            sink.success([...values, 0.0]);
          }
        },
      ),
    );
  }
}

/// Boots every service the screens need (no SQLite, no notifications).
Future<void> bootAll({String lang = 'ur', bool withLocation = true}) async {
  Get.reset();
  Get.testMode = true;
  // Cached asset futures from an earlier test's fake-async zone never
  // complete in the next test.
  rootBundle.clear();
  QuranTextService.instance.resetCache();
  SharedPreferences.setMockInitialValues({'app_language': lang});
  await Get.putAsync<SettingsService>(() => SettingsService().init());
  final s = Get.find<SettingsService>();
  await Get.putAsync<CalendarService>(() => CalendarService().init());
  Get.put(LocationService().init());
  Get.put(LibraryService().init());
  Get.put<QuranLocalDataSource>(QuranLocalDataSource(), permanent: true);
  Get.put<QuranUserDataSource>(MemoryUserDataSource(s.prefs), permanent: true);
  Get.put<QuranRepository>(
    QuranRepositoryImpl(
      local: Get.find<QuranLocalDataSource>(),
      user: Get.find<QuranUserDataSource>(),
    ),
    permanent: true,
  );
  Get.put<QuranController>(QuranController(), permanent: true);
  Get.put(DuaRepository(prefs: s.prefs), permanent: true);
  Get.put(DuasController(Get.find<DuaRepository>()), permanent: true);
  // FIRST's Home/Calendar ad hooks. No ad unit ids are configured in tests,
  // so nothing is loaded.
  Get.put<BannerAdManager>(BannerAdManager(), permanent: true);
  Get.put<InterAdController>(InterAdController(), permanent: true);
  prayerService();
  if (withLocation) {
    await Get.find<LocationService>().save(33.5651, 73.0169, 'Rawalpindi');
  }
}

/// The app's routes on the real themes. [dark] shows the dark theme.
/// Font choices are read when the theme is built, like the real app.
Widget probeApp({bool dark = false}) {
  final s = Get.find<SettingsService>();
  return GetMaterialApp(
    translations: AppTranslations(),
    locale: s.locale,
    fallbackLocale: const Locale('en', 'US'),
    supportedLocales: const [Locale('en', 'US'), Locale('ur', 'PK')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light(urdu: s.isUrdu),
    darkTheme: AppTheme.dark(urdu: s.isUrdu),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    initialRoute: AppRoutes.home,
    getPages: AppPages.pages,
  );
}

Future<void> settleFor(WidgetTester t, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await t.pump(const Duration(milliseconds: 60));
  }
}

/// Every string currently on screen: Text/RichText/EditableText, input
/// hints and labels, and tooltips.
List<String> visibleStrings(WidgetTester t) {
  final out = <String>[];
  for (final e in find.byWidgetPredicate((_) => true).evaluate()) {
    final w = e.widget;
    if (w is RichText) {
      out.add(w.text.toPlainText());
    } else if (w is EditableText) {
      out.add(w.controller.text);
    } else if (w is Tooltip && w.message != null) {
      out.add(w.message!);
    }
  }
  return out;
}

final _latin = RegExp(r'[A-Za-z][A-Za-z0-9]+');

/// Words allowed in the Urdu UI: units, Latin-only brand/site names the
/// sources are known by, and short technical tokens.
const _urduLatinAllowBase = <String>{
  // The language selector names English in English (and Urdu as اردو).
  'EN',
  'English',
  // Licence / data-set names that are only written in Latin script.
  'CC0',
  'MIT',
  'Tanzil',
  'KFGQPC',
  // v1.4: the AI provider's brand name and its API key (Ask Noor).
  'Groq',
  'API',
  // v1.2.0: "AI" stays Latin in the Urdu UI ("AI گائیڈ", the AI guide).
  'AI',
  // v1.2.0: product, service and font names that tool/l10n/translate.py
  // keeps in Latin on purpose (privacy / disclaimer / about pages).
  'Google', 'AdMob', 'Firebase', 'Ask', 'Noor', 'SIL',
  'Amiri', 'Noto', 'Gulzar', 'Scheherazade', 'New', 'Roboto', 'Inter',
  'Poppins', 'Lato', 'Merriweather', 'Playfair', 'Display',
  // Settings > Fonts & text size previews the English font with this
  // English sentence on purpose (TypographyPreview.english).
  'In', 'the', 'name', 'of', 'Allah', 'Most', 'Merciful',
  'Compassionate',
};

/// v1.2.0: names and references that are correctly written in Latin script
/// whatever the UI language. Split with [_latin] so that names with
/// non-ASCII letters (Türkçe, Français, García, İşleri) yield the same
/// fragments the leak check sees.
const _latinNamePhrases = <String>[
  // Language names in their own script (language selector, Quran
  // translation picker): Bahasa Indonesia, Türkçe, Français, Español, ...
  'Bahasa Indonesia', 'Türkçe', 'Français', 'Español', 'Svenska',
  // Groq key setup guide: the key hint and the console page names the
  // user has to find ("API Keys", console.groq.com/keys).
  GroqService.keyHint, 'API Keys', 'keys', 'console',
  // AI model display names (brand names).
  'GPT OSS', 'Qwen', 'Llama',
  // v1.2.0: book and name transliterations translate.py protects.
  'Sahifa Sajjadiya', 'Nahj al-Balagha', 'al-Kafi', 'Masumeen',
];

final Set<String> urduLatinAllow = <String>{
  ..._urduLatinAllowBase,
  for (final p in [
    ..._latinNamePhrases,
    for (final l in AppLocales.languages) l.nativeName,
    // Quran translator names as Tanzil credits them.
    for (final t in QuranTranslations.all) ...[t.languageName, t.translator],
    for (final m in GroqService.models.values) m.split('(').first,
  ])
    ..._latin.allMatches(p).map((m) => m.group(0)!),
};

/// Latin words still visible, with the strings they appear in.
List<String> latinLeaks(
  Iterable<String> strings, {
  Set<String>? allow,
}) {
  final allowed = allow ?? urduLatinAllow;
  final out = <String>{};
  for (final s in strings) {
    // URLs and e-mail-like tokens are references, not UI text.
    final cleaned = s
        .replaceAll(RegExp(r'https?://\S+'), '')
        .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '')
        .replaceAll(
            RegExp(r'\b[\w.-]+\.(org|net|com|co|app|pro)\b(/[\w./-]*)?'), '');
    final words = _latin.allMatches(cleaned).map((m) => m.group(0)!);
    if (words.any((w) => !allowed.contains(w))) out.add(s);
  }
  return out.toList();
}
