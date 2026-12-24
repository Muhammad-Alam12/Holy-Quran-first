import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran_app/app/routes/app_routes.dart';
import 'package:quran_app/core/services/settings_service.dart';
import 'package:quran_app/core/utils/hijri_utils.dart';
import 'package:quran_app/features/amal/amal_data.dart';
import 'package:quran_app/features/amal/amal_pages.dart';
import 'package:quran_app/features/calendar/calendar.dart';
import 'package:quran_app/features/calendar/jafari_calendar_controller.dart';

import 'support/l10n_probe.dart';

/// v1.5.0 calendar checks for 1448 AH.
///
/// Reference (verified 2026-12-24): api.aladhan.com gToH / hToG (Umm
/// al-Qura / HJCoSA): 24 Dec 2026 = 15 Rajab 1448. Pakistan's Central
/// Ruet-e-Hilal Committee began Rajab 1448 on Fri 11 Dec 2026 (one day
/// after Umm al-Qura), so in Pakistan 24 Dec 2026 = 14 Rajab, i.e. the
/// app's Hijri adjustment set to -1.
void main() {
  DateTime d(int y, int m, int day) => DateTime(y, m, day);

  group('Hijri conversion (Umm al-Qura, adjustment 0)', () {
    test('Thursday 24 Dec 2026 is 15 Rajab 1448', () {
      final h = HijriUtils.fromGregorian(d(2026, 12, 24));
      expect([h.hDay, h.hMonth, h.hYear], [15, 7, 1448]);
    });

    test('Pakistan moon sighting (adjustment -1): 14 Rajab 1448', () {
      final h = HijriUtils.fromGregorian(d(2026, 12, 24), adjustment: -1);
      expect([h.hDay, h.hMonth, h.hYear], [14, 7, 1448]);
      // 1 Rajab 1448 was Friday 11 Dec 2026 in Pakistan.
      final first = HijriUtils.fromGregorian(d(2026, 12, 11), adjustment: -1);
      expect([first.hDay, first.hMonth], [1, 7]);
    });

    // (hijri y, m, d) -> Gregorian, as api.aladhan.com hToG gives them.
    final events = <String, ((int, int, int), DateTime)>{
      '13 Rajab (birth of Imam Ali)': ((1448, 7, 13), d(2026, 12, 22)),
      '25 Rajab (shahadat of Imam Musa al-Kazim)': (
        (1448, 7, 25),
        d(2027, 1, 3),
      ),
      '27 Rajab (Eid al-Mab\'ath)': ((1448, 7, 27), d(2027, 1, 5)),
      '13 Sha\'ban': ((1448, 8, 13), d(2027, 1, 21)),
      '15 Sha\'ban (birth of Imam al-Mahdi)': ((1448, 8, 15), d(2027, 1, 23)),
      '1 Ramadan': ((1448, 9, 1), d(2027, 2, 8)),
      '19 Ramadan': ((1448, 9, 19), d(2027, 2, 26)),
      '21 Ramadan (shahadat of Imam Ali)': ((1448, 9, 21), d(2027, 2, 28)),
      '1 Shawwal (Eid al-Fitr)': ((1448, 10, 1), d(2027, 3, 9)),
      '18 Dhu al-Hijjah (Ghadir)': ((1448, 12, 18), d(2027, 5, 24)),
      '10 Muharram 1449 (Ashura)': ((1449, 1, 10), d(2027, 6, 15)),
    };
    for (final e in events.entries) {
      test('${e.key} -> ${e.value.$2.toIso8601String().substring(0, 10)}', () {
        final ((y, m, day), g) = e.value;
        expect(HijriUtils.toGregorian(y, m, day), g);
        // Pakistan (-1): every date one day later.
        expect(
          HijriUtils.toGregorian(y, m, day, adjustment: -1),
          DateTime(g.year, g.month, g.day + 1),
        );
        // And back again.
        final h = HijriUtils.fromGregorian(g);
        expect([h.hYear, h.hMonth, h.hDay], [y, m, day]);
      });
    }
  });

  group('calendar-day arithmetic (DST-safe)', () {
    test('daysBetween counts calendar days', () {
      expect(HijriUtils.daysBetween(d(2027, 3, 13), d(2027, 3, 15)), 2);
      expect(HijriUtils.daysBetween(d(2027, 3, 27), d(2027, 3, 29)), 2);
      expect(HijriUtils.daysBetween(d(2027, 11, 6), d(2027, 11, 8)), 2);
      expect(HijriUtils.daysBetween(d(2026, 12, 24), d(2027, 1, 3)), 10);
    });

    test('adjustment shifts by whole days across a DST change', () {
      // 14 Mar 2027 (US) / 28 Mar 2027 (EU): the old Duration(days: n)
      // arithmetic landed on the previous day in those time zones.
      for (final g in [d(2027, 3, 15), d(2027, 3, 29), d(2027, 11, 8)]) {
        final base = HijriUtils.fromGregorian(g);
        final minus = HijriUtils.fromGregorian(g, adjustment: -1);
        final prev = HijriUtils.fromGregorian(
          DateTime(g.year, g.month, g.day - 1),
        );
        expect([minus.hMonth, minus.hDay], [prev.hMonth, prev.hDay]);
        expect(base.hDay == minus.hDay, isFalse);
      }
    });
  });

  group('events', () {
    late CalendarService cal;
    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      cal = await CalendarService().init();
    });

    test('event table has the Rajab / Sha\'ban / Muharram occasions', () {
      bool has(int m, int day, String word) =>
          cal.on(m, day).any((e) => e.titleEn.contains(word));
      expect(has(7, 13, 'Ali'), isTrue);
      expect(has(7, 25, 'Kazim'), isTrue);
      expect(has(7, 27, 'Mab'), isTrue);
      expect(has(8, 15, 'Mahdi'), isTrue);
      expect(has(1, 10, 'Ashura'), isTrue);
    });

    test('next event from 24 Dec 2026 (15 Rajab): 25 Rajab in 10 days', () {
      final now = d(2026, 12, 24);
      final today = HijriUtils.fromGregorian(now);
      final up = cal.upcoming(today, count: 3, now: now);
      final kazim = up.firstWhere((u) => u.$1.titleEn.contains('Kazim'));
      expect(kazim.$2, 10);
      // Pakistan (-1): 14 Rajab today, 25 Rajab on Monday 4 Jan 2027.
      final pk = HijriUtils.fromGregorian(now, adjustment: -1);
      final upPk = cal.upcoming(pk, count: 4, adjustment: -1, now: now);
      final kazimPk = upPk.firstWhere((u) => u.$1.titleEn.contains('Kazim'));
      expect(kazimPk.$2, 11);
    });
  });

  testWidgets('Calendar month view renders Rajab 1448 with its events', (
    t,
  ) async {
    mockPlatform();
    await t.runAsync(() => bootAll(lang: 'en'));
    await t.pumpWidget(probeApp());
    await settleFor(t, frames: 10);
    Get.toNamed(AppRoutes.calendar);
    await settleFor(t, frames: 16);
    expect(t.takeException(), isNull);
    final c = Get.find<JafariCalendarController>();
    final month = c.monthAt(JafariCalendarController.centerPage);
    final today = c.today;
    expect(month.month, today.month);
    expect(c.daysIn(month.year, month.month), inInclusiveRange(29, 30));
    // The month's Gregorian start maps back to day 1.
    final g = c.toGregorian(month.year, month.month, 1);
    final back = HijriUtils.fromGregorian(g, adjustment: c.adjustment);
    expect([back.hMonth, back.hDay], [month.month, 1]);
    expect(find.text('Jafari Islamic Calendar'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('A\'mal by month: the current month opens with its entries', (
    t,
  ) async {
    mockPlatform();
    await t.runAsync(() => bootAll(lang: 'en'));
    final months = await t.runAsync(() => AmalRepository.load());
    expect(months!.length, 12);
    for (final m in months) {
      expect(m.entries, isNotEmpty, reason: 'month ${m.month}');
    }
    await t.pumpWidget(probeApp());
    await settleFor(t, frames: 10);
    Get.toNamed(AppRoutes.amalMonth, arguments: 7);
    await settleFor(t, frames: 16);
    expect(t.takeException(), isNull);
    expect(find.byType(AmalMonthPage), findsOneWidget);
    // Hijri adjustment changes the current month used by the Home tile.
    final s = Get.find<SettingsService>();
    expect(
      currentHijriMonth(),
      HijriUtils.fromGregorian(
        DateTime.now(),
        adjustment: s.hijriAdjustment.value,
      ).hMonth,
    );
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });
}
