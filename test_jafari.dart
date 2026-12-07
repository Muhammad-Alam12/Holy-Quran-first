import 'dart:io';
import 'lib/screens/prayertime.dart';

void main() {
  // Example location: Tehran, Iran (approx 35.6892° N, 51.3890° E)
  const latitude = 35.6892;
  const longitude = 51.3890;
  const timezone = 3; // Tehran UTC+3
  final calculator = JafariCalculator(latitude: latitude, longitude: longitude, timezone: timezone);
  final now = DateTime.now();
  final times = calculator.calculate(now);
  print('Prayer times for Tehran on ${now.toIso8601String().split('T')[0]} (Jafari fiqh):');
  times.forEach((name, time) => print('$name: $time'));
}
