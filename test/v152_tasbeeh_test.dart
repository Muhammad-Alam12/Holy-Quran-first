import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart' hide Step;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran_app/app/routes/app_routes.dart';
import 'package:quran_app/features/tasbeeh/tasbeeh_controller.dart';

import 'support/l10n_probe.dart';
import 'support/l10n_screens.dart';
import 'support/overflow_finder.dart';

/// v1.5.2: the compact tasbih screen. On a 360×780 and a 360×640 dp phone
/// the current dhikr, the counter, the Zahra steps (or target chips), the
/// controls and the stats fit without scrolling; the active dhikr text is
/// on screen and readable after starting every mode, in English and Urdu,
/// light and dark, at 100% and 130% text. With TASBIH_SHOTS_DIR set, the
/// start and mid-Zahra states are written there as PNGs.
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
      File(
        Platform.resolvedExecutable,
      ).parent.parent.parent.parent.parent.parent.path;
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// Reads the pixel colour of [p] (logical) from an RGBA image at [dpr].
Color _px(ByteData d, int w, Offset p, double dpr) {
  final x = (p.dx * dpr).round(), y = (p.dy * dpr).round();
  final i = (y * w + x) * 4;
  return Color.fromARGB(
    d.getUint8(i + 3),
    d.getUint8(i),
    d.getUint8(i + 1),
    d.getUint8(i + 2),
  );
}

Future<void> _boot(
  WidgetTester t, {
  required Size size,
  required String lang,
  required bool dark,
  double text = 1.0,
}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2.0;
  t.view.padding = const FakeViewPadding(top: 48, bottom: 32);
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  mockPlatform();
  await t.runAsync(() => bootAll(lang: lang));
  await t.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: probeApp(dark: dark),
    ),
  );
  await settleFor(t, frames: 20);
  await openRoute(t, AppRoutes.tasbeeh);
}

Future<void> _done(WidgetTester t) async {
  Get.closeAllSnackbars();
  await t.pump(const Duration(seconds: 1));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 4));
}

Future<void> _shot(WidgetTester t, String path) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('shot')),
  );
  await t.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Rect _screen(WidgetTester t) =>
    Offset.zero & (t.view.physicalSize / t.view.devicePixelRatio);

/// The active dhikr is found once, sits wholly on screen, and its text
/// colour stands out from the pixels behind it.
Future<void> _expectActiveVisible(WidgetTester t, String why) async {
  final c = Get.find<TasbeehController>();
  final d = c.dhikr;
  final key = d.arabic.isNotEmpty
      ? const Key('tasbeeh-active-arabic')
      : const Key('tasbeeh-active-name');
  final f = find.byKey(key);
  expect(f, findsOneWidget, reason: '$why: active dhikr missing');
  final r = t.getRect(f);
  final screen = _screen(t);
  expect(
    screen.contains(r.topLeft) &&
        screen.contains(r.bottomRight - const Offset(0.01, 0.01)),
    isTrue,
    reason: '$why: active dhikr at $r is off screen $screen',
  );
  if (d.arabic.isNotEmpty) {
    final txt = t.widget<Text>(f);
    expect(txt.data, d.arabic, reason: why);
  }
  // Contrast against the panel behind the text.
  final colour = DefaultTextStyle.of(
    t.element(f),
  ).style.merge(t.widget<Text>(f).style).color!;
  final boundary = t.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('shot')),
  );
  final panelRect = t.getRect(find.byKey(const Key('tasbeeh-dhikr-panel')));
  late ByteData data;
  late int w;
  await t.runAsync(() async {
    final img = await boundary.toImage(pixelRatio: 2.0);
    w = img.width;
    data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  // The panel's own colour beside the text, left and right of it.
  final r2 = t.getRect(f);
  for (final x in [panelRect.left + 8, panelRect.right - 8]) {
    final bg = _px(data, w, Offset(x, r2.center.dy), 2.0);
    expect(
      _contrast(colour, bg),
      greaterThan(4.5),
      reason: '$why: text $colour on $bg',
    );
  }
  // The translation line (English) or Urdu meaning is shown too.
  final urdu = Get.locale?.languageCode == 'ur';
  if (urdu && d.urdu.isNotEmpty) {
    expect(
      find.byKey(const Key('tasbeeh-active-meaning')),
      findsOneWidget,
      reason: why,
    );
  }
  if (!urdu && d.english.isNotEmpty) {
    expect(
      find.byKey(const Key('tasbeeh-active-meaning')),
      findsOneWidget,
      reason: why,
    );
  }
}

void main() {
  final outDir = Platform.environment['TASBIH_SHOTS_DIR'];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    WidgetsApp.debugAllowBannerOverride = false;
    await _loadFonts();
  });

  // Screenshots (and the same layout checks) of the start and mid-Zahra
  // states.
  for (final size in const [Size(360, 780), Size(360, 640)]) {
    for (final lang in const ['en', 'ur']) {
      for (final dark in const [false, true]) {
        for (final state in const ['start', 'midzahra']) {
          final v =
              '${size.height.toInt()}-$lang-${dark ? 'dark' : 'light'}-$state';
          testWidgets('v1.5.2 tasbih $v', (t) async {
            debugDisableShadows = false;
            try {
              await _body(t, size, lang, dark, state, v, outDir);
            } finally {
              debugDisableShadows = true;
            }
          });
        }
      }
    }
  }
  _modeTests();
}

Future<void> _body(
  WidgetTester t,
  Size size,
  String lang,
  bool dark,
  String state,
  String v,
  String? outDir,
) async {
  await _boot(t, size: size, lang: lang, dark: dark);
  final c = Get.find<TasbeehController>();
  c.select('fatima');
  if (state == 'midzahra') {
    for (var i = 0; i < 34 + 12; i++) {
      c.increment();
    }
    expect(c.step.value, 1);
  }
  await settleFor(t, frames: 16);
  if (outDir != null) await _shot(t, '$outDir/tasbih-$v.png');
  expect(t.takeException(), isNull, reason: v);
  expect(findOverflows(t), isEmpty, reason: v);
  await _expectActiveVisible(t, v);
  // The whole main screen fits: the stats row ends on screen.
  final stats = t.getRect(find.byKey(const Key('tasbeeh-today')));
  expect(stats.bottom, lessThanOrEqualTo(size.height), reason: v);
  final counter = t.getRect(find.byKey(const ValueKey('tasbeeh-counter')));
  expect(_screen(t).contains(counter.center), isTrue, reason: v);
  await _done(t);
}

void _modeTests() {
  // Every mode, at 100% and 130% text, at 360×640: after starting it the
  // active dhikr is visible, and nothing overflows.
  for (final text in const [1.0, 1.3]) {
    for (final lang in const ['en', 'ur']) {
      for (final dark in const [false, true]) {
        final v = '$lang-${dark ? 'dark' : 'light'}-${(text * 100).round()}%';
        testWidgets('v1.5.2 tasbih every mode shows its dhikr $v', (t) async {
          await _boot(
            t,
            size: const Size(360, 640),
            lang: lang,
            dark: dark,
            text: text,
          );
          final c = Get.find<TasbeehController>();
          await t.runAsync(
            () => c.addCustom('Salawat x', 'اللهم صل على محمد وآل محمد', 100),
          );
          await t.runAsync(() => c.addCustom('My own words', '', 33));
          await settleFor(t, frames: 6);
          for (final p in c.presets.toList()) {
            c.select(p.id);
            await settleFor(t, frames: 4);
            c.increment(); // start counting
            await settleFor(t, frames: 6);
            final why = '$v ${p.id}';
            expect(t.takeException(), isNull, reason: why);
            expect(findOverflows(t), isEmpty, reason: why);
            await _expectActiveVisible(t, why);
            if (p.multiStep) {
              for (var s = 1; s < p.steps.length; s++) {
                while (c.step.value < s) {
                  c.increment();
                }
                await settleFor(t, frames: 6);
                await _expectActiveVisible(t, '$why step $s');
                expect(findOverflows(t), isEmpty, reason: '$why step $s');
              }
            }
          }
          if (text == 1.0) {
            final stats = t.getRect(find.byKey(const Key('tasbeeh-today')));
            expect(stats.bottom, lessThanOrEqualTo(640), reason: v);
          }
          await _done(t);
        });
      }
    }
  }

  testWidgets('v1.5.2 active Zahra step label reads on its arch', (t) async {
    for (final dark in const [false, true]) {
      await _boot(t, size: const Size(360, 780), lang: 'en', dark: dark);
      final c = Get.find<TasbeehController>();
      c.select('fatima');
      for (var s = 0; s < 3; s++) {
        while (c.step.value < s) {
          c.increment();
        }
        await settleFor(t, frames: 6);
        final arch = find.byKey(Key('tasbeeh-step-$s'));
        final painter =
            t.widget<CustomPaint>(arch).painter
                as dynamic; // MihrabOutlinePainter
        final fill = painter.fill as Color;
        final label = t.widget<Text>(
          find.descendant(
            of: arch,
            matching: find.byKey(Key('tasbeeh-step-arabic-$s')),
          ),
        );
        expect(
          _contrast(label.style!.color!, fill),
          greaterThan(4.5),
          reason: 'dark=$dark step $s',
        );
      }
      await _done(t);
    }
  });
}
