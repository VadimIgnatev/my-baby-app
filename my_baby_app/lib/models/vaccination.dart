/// Модель прививки
class Vaccination {
  final String id;
  final String name; // название прививки
  final String description; // описание
  final int recommendedAgeMonths; // рекомендуемый возраст в месяцах
  final bool isDone; // сделана ли прививка
  final DateTime? dateCompleted; // дата выполнения

  Vaccination({
    required this.id,
    required this.name,
    required this.description,
    required this.recommendedAgeMonths,
    this.isDone = false,
    this.dateCompleted,
  });

  /// Получить возраст в днях на основе рекомендуемого возраста в месяцах
  int get ageInDays {
    // Примерное преобразование месяцев в дни (30 дней в месяце)
    return (recommendedAgeMonths * 30).round();
  }

  /// Преобразование в JSON для сохранения
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'recommendedAgeMonths': recommendedAgeMonths,
      'isDone': isDone,
      'dateCompleted': dateCompleted?.toIso8601String(),
    };
  }

  /// Создание из JSON
  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      recommendedAgeMonths: json['recommendedAgeMonths'] as int,
      isDone: json['isDone'] as bool? ?? false,
      dateCompleted: json['dateCompleted'] != null
          ? DateTime.parse(json['dateCompleted'] as String)
          : null,
    );
  }

  /// Создание копии с изменёнными полями
  Vaccination copyWith({
    String? id,
    String? name,
    String? description,
    int? recommendedAgeMonths,
    bool? isDone,
    DateTime? dateCompleted,
  }) {
    return Vaccination(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      recommendedAgeMonths: recommendedAgeMonths ?? this.recommendedAgeMonths,
      isDone: isDone ?? this.isDone,
      dateCompleted: dateCompleted ?? this.dateCompleted,
    );
  }

  @override
  String toString() {
    return 'Vaccination(id: $id, name: $name, isDone: $isDone, dateCompleted: $dateCompleted)';
  }
}
