// import 'package:flutter/cupertino.dart';
//
// class PrayerTime {
//   final String name;
//   final String arabicName;
//   final String time;
//   final IconData icon;
//   final Color color;
//   final bool isNext;
//   final bool isPast;
//
//   const PrayerTime({
//     required this.name,
//     required this.arabicName,
//     required this.time,
//     required this.icon,
//     required this.color,
//     this.isNext = false,
//     this.isPast = false,
//   });
//
//   PrayerTime copyWith({bool? isNext, bool? isPast}) => PrayerTime(
//     name: name,
//     arabicName: arabicName,
//     time: time,
//     icon: icon,
//     color: color,
//     isNext: isNext ?? this.isNext,
//     isPast: isPast ?? this.isPast,
//   );
//
//   // ── Serialize to JSON ────────────────────────────────────
//   Map<String, dynamic> toJson() => {
//     'name': name,
//     'arabicName': arabicName,
//     'time': time,
//     'iconCode': icon.codePoint,
//     'colorValue': color.value,
//     'isNext': isNext,
//     'isPast': isPast,
//   };
//
//   // ── Deserialize from JSON ────────────────────────────────
//   factory PrayerTime.fromJson(Map<String, dynamic> json) => PrayerTime(
//     name: json['name'] as String,
//     arabicName: json['arabicName'] as String,
//     time: json['time'] as String,
//     icon: IconData(json['iconCode'] as int, fontFamily: 'CupertinoIcons'),
//     color: Color(json['colorValue'] as int),
//     isNext: json['isNext'] as bool? ?? false,
//     isPast: json['isPast'] as bool? ?? false,
//   );
// }
import 'package:flutter/cupertino.dart';

class PrayerTime {
  final String name;
  final String arabicName;
  final String time;
  final IconData icon;
  final Color color;
  final bool isNext;
  final bool isPast;
  final bool isAlarmEnabled;

  const PrayerTime({
    required this.name,
    required this.arabicName,
    required this.time,
    required this.icon,
    required this.color,
    this.isNext = false,
    this.isPast = false,
    this.isAlarmEnabled = true,
  });

  // ── CopyWith ─────────────────────────────────────────────
  PrayerTime copyWith({bool? isNext, bool? isPast, bool? isAlarmEnabled, String? time}) => PrayerTime(
    name: name,
    arabicName: arabicName,
    time: time ?? this.time,
    icon: icon,
    color: color,
    isNext: isNext ?? this.isNext,
    isPast: isPast ?? this.isPast,
    isAlarmEnabled: isAlarmEnabled ?? this.isAlarmEnabled,
  );

  // ── Convert to JSON ──────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'name': name,
    'arabicName': arabicName,
    'time': time,
    'iconName': name, // store string instead of codePoint
    'colorValue': color.value,
    'isNext': isNext,
    'isPast': isPast,
    'isAlarmEnabled': isAlarmEnabled,
  };

  // ── Convert from JSON ────────────────────────────────────
  factory PrayerTime.fromJson(Map<String, dynamic> json) => PrayerTime(
    name: json['name'] as String,
    arabicName: json['arabicName'] as String,
    time: json['time'] as String,
    icon: _getPrayerIcon(json['name'] as String),
    color: Color(json['colorValue'] as int),
    isNext: json['isNext'] as bool? ?? false,
    isPast: json['isPast'] as bool? ?? false,
    isAlarmEnabled: json['isAlarmEnabled'] as bool? ?? true,
  );

  // ── Icon Mapping (FIXED for tree-shaking) ────────────────
  static IconData _getPrayerIcon(String name) {
    switch (name.toLowerCase()) {
      case 'fajr':
        return CupertinoIcons.sunrise;
      case 'dhuhr':
        return CupertinoIcons.sun_max;
      case 'asr':
        return CupertinoIcons.sun_haze;
      case 'maghrib':
        return CupertinoIcons.sunset;
      case 'isha':
        return CupertinoIcons.moon_stars;
      default:
        return CupertinoIcons.time;
    }
  }
}