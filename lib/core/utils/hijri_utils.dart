import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

/// Hijri date helpers.
///
/// Uses the `hijri` package (Umm al-Qura tables). Actual Islamic dates
/// depend on local moon sighting and the user's marja/authority, so the
/// user can shift the result by -2..+2 days.
class HijriUtils {
  HijriUtils._();

  static HijriCalendar fromGregorian(DateTime date, {int adjustment = 0}) {
    // v1.5.0 fix: shift by calendar days (DateTime(y, m, d + n)), not by
    // 24-hour Durations, which land on the wrong day across a daylight-
    // saving change (e.g. Europe / North America in March).
    final shifted = DateTime(date.year, date.month, date.day + adjustment);
    HijriCalendar.setLocal('en');
    return HijriCalendar.fromDate(shifted);
  }

  /// Gregorian date (local midnight) of Hijri [year]-[month]-[day] with the
  /// moon-sighting [adjustment] (a +1 adjustment makes every Hijri date
  /// one day later, so its Gregorian day is one day earlier).
  static DateTime toGregorian(
    int year,
    int month,
    int day, {
    int adjustment = 0,
  }) {
    final g = HijriCalendar().hijriToGregorian(year, month, day);
    return DateTime(g.year, g.month, g.day - adjustment);
  }

  /// Whole calendar days from [from] to [to] (DST-safe).
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Transliterated month names (translation keys for the Urdu UI).
  static const List<String> monthNames = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qa'dah",
    'Dhu al-Hijjah',
  ];

  /// e.g. "12 Rajab 1448 AH" (month name in the UI language).
  static String formatEnglish(HijriCalendar h) =>
      '@day @month @year AH'.trParams({
        'day': '${h.hDay}',
        'month': monthNames[h.hMonth - 1].tr,
        'year': '${h.hYear}',
      });

  static const List<String> gregorianMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// e.g. "4 Dec 2026" / "4 دسمبر 2026".
  static String formatGregorian(DateTime d) =>
      '${d.day} ${gregorianMonths[d.month - 1].tr} ${d.year}';

  static const List<String> arabicMonths = [
    'مُحَرَّم',
    'صَفَر',
    'رَبِيع الأَوَّل',
    'رَبِيع الآخِر',
    'جُمَادَى الأُولَى',
    'جُمَادَى الآخِرَة',
    'رَجَب',
    'شَعْبَان',
    'رَمَضَان',
    'شَوَّال',
    'ذُو القَعْدَة',
    'ذُو الحِجَّة',
  ];

  static String formatArabic(HijriCalendar h) =>
      '${_arabicDigits(h.hDay)} ${arabicMonths[h.hMonth - 1]} ${_arabicDigits(h.hYear)}';

  static String _arabicDigits(int n) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }
}
