class HijriDate {
  final int year, month, day;
  const HijriDate({required this.year, required this.month, required this.day});

  static const monthNames = [
    'Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani",
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', "Sha'ban",
    'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah',
  ];

  static const monthNamesAr = [
    'مُحَرَّم', 'صَفَر', 'رَبِيع الأَوَّل', 'رَبِيع الثَّانِي',
    'جُمَادَى الأُولَى', 'جُمَادَى الآخِرَة', 'رَجَب', 'شَعْبَان',
    'رَمَضَان', 'شَوَّال', 'ذُو القَعْدَة', 'ذُو الحِجَّة',
  ];

  String get monthName   => monthNames[month - 1];
  String get monthNameAr => monthNamesAr[month - 1];

  static HijriDate fromGregorian(DateTime g, [int offset = 0]) {
    DateTime adjusted = g.add(Duration(days: offset));
    int y = adjusted.year, m = adjusted.month, d = adjusted.day;
    int a  = (14 - m) ~/ 12;
    int yr = y + 4800 - a;
    int mo = m + 12 * a - 3;
    int jdn = d + (153 * mo + 2) ~/ 5 + 365 * yr
        + yr ~/ 4 - yr ~/ 100 + yr ~/ 400 - 32045;

    int j = jdn - 1948440 + 10632;
    int n = (j - 1) ~/ 10631;
    j = j - 10631 * n + 354;
    int q = (10985 - j) ~/ 5316;
    int r = j ~/ 5670;
    int w = q * ((50 * j) ~/ 17719) + r * ((43 * j) ~/ 15238);
    j = j - q * ((17719 * w) ~/ 50) - r * ((15238 * w) ~/ 43) + 29;
    int hm = (24 * j) ~/ 709;
    int hd = j - (709 * hm) ~/ 24;
    int hy = 30 * n + w - 30;

    return HijriDate(year: hy, month: hm, day: hd);
  }

  DateTime toGregorian([int offset = 0]) {
    int jdn = ((11 * year + 3) ~/ 30)
        + 354 * year
        + 30 * month
        - ((month - 1) ~/ 2)
        + day
        + 1948440
        - 385;

    int l = jdn + 68569;
    int n = (4 * l) ~/ 146097;
    l = l - (146097 * n + 3) ~/ 4;
    int i = (4000 * (l + 1)) ~/ 1461001;
    l = l - (1461 * i) ~/ 4 + 31;
    int j = (80 * l) ~/ 2447;
    int gd = l - (2447 * j) ~/ 80;
    l = j ~/ 11;
    int gm = j + 2 - 12 * l;
    int gy = 100 * (n - 49) + i + l;
    
    DateTime base = DateTime(gy, gm, gd);
    return base.subtract(Duration(days: offset));
  }

  HijriDate addMonths(int delta) {
    if (delta == 0) return this;
    int m = month - 1 + delta;   // 0-based
    int y = year + m ~/ 12;
    m = m % 12;
    if (m < 0) { m += 12; y -= 1; }
    return HijriDate(year: y, month: m + 1, day: 1);
  }

  static int _daysInMonth(int month, bool leapYear) {
    if (month % 2 == 1) return 30;
    if (month == 12 && leapYear) return 30;
    return 29;
  }

  int get daysInThisMonth =>
      _daysInMonth(month, ((11 * year + 14) % 30) < 11);

  bool isSameDay(HijriDate o) =>
      year == o.year && month == o.month && day == o.day;

  bool isSameMonth(HijriDate o) =>
      year == o.year && month == o.month;

  @override
  String toString() => '$day $monthName $year AH';
}
