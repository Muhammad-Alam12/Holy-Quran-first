import 'package:flutter/material.dart';
import 'package:quran_app/models/hijri_date.dart';

import '../providers/jafari_prayer_time_controller.dart';


enum IslamicRegion {
  arabWorld,      // Arab countries & worldwide (starts at sunset)
  southAsia,      // Pakistan, India, Bangladesh (starts at midnight)
}

class HijriDateHelper {
  static IslamicRegion _region = IslamicRegion.southAsia; // Default to South Asia

  static void setRegion(IslamicRegion region) {
    _region = region;
  }

  static IslamicRegion getRegion() => _region;

  // Detect region based on country code
  static IslamicRegion detectRegionFromCountry(String countryCode) {
    // South Asian countries
    const southAsianCountries = [
      'PK',  // Pakistan
      'IN',  // India
      'BD',  // Bangladesh
      'NP',  // Nepal
      'LK',  // Sri Lanka
      'MV',  // Maldives
      'BT',  // Bhutan
      'AF',  // Afghanistan
    ];

    // Arab countries (use Arab World calculation)
    const arabCountries = [
      'SA', 'AE', 'KW', 'QA', 'BH', 'OM', 'YE', 'JO', 'LB', 'SY', 'IQ',
      'EG', 'LY', 'TN', 'DZ', 'MA', 'MR', 'SD', 'SO', 'DJ', 'KM', 'PS',
      'ER', 'SA', 'YE', 'SY', 'IQ', 'JO', 'LB', 'PS', 'SA', 'AE', 'KW',
      'QA', 'BH', 'OM', 'EG', 'LY', 'TN', 'DZ', 'MA', 'MR', 'SD', 'SO',
    ];

    if (southAsianCountries.contains(countryCode.toUpperCase())) {
      return IslamicRegion.southAsia;
    } else if (arabCountries.contains(countryCode.toUpperCase())) {
      return IslamicRegion.arabWorld;
    } else {
      // Default to Arab World for other countries
      return IslamicRegion.arabWorld;
    }
  }

  static Future<HijriDate> getCurrentHijriDateWithMaghrib(
      PrayerTimesProvider prayerProvider
      ) async {
    final now = DateTime.now();

    // Ensure prayer times are loaded
    if (prayerProvider.prayers.isEmpty) {
      await prayerProvider.initialize();
    }

    DateTime gregorianDateForHijri;

    switch (_region) {
      case IslamicRegion.arabWorld:
      // Arab countries: Islamic day starts at Maghrib (sunset)
        final maghribTime = prayerProvider.getMaghribTime(now);
        if (maghribTime != null && now.isAfter(maghribTime)) {
          // After Maghrib = Next Islamic day
          gregorianDateForHijri = now.add(const Duration(days: 1));
        } else {
          gregorianDateForHijri = now;
        }
        break;

      case IslamicRegion.southAsia:
      // South Asia (Pakistan, India, Bangladesh):
      // Subtract 1 day to match local calculation
        gregorianDateForHijri = now.subtract(const Duration(days: 1));
        break;
    }

    return HijriDate.fromGregorian(gregorianDateForHijri);
  }

  static Stream<HijriDate> streamHijriDate(
      PrayerTimesProvider prayerProvider
      ) async* {
    HijriDate? lastDate;

    while (true) {
      final currentDate = await getCurrentHijriDateWithMaghrib(prayerProvider);

      if (lastDate == null || !currentDate.isSameDay(lastDate)) {
        lastDate = currentDate;
        yield currentDate;
      }

      // Check every minute for date changes
      await Future.delayed(const Duration(minutes: 1));
    }
  }
}