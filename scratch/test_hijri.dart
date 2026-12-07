
class HijriDate {
  final int year, month, day;
  const HijriDate({required this.year, required this.month, required this.day});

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

  @override
  String toString() => '$day/$month/$year';
}

void main() {
  DateTime testDate = DateTime(2026, 4, 17);
  print('Offset 0: ${HijriDate.fromGregorian(testDate, 0)}');
  print('Offset -1: ${HijriDate.fromGregorian(testDate, -1)}');
  print('Offset +1: ${HijriDate.fromGregorian(testDate, 1)}');
}
