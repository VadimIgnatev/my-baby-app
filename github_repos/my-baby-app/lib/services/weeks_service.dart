import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/week.dart';

/// Сервис для работы с данными о неделях развития ребёнка
class WeeksService {
  static const String _progressKey = 'skills_progress';
  
  List<Week>? _weeks;
  Map<int, List<int>>? _skillsProgress; // weekNumber -> [список индексов отмеченных навыков]

  /// Загрузка данных из weeks.json
  Future<void> loadWeeks() async {
    if (_weeks != null) return; // Данные уже загружены

    try {
      // Загружаем JSON из assets
      final String jsonString = await rootBundle.loadString('assets/weeks.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Парсим недели
      _weeks = [];
      for (int i = 1; i <= 104; i++) {
        final weekKey = 'week_$i';
        if (jsonData.containsKey(weekKey)) {
          _weeks!.add(Week.fromJson(i, jsonData[weekKey]));
        }
      }

      // Сортируем по номеру недели (на всякий случай)
      _weeks!.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
    } catch (e) {
      print('Ошибка загрузки данных о неделях: $e');
      _weeks = [];
    }
  }

  /// Получить список всех недель
  Future<List<Week>> getAllWeeks() async {
    await loadWeeks();
    return _weeks ?? [];
  }

  /// Получить неделю по номеру
  Future<Week?> getWeekByNumber(int weekNumber) async {
    await loadWeeks();
    try {
      return _weeks?.firstWhere((week) => week.weekNumber == weekNumber);
    } catch (e) {
      return null;
    }
  }

  /// Загрузить прогресс по навыкам из локального хранилища
  Future<void> loadSkillsProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final String? progressJson = prefs.getString(_progressKey);
    
    if (progressJson != null) {
      try {
        final Map<String, dynamic> decoded = json.decode(progressJson);
        _skillsProgress = decoded.map(
          (key, value) => MapEntry(
            int.parse(key),
            List<int>.from(value),
          ),
        );
      } catch (e) {
        print('Ошибка загрузки прогресса: $e');
        _skillsProgress = {};
      }
    } else {
      _skillsProgress = {};
    }
  }

  /// Сохранить прогресс по навыкам
  Future<void> saveSkillsProgress() async {
    if (_skillsProgress == null) return;

    final prefs = await SharedPreferences.getInstance();
    final String progressJson = json.encode(
      _skillsProgress!.map((key, value) => MapEntry(key.toString(), value)),
    );
    await prefs.setString(_progressKey, progressJson);
  }

  /// Получить список отмеченных навыков для недели
  Future<List<int>> getCompletedSkills(int weekNumber) async {
    if (_skillsProgress == null) {
      await loadSkillsProgress();
    }
    return _skillsProgress?[weekNumber] ?? [];
  }

  /// Переключить статус навыка (отметить/снять отметку)
  Future<void> toggleSkill(int weekNumber, int skillIndex) async {
    if (_skillsProgress == null) {
      await loadSkillsProgress();
    }

    final completedSkills = _skillsProgress![weekNumber] ?? [];
    
    if (completedSkills.contains(skillIndex)) {
      completedSkills.remove(skillIndex);
    } else {
      completedSkills.add(skillIndex);
    }

    _skillsProgress![weekNumber] = completedSkills;
    await saveSkillsProgress();
  }

  /// Проверить, отмечен ли навык
  Future<bool> isSkillCompleted(int weekNumber, int skillIndex) async {
    final completedSkills = await getCompletedSkills(weekNumber);
    return completedSkills.contains(skillIndex);
  }

  /// Получить процент освоенных навыков для недели
  Future<double> getWeekProgress(int weekNumber) async {
    final week = await getWeekByNumber(weekNumber);
    if (week == null) return 0.0;

    final skills = week.getSkills();
    if (skills.isEmpty) return 0.0;

    final completedSkills = await getCompletedSkills(weekNumber);
    return completedSkills.length / skills.length;
  }

  /// Рассчитать текущую неделю ребёнка по дате рождения
  static int calculateCurrentWeek(DateTime birthDate) {
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    final weeks = (difference.inDays / 7).floor();
    
    // Ограничиваем диапазон 0-104 недели
    if (weeks < 0) return 0;
    if (weeks > 104) return 104;
    return weeks;
  }

  /// Очистить весь прогресс
  Future<void> clearProgress() async {
    _skillsProgress = {};
    await saveSkillsProgress();
  }
}
