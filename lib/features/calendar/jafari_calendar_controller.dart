import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../core/services/settings_service.dart';
import '../../core/utils/hijri_utils.dart';
import 'calendar.dart';

/// A Hijri day as the calendar screen uses it.
class HDay {
  const HDay(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  bool same(HDay o) => year == o.year && month == o.month && day == o.day;
}

/// v1.2.0 calendar logic, rebuilt on Tawalla's services: Hijri dates from
/// the `hijri` package (Umm al-Qura) with the user's moon-sighting
/// adjustment (HijriUtils / SettingsService), events from Tawalla's
/// shia_events.json (CalendarService). The screen only draws (FIRST look).
class JafariCalendarController extends GetxController {
  static const int centerPage = 5000;

  final SettingsService settings = Get.find<SettingsService>();
  final CalendarService events = Get.find<CalendarService>();

  final RxInt page = centerPage.obs;
  final Rxn<HDay> selected = Rxn<HDay>();
  final RxInt expanded = (-1).obs;

  int get adjustment => settings.hijriAdjustment.value;

  HDay get today {
    final h = HijriUtils.fromGregorian(DateTime.now(), adjustment: adjustment);
    return HDay(h.hYear, h.hMonth, h.hDay);
  }

  /// First day of the month shown on [p] (centre page = this month).
  HDay monthAt(int p) {
    final t = today;
    var m = t.month - 1 + (p - centerPage);
    var y = t.year + (m ~/ 12);
    m %= 12;
    if (m < 0) {
      m += 12;
      y -= 1;
    }
    return HDay(y, m + 1, 1);
  }

  int daysIn(int year, int month) {
    try {
      return HijriCalendar().getDaysInMonth(year, month);
    } catch (_) {
      return month.isOdd ? 30 : 29;
    }
  }

  /// Gregorian date of a Hijri day, shifted back by the adjustment.
  DateTime toGregorian(int year, int month, int day) => HijriCalendar()
      .hijriToGregorian(year, month, day)
      .subtract(Duration(days: adjustment));

  List<ShiaEvent> on(int month, int day) => events.on(month, day);
  List<ShiaEvent> inMonth(int month) => events.inMonth(month);

  void onPage(int p) {
    page.value = p;
    selected.value = null;
    expanded.value = -1;
  }

  void tapDay(HDay d) {
    final s = selected.value;
    selected.value = (s != null && s.same(d)) ? null : d;
    expanded.value = -1;
  }

  void closeDay() {
    selected.value = null;
    expanded.value = -1;
  }

  void toggle(int i) => expanded.value = expanded.value == i ? -1 : i;
}
