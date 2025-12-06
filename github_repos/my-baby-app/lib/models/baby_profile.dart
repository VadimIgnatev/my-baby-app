/// Модель данных профиля ребёнка
class BabyProfile {
  final String name;
  final DateTime birthDate;
  final String gender; // 'boy', 'girl', 'not_specified'
  final String? photoPath;

  BabyProfile({
    required this.name,
    required this.birthDate,
    required this.gender,
    this.photoPath,
  });

  /// Конвертация в JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'gender': gender,
      'photoPath': photoPath,
    };
  }

  /// Создание объекта из JSON
  factory BabyProfile.fromJson(Map<String, dynamic> json) {
    return BabyProfile(
      name: json['name'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      gender: json['gender'] as String,
      photoPath: json['photoPath'] as String?,
    );
  }

  /// Расчёт возраста ребёнка
  String getAgeString() {
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    final days = difference.inDays;
    final weeks = days ~/ 7;
    final months = days ~/ 30;

    // Если меньше 12 недель - показываем "недели и дни"
    if (weeks < 12) {
      final remainingDays = days % 7;
      if (remainingDays == 0) {
        return '$weeks нед${_getWeekEnding(weeks)}';
      }
      return '$weeks нед${_getWeekEnding(weeks)} и $remainingDays д${_getDayEnding(remainingDays)}';
    }
    
    // Если больше 12 недель - показываем "месяцы и недели"
    final remainingWeeks = weeks % 4;
    if (remainingWeeks == 0) {
      return '$months месяц${_getMonthEnding(months)}';
    }
    return '$months месяц${_getMonthEnding(months)} и $remainingWeeks нед${_getWeekEnding(remainingWeeks)}';
  }

  /// Получение правильного окончания для "недель"
  String _getWeekEnding(int weeks) {
    if (weeks % 10 == 1 && weeks % 100 != 11) return 'еля';
    if ([2, 3, 4].contains(weeks % 10) && ![12, 13, 14].contains(weeks % 100)) return 'ели';
    return 'ель';
  }

  /// Получение правильного окончания для "дней"
  String _getDayEnding(int days) {
    if (days % 10 == 1 && days % 100 != 11) return 'ень';
    if ([2, 3, 4].contains(days % 10) && ![12, 13, 14].contains(days % 100)) return 'ня';
    return 'ней';
  }

  /// Получение правильного окончания для "месяцев"
  String _getMonthEnding(int months) {
    if (months % 10 == 1 && months % 100 != 11) return 'ец';
    if ([2, 3, 4].contains(months % 10) && ![12, 13, 14].contains(months % 100)) return 'ца';
    return 'ев';
  }

  /// Копирование с изменениями
  BabyProfile copyWith({
    String? name,
    DateTime? birthDate,
    String? gender,
    String? photoPath,
  }) {
    return BabyProfile(
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
