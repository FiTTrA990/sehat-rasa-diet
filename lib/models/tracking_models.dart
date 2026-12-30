class WeightLogEntry {
  final DateTime date;
  final double weightKg;

  const WeightLogEntry({
    required this.date,
    required this.weightKg,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory WeightLogEntry.fromJson(Map<String, dynamic> json) {
    return WeightLogEntry(
      date: DateTime.parse(json['date'] as String),
      weightKg: (json['weightKg'] as num).toDouble(),
    );
  }
}

class ReminderSettings {
  final bool mealReminderEnabled;
  final bool waterReminderEnabled;
  final bool exerciseReminderEnabled;
  final String mealTimeLabel;
  final String exerciseTimeLabel;

  const ReminderSettings({
    this.mealReminderEnabled = true,
    this.waterReminderEnabled = true,
    this.exerciseReminderEnabled = true,
    this.mealTimeLabel = '07:30, 12:30, 18:30',
    this.exerciseTimeLabel = '17:00',
  });

  ReminderSettings copyWith({
    bool? mealReminderEnabled,
    bool? waterReminderEnabled,
    bool? exerciseReminderEnabled,
    String? mealTimeLabel,
    String? exerciseTimeLabel,
  }) {
    return ReminderSettings(
      mealReminderEnabled: mealReminderEnabled ?? this.mealReminderEnabled,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      exerciseReminderEnabled:
          exerciseReminderEnabled ?? this.exerciseReminderEnabled,
      mealTimeLabel: mealTimeLabel ?? this.mealTimeLabel,
      exerciseTimeLabel: exerciseTimeLabel ?? this.exerciseTimeLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'mealReminderEnabled': mealReminderEnabled,
        'waterReminderEnabled': waterReminderEnabled,
        'exerciseReminderEnabled': exerciseReminderEnabled,
        'mealTimeLabel': mealTimeLabel,
        'exerciseTimeLabel': exerciseTimeLabel,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      mealReminderEnabled: json['mealReminderEnabled'] as bool? ?? true,
      waterReminderEnabled: json['waterReminderEnabled'] as bool? ?? true,
      exerciseReminderEnabled:
          json['exerciseReminderEnabled'] as bool? ?? true,
      mealTimeLabel: json['mealTimeLabel'] as String? ?? '07:30, 12:30, 18:30',
      exerciseTimeLabel: json['exerciseTimeLabel'] as String? ?? '17:00',
    );
  }
}
