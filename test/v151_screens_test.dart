import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Step;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran_app/app/routes/app_routes.dart';
import 'package:quran_app/features/calendar/jafari_calendar_controller.dart';
import 'package:quran_app/features/tasbeeh/tasbeeh_controller.dart';

import 'support/l10n_probe.dart';
import 'support/l10n_screens.dart';
import 'support/overflow_finder.dart';

/// v1.5.1 redesign review: the calendar, tasbih, qibla and the screens that
/// moved to the shared mihrab app bar, rendered with the real bundled fonts
/// at 360×800 dp in English (light), English (dark) and Urdu (RTL). Each
/// render must lay out without overflow or exception and in the right
/// direction. With V151_SCREENS_DIR set, every render is written there as
/// a PNG.
Future<void> _loadFonts() async {
  final manifest = <String, List<String>>{
    'AmiriQuran': ['assets/fonts/AmiriQuran-Regular.ttf'],
    'Amiri': ['assets/fonts/Amiri-Regular.ttf', 'assets/fonts/Amiri-Bold.ttf'],
    'NotoNaskhArabic': ['assets/fonts/NotoNaskhArabic.ttf'],
    'NotoNastaliqUrdu': ['assets/fonts/NotoNastaliqUrdu.ttf'],
    'Roboto': [
      'assets/fonts/Roboto-Regular.ttf',
      'assets/fonts/Roboto-Bold.ttf',
    ],
  };
  for (final e in manifest.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

void main() {
  const screensToRender = [
    'calendar',
    'calendar/day-dialog',
    'calendar/adjust-sheet',
    'calendar/event-expanded',
    'tasbeeh',
    'tasbeeh/fatima-progress',
    'tasbeeh/custom-list',
    'qibla',
    'qibla/no-location',
    'prayer-times',
    'prayer-settings',
    'amal-months',
    'amal-month/7',
    'amal-entry/amal.07.raghaib',
    'masumeen',
    'library',
    'nahj',
    'library-saved',
    'quran-bookmarks',
    'alarms/list',
    'search',
    'ai-chat',
    'typography',
    'about',
    'privacy',
  ];
  const variants = [('en', false), ('en', true), ('ur', false)];
  const size = Size(360, 800);
  final all = <String, Step>{
    for (final (n, s) in screens()) n: s,
    'calendar/adjust-sheet': (t) async {
      await openRoute(t, AppRoutes.calendar);
      await t.tap(find.byKey(const Key('calendar-hijri-adjust')));
      await settleFor(t, frames: 16);
      expect(find.byKey(const Key('hijri-adjust-sheet')), findsOneWidget);
    },
    'calendar/event-expanded': (t) async {
      await openRoute(t, AppRoutes.calendar);
      Get.find<JafariCalendarController>().toggle(0);
      await settleFor(t, frames: 12);
      await t.drag(find.byType(Scrollable).at(1), const Offset(0, -520));
      await settleFor(t, frames: 12);
    },
    'tasbeeh/fatima-progress': (t) async {
      await openRoute(t, AppRoutes.tasbeeh);
      final c = Get.find<TasbeehController>();
      c.select('fatima');
      for (var i = 0; i < 40; i++) {
        c.increment();
      }
      await settleFor(t, frames: 12);
    },
    'tasbeeh/custom-list': (t) async {
      await openRoute(t, AppRoutes.tasbeeh);
      final c = Get.find<TasbeehController>();
      await t.runAsync(() => c.addCustom('Salawat', 'اللهم صل على محمد وآل محمد', 100));
      await settleFor(t, frames: 8);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await settleFor(t, frames: 12);
    },
    'tasbeeh': (t) => openRoute(t, AppRoutes.tasbeeh),
    'search': (t) => openRoute(t, AppRoutes.search),
    'ai-chat': (t) => openRoute(t, AppRoutes.aiChat),
  };
  final outDir = Platform.environment['V151_SCREENS_DIR'];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    WidgetsApp.debugAllowBannerOverride = false;
    await _loadFonts();
  });

  for (final (lang, dark) in variants) {
    final variant = '$lang-${dark ? 'dark' : 'light'}';
    for (final name in screensToRender) {
      testWidgets('v1.5.1 render $variant: $name', (t) async {
        t.view.physicalSize = size * 2;
        t.view.devicePixelRatio = 2.0;
        addTearDown(t.view.reset);
        debugDisableShadows = false;
        mockPlatform();
        await t.runAsync(() => bootAll(lang: lang));
        await t.pumpWidget(
          RepaintBoundary(
            key: const Key('shot'),
            child: probeApp(dark: dark),
          ),
        );
        await settleFor(t, frames: 20);
        await all[name]!(t);
        await settleFor(t, frames: 16);
        expect(t.takeException(), isNull, reason: '$variant $name');
        expect(findOverflows(t), isEmpty, reason: '$variant $name');
        final scaffold = find.byType(Scaffold).last;
        expect(
          Directionality.of(t.element(scaffold)),
          lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
        );
        if (outDir != null) {
          final boundary = t.renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('shot')),
          );
          await t.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2.0);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              '$outDir/${name.replaceAll('/', '_')}-$variant.png',
            );
            file.parent.createSync(recursive: true);
            file.writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        Get.closeAllSnackbars();
        await t.pump(const Duration(seconds: 1));
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 4));
        debugDisableShadows = true;
      });
    }
  }
}
