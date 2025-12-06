/// Тип записи о здоровье
enum HealthRecordType {
  temperature, // температура
  medication, // лекарство
  symptom, // симптом
}

/// Модель записи о здоровье
class HealthRecord {
  final String id;
  final DateTime date; // дата и время записи
  final HealthRecordType type; // тип записи
  final double? value; // значение (для температуры)
  final String? medicationName; // название лекарства
  final String? dosage; // дозировка
  final String? notes; // заметки/описание

  HealthRecord({
    required this.id,
    required this.date,
    required this.type,
    this.value,
    this.medicationName,
    this.dosage,
    this.notes,
  });

  /// Преобразование в JSON для сохранения
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type.name,
      'value': value,
      'medicationName': medicationName,
      'dosage': dosage,
      'notes': notes,
    };
  }

  /// Создание из JSON
  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      type: HealthRecordType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => HealthRecordType.symptom,
      ),
      value: json['value'] != null ? (json['value'] as num).toDouble() : null,
      medicationName: json['medicationName'] as String?,
      dosage: json['dosage'] as String?,
      notes: json['notes'] as String?,
    );
  }

  /// Создание копии с изменёнными полями
  HealthRecord copyWith({
    String? id,
    DateTime? date,
    HealthRecordType? type,
    double? value,
    String? medicationName,
    String? dosage,
    String? notes,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      value: value ?? this.value,
      medicationName: medicationName ?? this.medicationName,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
    );
  }

  /// Получить иконку для типа записи
  static String getTypeIcon(HealthRecordType type) {
    switch (type) {
      case HealthRecordType.temperature:
        return '🌡️';
      case HealthRecordType.medication:
        return '💊';
      case HealthRecordType.symptom:
        return '🤒';
    }
  }

  /// Получить название типа на русском
  static String getTypeName(HealthRecordType type) {
    switch (type) {
      case HealthRecordType.temperature:
        return 'Температура';
      case HealthRecordType.medication:
        return 'Лекарство';
      case HealthRecordType.symptom:
        return 'Симптом';
    }
  }

  @override
  String toString() {
    return 'HealthRecord(id: $id, date: $date, type: $type, value: $value)';
  }
}
