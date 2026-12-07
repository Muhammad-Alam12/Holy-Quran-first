import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/services/qibala_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

int _mins(String hhmmA) {
  final p = hhmmA.split(RegExp(r'[: ]'));
  var h = int.parse(p[0]) % 12;
  if (p[2] == 'PM') h += 12;
  return h * 60 + int.parse(p[1]);
}

PrayerTimesProvider _provider(double lat, double lng, String tz, PrayerCalcMethod m) {
  final p = PrayerTimesProvider()
    ..hasLocation = true
    ..latitude = lat
    ..longitude = lng
    ..locationSource = 'manual'
    ..timeZoneName = tz
    ..method = m;
  return p;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('No location -> no fabricated times', () {
    final p = PrayerTimesProvider();
    expect(p.getTimesForDate(DateTime(2026, 12, 7)).values.toSet(), {'--:--'});
  });

  // Cross-check the app's own Tehran-method implementation against the
  // independent adhan_dart library (same angles) for several cities/dates.
  final cases = [
    (name: 'Karachi', lat: 24.8607, lng: 67.0011, tz: 'Asia/Karachi', off: 5),
    (name: 'Qom', lat: 34.6416, lng: 50.8746, tz: 'Asia/Tehran', off: 3.5),
    (name: 'Najaf', lat: 32.0000, lng: 44.3300, tz: 'Asia/Baghdad', off: 3),
  ];
  for (final c in cases) {
    for (final date in [DateTime(2026, 3, 1), DateTime(2026, 12, 7)]) {
      test('Tehran method matches adhan_dart within 2 min: ${c.name} $date', () {
        final p = _provider(c.lat, c.lng, c.tz, PrayerCalcMethod.tehran);
        final ours = p.getTimesForDate(date);
        final ref = adhan.PrayerTimes(
          date: date,
          coordinates: adhan.Coordinates(c.lat, c.lng),
          calculationParameters: adhan.CalculationMethodParameters.tehran(),
          precision: true,
        );
        int local(DateTime utc) {
          final t = utc.toUtc().add(Duration(minutes: (c.off * 60).round()));
          return t.hour * 60 + t.minute + (t.second >= 30 ? 1 : 0);
        }
        int diff(int a, int b) => ((a - b + 720) % 1440 - 720).abs();
        expect(diff(_mins(ours['Fajr']!), local(ref.fajr)), lessThanOrEqualTo(2), reason: 'Fajr');
        expect(diff(_mins(ours['Sunrise']!), local(ref.sunrise)), lessThanOrEqualTo(2), reason: 'Sunrise');
        expect(diff(_mins(ours['Asr']!), local(ref.asr)), lessThanOrEqualTo(2), reason: 'Asr');
        expect(diff(_mins(ours['Maghrib']!), local(ref.maghrib)), lessThanOrEqualTo(2), reason: 'Maghrib');
        expect(diff(_mins(ours['Isha']!), local(ref.isha)), lessThanOrEqualTo(2), reason: 'Isha');
      });
    }
  }

  test('Jafari: order Fajr < Sunrise < Dhuhr < Asr < Sunset < Maghrib < Isha (Karachi)', () {
    final t = _provider(24.8607, 67.0011, 'Asia/Karachi', PrayerCalcMethod.jafari).getTimesForDate(DateTime(2026, 12, 7));
    final seq = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Sunset', 'Maghrib', 'Isha'].map((k) => _mins(t[k]!)).toList();
    for (var i = 1; i < seq.length; i++) {
      expect(seq[i], greaterThan(seq[i - 1]));
    }
  });

  test('Manual adjustment shifts only that prayer', () {
    final p = _provider(24.8607, 67.0011, 'Asia/Karachi', PrayerCalcMethod.jafari);
    final before = p.getTimesForDate(DateTime(2026, 12, 8));
    final p2 = _provider(24.8607, 67.0011, 'Asia/Karachi', PrayerCalcMethod.jafari)..adjustments = {'Fajr': 2};
    final after = p2.getTimesForDate(DateTime(2026, 12, 8));
    expect(_mins(after['Fajr']!) - _mins(before['Fajr']!), 2);
    expect(after['Dhuhr'], before['Dhuhr']);
  });

  test('Qibla bearing from coordinates (great circle)', () {
    final q = QiblaService();
    expect(q.calculateQibla(40.7128, -74.0060), closeTo(58.5, 0.5)); // New York
    expect(q.calculateQibla(51.5074, -0.1278), closeTo(119.0, 0.5)); // London
  });
}
