/// Модель данных для недели развития ребёнка
class Week {
  final int weekNumber;
  final String title;
  final String whatHappens;
  final String whatToDo;
  final String exercise;

  Week({
    required this.weekNumber,
    required this.title,
    required this.whatHappens,
    required this.whatToDo,
    required this.exercise,
  });

  /// Создание объекта Week из JSON
  factory Week.fromJson(int weekNumber, Map<String, dynamic> json) {
    return Week(
      weekNumber: weekNumber,
      title: json['title'] ?? '',
      whatHappens: json['what_happens'] ?? '',
      whatToDo: json['what_to_do'] ?? '',
      exercise: json['exercise'] ?? '',
    );
  }

  /// Получить краткое описание (первые 100 символов)
  String getShortDescription() {
    final text = whatHappens.replaceAll('\n', ' ').trim();
    if (text.length <= 100) return text;
    return '${text.substring(0, 100)}...';
  }

  /// Проверка, есть ли упражнения
  bool get hasExercise => exercise.isNotEmpty;

  /// Извлечение навыков из текста (упрощённая версия)
  /// В дальнейшем можно улучшить парсинг
  List<String> getSkills() {
    final skills = <String>[];
    final lines = whatHappens.split('\n');
    
    for (var line in lines) {
      line = line.trim();
      // Ищем строки, начинающиеся с маркера списка
      if (line.startsWith('• ') || line.startsWith('→ ')) {
        final skill = line.substring(2).trim();
        if (skill.isNotEmpty && skill.length < 150) {
          skills.add(skill);
        }
      }
    }
    
    return skills;
  }

  /// Получить возраст в человекочитаемом формате
  String getAgeLabel() {
    if (weekNumber == 0) return 'Новорождённый';
    if (weekNumber == 1) return '1 неделя';
    if (weekNumber < 4) return '$weekNumber недели';
    if (weekNumber == 4) return '1 месяц';
    
    final months = weekNumber ~/ 4;
    final remainingWeeks = weekNumber % 4;
    
    if (remainingWeeks == 0) {
      return '$months ${_getMonthEnding(months)}';
    } else {
      return '$months ${_getMonthEnding(months)} $remainingWeeks ${_getWeekEnding(remainingWeeks)}';
    }
  }

  String _getMonthEnding(int months) {
    if (months == 1) return 'месяц';
    if (months >= 2 && months <= 4) return 'месяца';
    return 'месяцев';
  }

  String _getWeekEnding(int weeks) {
    if (weeks == 1) return 'неделя';
    return 'недели';
  }

  @override
  String toString() {
    return 'Week{weekNumber: $weekNumber, title: $title}';
  }
}
