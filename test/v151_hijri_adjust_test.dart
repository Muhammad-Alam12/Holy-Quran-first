import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran_app/app/routes/app_routes.dart';
import 'package:quran_app/core/constants/storage_keys.dart';
import 'package:quran_app/core/i18n/strings_v151.dart';
import 'package:quran_app/core/services/settings_service.dart';
import 'package:quran_app/core/utils/hijri_region.dart';
import 'package:quran_app/core/utils/hijri_utils.dart';
import 'package:quran_app/features/amal/amal_pages.dart';
import 'package:quran_app/features/calendar/calendar.dart';
import 'package:quran_app/features/calendar/hijri_adjust_control.dart';
import 'package:quran_app/features/calendar/jafari_calendar_controller.dart';
import 'package:quran_app/features/home/presentation/controllers/home_controller.dart';
import 'package:quran_app/features/prayer/location_service.dart';
import 'package:quran_app/features/prayer/prayer_service.dart';
import 'package:quran_app/features/tasbeeh/tasbeeh_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/l10n_probe.dart';

/// v1.5.1: automatic (regional) Hijri adjustment, ported behaviour from
/// SECOND's manual -2..+2 setting plus a regional default (Pakistan,
/// India, Bangladesh, Sri Lanka, Nepal: -1 day) and the optional remote
/// override from the Realtime Database config.
///
/// CI runs this file three times: the runner's clock (UTC), TZ=America/
/// New_York and TZ=Asia/Karachi; the "real clock" test checks the value
/// for the zone it runs in.
void main() {
  const karachi = Duration(hours: 5);
  const newYork = Duration(hours: -5);

  tearDown(() {
    SettingsService.tzOffsetOf = () => DateTime.now().timeZoneOffset;
    SettingsService.localeCountryOf = () => 'US';
  });

  group('HijriRegion.detectCountry', () {
    test('saved location wins (Lahore, Karbala, New York)', () {
      expect(
        HijriRegion.detectCountry(lat: 31.52, lng: 74.36, tzOffset: newYork),
        'PK',
      );
      expect(HijriRegion.detectCountry(lat: 32.6, lng: 44.02), 'IQ');
      expect(
        HijriRegion.detectCountry(
          lat: 40.71,
          lng: -74.0,
          tzOffset: karachi,
          localeCountry: 'PK',
        ),
        'US',
      );
    });

    test('time zone: +5:00 Pakistan even with an en_US phone', () {
      expect(
        HijriRegion.detectCountry(tzOffset: karachi, localeCountry: 'US'),
        'PK',
      );
      expect(
        HijriRegion.detectCountry(tzOffset: karachi, localeCountry: 'UZ'),
        'UZ',
      );
      expect(
        HijriRegion.detectCountry(
          tzOffset: const Duration(hours: 5, minutes: 30),
        ),
        'IN',
      );
      expect(
        HijriRegion.detectCountry(
          tzOffset: const Duration(hours: 5, minutes: 30),
          localeCountry: 'lk',
        ),
        'LK',
      );
      expect(
        HijriRegion.detectCountry(
          tzOffset: const Duration(hours: 5, minutes: 45),
        ),
        'NP',
      );
      expect(
        HijriRegion.detectCountry(tzOffset: const Duration(hours: 6)),
        'BD',
      );
    });

    test('other zones: the phone region, else unknown', () {
      expect(
        HijriRegion.detectCountry(tzOffset: newYork, localeCountry: 'US'),
        'US',
      );
      expect(
        HijriRegion.detectCountry(
          tzOffset: const Duration(hours: 3),
          localeCountry: 'IQ',
        ),
        'IQ',
      );
      expect(HijriRegion.detectCountry(tzOffset: Duration.zero), isNull);
    });
  });

  group('HijriRegion.autoOffset / parseRemote', () {
    test('built-in defaults', () {
      for (final c in ['PK', 'IN', 'BD', 'LK', 'NP']) {
        expect(HijriRegion.autoOffset(c), -1, reason: c);
      }
      for (final c in ['US', 'IQ', 'IR', 'SA', 'GB', null]) {
        expect(HijriRegion.autoOffset(c), 0, reason: '$c');
      }
    });

    test('remote override: int for all, map per country with default', () {
      final all = HijriRegion.parseRemote(1);
      expect(HijriRegion.autoOffset('PK', remote: all), 1);
      expect(HijriRegion.autoOffset('US', remote: all), 1);
      final map = HijriRegion.parseRemote({'pk': -2, 'default': '0', 'x': 'a'});
      expect(map, {'PK': -2, 'default': 0});
      expect(HijriRegion.autoOffset('PK', remote: map), -2);
      expect(HijriRegion.autoOffset('IN', remote: map), 0);
      final noDefault = HijriRegion.parseRemote({'IR': -1});
      expect(HijriRegion.autoOffset('IR', remote: noDefault), -1);
      expect(HijriRegion.autoOffset('PK', remote: noDefault), -1);
      expect(HijriRegion.autoOffset('US', remote: noDefault), 0);
      expect(HijriRegion.parseRemote('"-1"'), {'default': -1});
      expect(HijriRegion.parseRemote('{"PK": 5}'), {'PK': 2});
      expect(HijriRegion.parseRemote(null), isNull);
      expect(HijriRegion.parseRemote('junk'), isNull);
    });
  });

  group('SettingsService', () {
    Future<SettingsService> boot(
      Map<String, Object> prefs, {
      Duration tz = karachi,
      String? locale = 'US',
    }) async {
      SettingsService.tzOffsetOf = () => tz;
      SettingsService.localeCountryOf = () => locale;
      SharedPreferences.setMockInitialValues(prefs);
      return SettingsService().init();
    }

    test('fresh install in Pakistan: automatic, -1 day', () async {
      final s = await boot({});
      expect(s.hijriAuto.value, isTrue);
      expect(s.hijriRegion.value, 'PK');
      expect(s.hijriAdjustment.value, -1);
    });

    test('fresh install in New York: automatic, 0', () async {
      final s = await boot({}, tz: newYork);
      expect(s.hijriAuto.value, isTrue);
      expect(s.hijriRegion.value, 'US');
      expect(s.hijriAdjustment.value, 0);
    });

    test('update keeps a manual value chosen before (no data loss)', () async {
      final s = await boot({StorageKeys.hijriAdjustment: 1});
      expect(s.hijriAuto.value, isFalse);
      expect(s.hijriAdjustment.value, 1);
      // Even an explicit 0 chosen by hand stays manual.
      final z = await boot({StorageKeys.hijriAdjustment: 0});
      expect(z.hijriAuto.value, isFalse);
      expect(z.hijriAdjustment.value, 0);
    });

    test(
      'a manual step turns automatic off; automatic can come back',
      () async {
        final s = await boot({});
        await s.setHijriAdjustment(s.hijriAdjustment.value - 1);
        expect(s.hijriAuto.value, isFalse);
        expect(s.hijriAdjustment.value, -2);
        expect(s.prefs.getInt(StorageKeys.hijriAdjustment), -2);
        expect(s.prefs.getBool(StorageKeys.hijriAdjustmentAuto), isFalse);
        await s.setHijriAdjustment(9);
        expect(s.hijriAdjustment.value, 2);
        await s.setHijriAuto(true);
        expect(s.hijriAdjustment.value, -1);
        expect(s.hijriManual.value, 2);
        await s.setHijriAuto(false);
        expect(s.hijriAdjustment.value, 2);
      },
    );

    test('remote override is cached and only changes automatic', () async {
      final s = await boot({});
      await s.setHijriRemote({'PK': 0});
      expect(s.hijriAdjustment.value, 0);
      // Next launch, offline: the cached value still applies.
      final again = await boot({
        StorageKeys.hijriRemote: s.prefs.getString(StorageKeys.hijriRemote)!,
      });
      expect(again.hijriAdjustment.value, 0);
      await again.setHijriRemote(null);
      expect(again.hijriAdjustment.value, -1);
      final manual = await boot({
        StorageKeys.hijriAdjustment: 1,
        StorageKeys.hijriRemote: '{"default": -2}',
      });
      expect(manual.hijriAdjustment.value, 1);
    });

    test(
      'real clock of this test run (TZ=${Platform.environment['TZ']})',
      () async {
        SettingsService.localeCountryOf = () => 'US';
        SharedPreferences.setMockInitialValues({});
        final s = await SettingsService().init();
        final off = DateTime.now().timeZoneOffset;
        final expected = off == karachi ? -1 : 0;
        expect(s.hijriAdjustment.value, expected, reason: 'offset $off');
        if (Platform.environment['TZ'] == 'Asia/Karachi') {
          expect(s.hijriRegion.value, 'PK');
          expect(s.hijriAdjustment.value, -1);
        }
        if (Platform.environment['TZ'] == 'America/New_York') {
          expect(s.hijriRegion.value, 'US');
          expect(s.hijriAdjustment.value, 0);
        }
        // Today's Hijri date moves with the adjustment by whole days.
        final h0 = HijriUtils.fromGregorian(DateTime.now());
        final h = HijriUtils.fromGregorian(
          DateTime.now(),
          adjustment: s.hijriAdjustment.value,
        );
        final g0 = HijriUtils.toGregorian(h0.hYear, h0.hMonth, h0.hDay);
        final g = HijriUtils.toGregorian(h.hYear, h.hMonth, h.hDay);
        expect(HijriUtils.daysBetween(g, g0), -s.hijriAdjustment.value);
      },
    );
  });

  group('one adjustment everywhere', () {
    testWidgets('home, calendar, events countdown, a\'mal, notifications', (
      t,
    ) async {
      SettingsService.localeCountryOf = () => 'US';
      mockPlatform();
      // bootAll saves Rawalpindi: Pakistan by location, whatever the TZ.
      await t.runAsync(() => bootAll(lang: 'en'));
      final s = Get.find<SettingsService>();
      expect(s.hijriAuto.value, isTrue);
      expect(s.hijriRegion.value, 'PK');
      expect(s.hijriAdjustment.value, -1);
      await t.pumpWidget(probeApp());
      await settleFor(t, frames: 10);

      void checkAll(int adj) {
        final now = DateTime.now();
        final h = HijriUtils.fromGregorian(now, adjustment: adj);
        final home = Get.isRegistered<HomeController>()
            ? Get.find<HomeController>()
            : Get.put(HomeController());
        expect(
          [home.hijri.value.hDay, home.hijri.value.hMonth],
          [h.hDay, h.hMonth],
          reason: 'home header / dial, adj $adj',
        );
        final cal = Get.find<CalendarService>();
        final up = cal.upcoming(h, count: 1, adjustment: adj);
        expect(home.nextOccasion.value?.daysLeft, up.first.$2);
        expect(currentHijriMonth(), h.hMonth, reason: 'a\'mal');
        final cc = Get.isRegistered<JafariCalendarController>()
            ? Get.find<JafariCalendarController>()
            : Get.put(JafariCalendarController());
        expect([cc.today.month, cc.today.day], [h.hMonth, h.hDay]);
        // Occasion notifications land on the adjusted Gregorian day.
        final ps = Get.find<PrayerService>();
        final planned = ps.plan();
        for (final p in planned.where((p) => p.id >= 6000 && p.id < 7000)) {
          final ph = HijriUtils.fromGregorian(p.when, adjustment: adj);
          final evs = cal.on(ph.hMonth, ph.hDay);
          expect(
            evs.any((e) => p.title.contains(e.title)),
            isTrue,
            reason: '${p.title} on ${p.when}',
          );
        }
      }

      checkAll(-1);
      // Manual +1 via the control's + button (twice from -1).
      Get.toNamed(AppRoutes.settings);
      await settleFor(t, frames: 4);
      await s.setHijriAdjustment(1);
      await settleFor(t, frames: 4);
      checkAll(1);
      // Moving the location to New York with automatic on: 0.
      await s.setHijriAuto(true);
      await t.runAsync(
        () => Get.find<LocationService>().save(40.71, -74.0, 'New York'),
      );
      await settleFor(t, frames: 4);
      expect(s.hijriRegion.value, 'US');
      checkAll(0);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
    });

    testWidgets('the control: switch and steps', (t) async {
      SettingsService.localeCountryOf = () => 'US';
      mockPlatform();
      await t.runAsync(() => bootAll(lang: 'en'));
      final s = Get.find<SettingsService>();
      await t.pumpWidget(probeApp());
      await settleFor(t, frames: 6);
      Get.to(
        () => const Scaffold(
          body: SingleChildScrollView(child: HijriAdjustControl()),
        ),
      );
      await settleFor(t, frames: 8);
      expect(find.byKey(const Key('hijri-auto')), findsOneWidget);
      expect(find.text('-1'), findsOneWidget);
      expect(find.textContaining('Pakistan'), findsOneWidget);
      await t.tap(find.byKey(const Key('hijri-plus')));
      await settleFor(t, frames: 4);
      expect(s.hijriAuto.value, isFalse);
      expect(s.hijriAdjustment.value, 0);
      await t.tap(find.byKey(const Key('hijri-auto')));
      await settleFor(t, frames: 4);
      expect(s.hijriAuto.value, isTrue);
      expect(s.hijriAdjustment.value, -1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
    });
  });

  group('v1.5.1 redesign', () {
    test('strings_v151: every key in all 10 non-English UI languages', () {
      const langs = [
        'ur',
        'ar',
        'fa',
        'hi',
        'bn',
        'id',
        'tr',
        'fr',
        'es',
        'ml',
      ];
      expect(stringsV151.keys.toSet(), langs.toSet());
      final keys = stringsV151['ur']!.keys.toSet();
      for (final k in [
        'Automatic (by region)',
        'Region not detected: calculated date',
        '@region · @days',
        '@n day',
        '@n days',
        'Automatic',
        'Manual',
      ]) {
        expect(keys, contains(k));
      }
      for (final l in langs) {
        final m = stringsV151[l]!;
        expect(m.keys.toSet(), keys, reason: l);
        for (final e in m.entries) {
          expect(e.value.trim(), isNotEmpty, reason: '$l ${e.key}');
          for (final ph in RegExp(r'@\w+').allMatches(e.key)) {
            expect(e.value, contains(ph.group(0)), reason: '$l ${e.key}');
          }
        }
      }
    });

    test('day labels keep the sign left-to-right', () {
      Get.locale = const Locale('ur', 'PK');
      expect(hijriDaysLabel(-1), contains('\u2066−1\u2069'));
      expect(hijriDaysLabel(2), contains('\u2066+2\u2069'));
      Get.locale = const Locale('en', 'US');
    });

    testWidgets('calendar: the adjustment button opens the sheet', (t) async {
      SettingsService.localeCountryOf = () => 'US';
      mockPlatform();
      await t.runAsync(() => bootAll(lang: 'en'));
      await t.pumpWidget(probeApp());
      await settleFor(t, frames: 6);
      Get.toNamed(AppRoutes.calendar);
      await settleFor(t, frames: 16);
      expect(find.text('Jafari Islamic Calendar'), findsOneWidget);
      // Rawalpindi: automatic -1, shown on the month panel.
      expect(find.byKey(const Key('calendar-adjust-pill')), findsOneWidget);
      await t.tap(find.byKey(const Key('calendar-hijri-adjust')));
      await settleFor(t, frames: 12);
      expect(find.byKey(const Key('hijri-adjust-sheet')), findsOneWidget);
      await t.tap(find.byKey(const Key('hijri-plus')).last);
      await settleFor(t, frames: 6);
      expect(Get.find<SettingsService>().hijriAdjustment.value, 0);
      expect(find.byKey(const Key('calendar-adjust-pill')), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
    });

    test('tasbih sound: off by default, saved under tasbeeh_sound', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = TasbeehController(prefs: prefs, hapticsEnabled: false)
        ..onInit();
      expect(c.sound.value, isFalse);
      c.setSound(true);
      expect(prefs.getBool(TasbeehController.soundKey), isTrue);
      expect(TasbeehController.soundKey, 'tasbeeh_sound');
      final again = TasbeehController(prefs: prefs, hapticsEnabled: false)
        ..onInit();
      expect(again.sound.value, isTrue);
    });
  });
}
