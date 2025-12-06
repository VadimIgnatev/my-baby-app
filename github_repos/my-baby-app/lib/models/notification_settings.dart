import 'package:flutter/material.dart';

/// Настройки уведомлений приложения
class NotificationSettings {
  // Уведомления о прививках
  final bool vaccinationsEnabled;

  // Напоминания о замерах
  final bool measurementsEnabled;
  final MeasurementFrequency measurementFrequency;
  final int measurementWeekday; // 1 = понедельник, 7 = воскресенье
  final TimeOfDay measurementTime;

  // Напоминания об упражнениях
  final bool exercisesEnabled;
  final TimeOfDay exerciseTime;

  // Уведомления о таймере белого шума
  final bool timerEnabled;

  const NotificationSettings({
    this.vaccinationsEnabled = true,
    this.measurementsEnabled = true,
    this.measurementFrequency = MeasurementFrequency.weekly,
    this.measurementWeekday = 1, // понедельник
    this.measurementTime = const TimeOfDay(hour: 10, minute: 0),
    this.exercisesEnabled = true,
    this.exerciseTime = const TimeOfDay(hour: 9, minute: 0),
    this.timerEnabled = true,
  });

  /// Копирование с изменением полей
  NotificationSettings copyWith({
    bool? vaccinationsEnabled,
    bool? measurementsEnabled,
    MeasurementFrequency? measurementFrequency,
    int? measurementWeekday,
    TimeOfDay? measurementTime,
    bool? exercisesEnabled,
    TimeOfDay? exerciseTime,
    bool? timerEnabled,
  }) {
    return NotificationSettings(
      vaccinationsEnabled: vaccinationsEnabled ?? this.vaccinationsEnabled,
      measurementsEnabled: measurementsEnabled ?? this.measurementsEnabled,
      measurementFrequency: measurementFrequency ?? this.measurementFrequency,
      measurementWeekday: measurementWeekday ?? this.measurementWeekday,
      measurementTime: measurementTime ?? this.measurementTime,
      exercisesEnabled: exercisesEnabled ?? this.exercisesEnabled,
      exerciseTime: exerciseTime ?? this.exerciseTime,
      timerEnabled: timerEnabled ?? this.timerEnabled,
    );
  }

  /// Конвертация в JSON для сохранения
  Map<String, dynamic> toJson() {
    return {
      'vaccinationsEnabled': vaccinationsEnabled,
      'measurementsEnabled': measurementsEnabled,
      'measurementFrequency': measurementFrequency.name,
      'measurementWeekday': measurementWeekday,
      'measurementTimeHour': measurementTime.hour,
      'measurementTimeMinute': measurementTime.minute,
      'exercisesEnabled': exercisesEnabled,
      'exerciseTimeHour': exerciseTime.hour,
      'exerciseTimeMinute': exerciseTime.minute,
      'timerEnabled': timerEnabled,
    };
  }

  /// Создание из JSON
  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      vaccinationsEnabled: json['vaccinationsEnabled'] as bool? ?? true,
      measurementsEnabled: json['measurementsEnabled'] as bool? ?? true,
      measurementFrequency: MeasurementFrequency.values.firstWhere(
        (e) => e.name == json['measurementFrequency'],
        orElse: () => MeasurementFrequency.weekly,
      ),
      measurementWeekday: json['measurementWeekday'] as int? ?? 1,
      measurementTime: TimeOfDay(
        hour: json['measurementTimeHour'] as int? ?? 10,
        minute: json['measurementTimeMinute'] as int? ?? 0,
      ),
      exercisesEnabled: json['exercisesEnabled'] as bool? ?? true,
      exerciseTime: TimeOfDay(
        hour: json['exerciseTimeHour'] as int? ?? 9,
        minute: json['exerciseTimeMinute'] as int? ?? 0,
      ),
      timerEnabled: json['timerEnabled'] as bool? ?? true,
    );
  }

  @override
  String toString() {
    return 'NotificationSettings(vaccinationsEnabled: $vaccinationsEnabled, '
        'measurementsEnabled: $measurementsEnabled, '
        'measurementFrequency: $measurementFrequency, '
        'exercisesEnabled: $exercisesEnabled, '
        'timerEnabled: $timerEnabled)';
  }
}

/// Частота напоминаний о замерах
enum MeasurementFrequency {
  weekly('Еженедельно'),
  monthly('Ежемесячно');

  final String displayName;
  const MeasurementFrequency(this.displayName);
}

/// Расширение для получения названия дня недели
extension WeekdayExtension on int {
  String get weekdayName {
    switch (this) {
      case 1:
        return 'Понедельник';
      case 2:
        return 'Вторник';
      case 3:
        return 'Среда';
      case 4:
        return 'Четверг';
      case 5:
        return 'Пятница';
      case 6:
        return 'Суббота';
      case 7:
        return 'Воскресенье';
      default:
        return 'Неизвестно';
    }
  }
}
