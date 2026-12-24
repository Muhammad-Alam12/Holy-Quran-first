import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/i18n/l10n.dart';
import '../../core/utils/hijri_utils.dart';
import '../../core/theme/app_colors.dart';

class ShiaEvent {
  const ShiaEvent(
    this.month,
    this.day,
    this.titleEn,
    this.type,
    this.source, {
    this.masum,
    this.explanation,
    this.recommended = const [],
    this.disputed,
    this.detailSource,
    this.recommendedIds = const [],
  });
  final int month;
  final int day;

  /// Title as in the data (English); [title] is in the UI language.
  final String titleEn;
  String get title => L10n.data(titleEn);
  String? get explanationText => L10n.maybe(explanation);
  String? get disputedText => L10n.maybe(disputed);
  final String type; // birth | martyrdom | eid | occasion | night
  final String? source;
  final String? masum;
  final String? explanation;
  final List<String> recommended;
  final String? disputed;
  final String? detailSource;
  final List<int?> recommendedIds;

  factory ShiaEvent.fromJson(Map<String, dynamic> j) => ShiaEvent(
    j['month'] as int,
    j['day'] as int,
    j['title_en'] as String,
    j['type'] as String,
    j['source_url'] as String?,
    masum: j['masum'] as String?,
    explanation: j['explanation'] as String?,
    recommended: ((j['recommended'] as List?) ?? const [])
        .cast<String>()
        .toList(),
    disputed: j['disputed'] as String?,
    detailSource: j['detail_source_url'] as String?,
    recommendedIds: ((j['recommended_ids'] as List?) ?? const [])
        .map((e) => e as int?)
        .toList(),
  );

  Color get color => switch (type) {
    'birth' => AppColors.success,
    'martyrdom' => AppColors.mourning,
    'eid' => AppColors.accent,
    'night' => AppColors.info,
    _ => AppColors.primary,
  };

  IconData get icon => switch (type) {
    'birth' => Icons.celebration_rounded,
    'martyrdom' => Icons.water_drop_rounded,
    'eid' => Icons.star_rounded,
    'night' => Icons.nightlight_round,
    _ => Icons.event_rounded,
  };
}

/// Loads the Shia events and answers "what is on this Hijri day".
class CalendarService extends GetxService {
  final List<ShiaEvent> events = [];

  Future<CalendarService> init() async {
    // v1.3.1: a missing or damaged events file leaves the calendar without
    // events instead of stopping the app before its first frame.
    try {
      final raw = await rootBundle.loadString(AssetPaths.shiaEvents);
      for (final e in jsonDecode(raw) as List) {
        try {
          events.add(ShiaEvent.fromJson(e as Map<String, dynamic>));
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('CalendarService: events not loaded: $e');
    }
    return this;
  }

  List<ShiaEvent> on(int month, int day) =>
      events.where((e) => e.month == month && e.day == day).toList();

  List<ShiaEvent> inMonth(int month) =>
      events.where((e) => e.month == month).toList()
        ..sort((a, b) => a.day.compareTo(b.day));

  /// Next events from today (Hijri), up to [count].
  List<(ShiaEvent, int)> upcoming(
    HijriCalendar today, {
    int count = 3,
    int adjustment = 0,
    DateTime? now,
  }) {
    final out = <(ShiaEvent, int)>[];
    final todayKey = today.hMonth * 100 + today.hDay;
    final sorted = [
      ...events,
    ]..sort((a, b) => (a.month * 100 + a.day).compareTo(b.month * 100 + b.day));
    for (final e in [
      ...sorted.where((e) => e.month * 100 + e.day >= todayKey),
      ...sorted.where((e) => e.month * 100 + e.day < todayKey),
    ]) {
      final year = (e.month * 100 + e.day >= todayKey)
          ? today.hYear
          : today.hYear + 1;
      // v1.5.0 fix: calendar-day arithmetic (was off by one day after a
      // spring daylight-saving change).
      final g = HijriUtils.toGregorian(
        year,
        e.month,
        e.day,
        adjustment: adjustment,
      );
      final days = HijriUtils.daysBetween(now ?? DateTime.now(), g);
      out.add((e, days));
      if (out.length >= count) break;
    }
    return out;
  }
}
