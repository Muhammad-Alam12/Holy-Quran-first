import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/models/manual_alarm.dart';
import 'package:quran_app/services/notification_alarm_service.dart';

class ManualAlarmProvider extends ChangeNotifier {
  static const _prefsKey = 'manual_alarms_v1';

  List<ManualAlarm> _alarms = [];

  List<ManualAlarm> get alarms => List.unmodifiable(_alarms);

  ManualAlarmProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        _alarms = [];
      } else {
        final list = jsonDecode(raw) as List<dynamic>;
        _alarms = list
            .map((e) => ManualAlarm.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      await NotificationAlarmService().syncManualAlarms(_alarms);
      notifyListeners();
    } catch (_) {
      _alarms = [];
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(_alarms.map((e) => e.toJson()).toList()),
      );
      await NotificationAlarmService().syncManualAlarms(_alarms);
    } catch (_) {}
    notifyListeners();
  }

  int _nextId() {
    final used = _alarms.map((e) => e.id).toSet();
    for (int id = ManualAlarmIds.minId; id <= ManualAlarmIds.maxId; id++) {
      if (!used.contains(id)) return id;
    }
    return ManualAlarmIds.minId;
  }

  Future<void> addAlarm({
    required String label,
    required int hour,
    required int minute,
  }) async {
    if (_alarms.length >= 48) return;
    _alarms = [
      ..._alarms,
      ManualAlarm(
        id: _nextId(),
        label: label.trim().isEmpty ? 'Reminder' : label.trim(),
        hour: hour.clamp(0, 23),
        minute: minute.clamp(0, 59),
        enabled: true,
      ),
    ];
    await _persist();
  }

  Future<void> updateAlarm(ManualAlarm alarm) async {
    final i = _alarms.indexWhere((a) => a.id == alarm.id);
    if (i == -1) return;
    final copy = List<ManualAlarm>.from(_alarms);
    copy[i] = alarm;
    _alarms = copy;
    await _persist();
  }

  Future<void> removeAlarm(int id) async {
    _alarms = _alarms.where((a) => a.id != id).toList();
    await NotificationAlarmService().stopManualAlarm(id);
    await _persist();
  }

  Future<void> toggleEnabled(int id, bool enabled) async {
    final i = _alarms.indexWhere((a) => a.id == id);
    if (i == -1) return;
    final copy = List<ManualAlarm>.from(_alarms);
    copy[i] = copy[i].copyWith(enabled: enabled);
    _alarms = copy;
    await _persist();
  }
}
