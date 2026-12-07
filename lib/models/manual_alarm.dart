/// ID range reserved for user-defined manual alarms (distinct from prayer azan alarm IDs).
abstract class ManualAlarmIds {
  static const int minId = 92001;
  static const int maxId = 92999;
}

/// User-defined daily reminder (separate from prayer-time azan alarms).
class ManualAlarm {
  final int id;
  final String label;
  final int hour;
  final int minute;
  final bool enabled;

  const ManualAlarm({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  ManualAlarm copyWith({
    String? label,
    int? hour,
    int? minute,
    bool? enabled,
  }) {
    return ManualAlarm(
      id: id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
      };

  factory ManualAlarm.fromJson(Map<String, dynamic> json) {
    return ManualAlarm(
      id: json['id'] as int,
      label: json['label'] as String? ?? 'Reminder',
      hour: json['hour'] as int? ?? 6,
      minute: json['minute'] as int? ?? 0,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}
