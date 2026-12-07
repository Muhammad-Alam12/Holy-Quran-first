import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart' as fln;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart' as intl;
import '../models/prayer_time_model.dart';
import '../models/manual_alarm.dart';
import '../models/islamic_event.dart';
import '../models/hijri_date.dart';
import '../l10n/app_localizations.dart';
import '../utils/l10n_helpers.dart';

/// Localizations for texts built outside the widget tree (alarms,
/// notifications): the saved app language, else the device language, else English.
Future<AppLocalizations> _notificationL10n() async {
  String code = '';
  try {
    code = (await SharedPreferences.getInstance()).getString('app_locale') ?? '';
  } catch (_) {}
  if (code.isEmpty) code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final supported = AppLocalizations.supportedLocales.map((l) => l.languageCode);
  return lookupAppLocalizations(Locale(supported.contains(code) ? code : 'en'));
}

class NotificationAlarmService {
  /// Stable IDs for computed prayer azan alarms (do not use `stopAll()` — it clears manual alarms too).
  static const Map<String, int> prayerAlarmIds = {
    'Imsak': 50101,
    'Fajr': 50102,
    'Sunrise': 50103,
    'Dhuhr': 50104,
    'Asr': 50105,
    'Sunset': 50106,
    'Maghrib': 50107,
    'Isha': 50108,
    'Midnight': 50109,
  };

  static final NotificationAlarmService _instance = NotificationAlarmService._internal();
  factory NotificationAlarmService() => _instance;
  NotificationAlarmService._internal();
  final fln.FlutterLocalNotificationsPlugin notifications = fln.FlutterLocalNotificationsPlugin();
  Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final String timeZoneName = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint("Timezone error: $e");
    }
    await Alarm.init();
    // Request permissions for Android 13+
    await notifications
        .resolvePlatformSpecificImplementation<fln.AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await notifications.initialize(
      settings: fln.InitializationSettings(
        android: const fln.AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: const fln.DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (fln.NotificationResponse response) {
        // Handle notification click
      },
    );
  }
  Future<void> stopPrayerAlarmsOnly() async {
    for (final id in prayerAlarmIds.values) {
      await Alarm.stop(id);
    }
  }

  Future<void> schedulePrayerAlarms(List<PrayerTime> prayers, {required bool isAzanEnabled}) async {
    final l = await _notificationL10n();
    await stopPrayerAlarmsOnly();
    if (!isAzanEnabled) return;

    final now = DateTime.now();
    for (var prayer in prayers) {
      if (!prayer.isAlarmEnabled ||
          prayer.name.toLowerCase() == 'sunrise' ||
          prayer.name.toLowerCase() == 'sunset' ||
          prayer.name.toLowerCase() == 'midnight') {
        continue;
      }

      final alarmId = prayerAlarmIds[prayer.name];
      if (alarmId == null) continue;

      final prayerTime = _parseTime(prayer.time, now);
      if (prayerTime == null) continue;

      DateTime scheduledTime = prayerTime;
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      final alarmSettings = AlarmSettings(
        id: alarmId,
        dateTime: scheduledTime,
        assetAudioPath: 'assets/audio/azan.m4a',
        loopAudio: false,
        vibrate: true,
        volumeSettings: const VolumeSettings.fixed(),
        notificationSettings: NotificationSettings(
          title: l.azanNotificationTitle(prayerName(l, prayer.name)),
          body: '${l.azanNotificationBody(prayerName(l, prayer.name))} (${prayer.arabicName})',
          stopButton: l.stop,
          icon: 'notification',
        ),
      );
      
      try {
        await Alarm.set(alarmSettings: alarmSettings);
      } catch (e) {
        debugPrint("Error setting alarm for ${prayer.name}: $e");
      }
    }
  }

  Future<void> stopManualAlarm(int id) async {
    await Alarm.stop(id);
  }

  /// Schedules or clears user-defined daily reminders (IDs [ManualAlarmIds.minId]–[ManualAlarmIds.maxId]).
  Future<void> syncManualAlarms(List<ManualAlarm> alarms) async {
    final l = await _notificationL10n();
    final now = DateTime.now();

    for (final a in alarms) {
      if (!a.enabled) {
        await Alarm.stop(a.id);
        continue;
      }
      var scheduled = DateTime(now.year, now.month, now.day, a.hour, a.minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final alarmSettings = AlarmSettings(
        id: a.id,
        dateTime: scheduled,
        assetAudioPath: 'assets/audio/azan.m4a',
        loopAudio: false,
        vibrate: true,
        volumeSettings: const VolumeSettings.fixed(),
        notificationSettings: NotificationSettings(
          title: a.label,
          body: l.reminder,
          stopButton: l.stop,
          icon: 'notification',
        ),
      );

      try {
        await Alarm.set(alarmSettings: alarmSettings);
      } catch (e) {
        debugPrint('Manual alarm ${a.id}: $e');
      }
    }
  }

  DateTime? _parseTime(String timeStr, DateTime referenceDate) {
    try {
      final format = intl.DateFormat("hh:mm a");
      final dateTime = format.parse(timeStr);
      return DateTime(referenceDate.year, referenceDate.month, referenceDate.day, dateTime.hour, dateTime.minute);
    } catch (e) {
      return null;
    }
  }
  Future<void> scheduleEventNotifications(List<IslamicEvent> events, {bool isEnabled = true}) async {
    if (!isEnabled) {
      await notifications.cancelAll(); // Or just the islamic_events channel if possible
      return;
    }

    final now = DateTime.now();
    // Use a delay or Background thread to avoid blocking main thread at startup
    Future.microtask(() async {
      final prefs = await SharedPreferences.getInstance();
      final adjustment = prefs.getInt('hijriAdjustment') ?? 0;
      final l = await _notificationL10n();
      
      for (var event in events) {
        try {
          final todayHijri = HijriDate.fromGregorian(now, adjustment);
          DateTime eventDateG = HijriDate(year: todayHijri.year, month: event.month, day: event.day).toGregorian(adjustment);
          
          if (eventDateG.isBefore(DateTime(now.year, now.month, now.day))) {
            eventDateG = HijriDate(year: todayHijri.year + 1, month: event.month, day: event.day).toGregorian(adjustment);
          }

          final scheduledTime = DateTime(eventDateG.year, eventDateG.month, eventDateG.day, 8, 0);
          if (scheduledTime.isAfter(now)) {
            // Only schedule if within next 30 days to keep list short and avoid lag
            if (scheduledTime.difference(now).inDays < 30) {
              await _scheduleNotification(
                id: event.hashCode,
                title: eventTitle(l, event),
                body: '${event.titleAr} - ${event.type.toUpperCase()}',
                scheduledTime: scheduledTime,
              );
            }
          }
        } catch (e) {
          debugPrint("Error scheduling event ${event.title}: $e");
        }
      }
    });
  }
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails: const fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          'islamic_events_channel',
          'Islamic Events',
          playSound: true,
          sound: fln.RawResourceAndroidNotificationSound('notification'),
          channelDescription: 'Notifications for important Islamic events and dates',
          importance: fln.Importance.max,
          priority: fln.Priority.high,
        ),
        iOS: fln.DarwinNotificationDetails(),
      ),
      androidScheduleMode: fln.AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}