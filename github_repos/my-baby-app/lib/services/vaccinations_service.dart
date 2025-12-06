import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vaccination.dart';
import 'notifications_service.dart';

/// Статус прививки
enum VaccinationStatus {
  done, // сделана
  upcoming, // предстоящая
  overdue, // просроченная
}

/// Сервис для работы с прививками
class VaccinationsService {
  static const String _vaccinationsKey = 'vaccinations';
  
  final NotificationsService? _notificationsService;
  
  // Кэш календаря прививок
  List<Vaccination>? _calendar;

  VaccinationsService({NotificationsService? notificationsService})
      : _notificationsService = notificationsService;

  /// Загрузить календарь прививок из JSON
  Future<List<Vaccination>> _loadCalendar() async {
    if (_calendar != null) {
      return _calendar!;
    }

    final String jsonString = await rootBundle.loadString('assets/vaccinations_russia.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final List<dynamic> vaccinationsJson = jsonData['vaccinations'];
    
    _calendar = vaccinationsJson
        .map((json) => Vaccination.fromJson(json as Map<String, dynamic>))
        .toList();
    
    return _calendar!;
  }

  /// Получить все прививки с учётом состояния
  Future<List<Vaccination>> getVaccinations() async {
    // Загрузить календарь
    final calendar = await _loadCalendar();
    
    // Загрузить сохранённые данные о выполненных прививках
    final prefs = await SharedPreferences.getInstance();
    final String? savedJson = prefs.getString(_vaccinationsKey);
    
    if (savedJson == null) {
      return calendar;
    }
    
    final List<dynamic> savedList = json.decode(savedJson);
    final Map<String, Vaccination> savedMap = {
      for (var v in savedList.map((j) => Vaccination.fromJson(j))) v.id: v
    };
    
    // Объединить календарь с сохранёнными данными
    return calendar.map((v) {
      if (savedMap.containsKey(v.id)) {
        return savedMap[v.id]!;
      }
      return v;
    }).toList();
  }

  /// Запланировать уведомления для всех несделанных прививок
  Future<void> scheduleNotificationsForAll(DateTime birthDate) async {
    if (_notificationsService == null) return;

    final vaccinations = await getVaccinations();
    for (var vaccination in vaccinations) {
      if (!vaccination.isDone) {
        await _notificationsService!.scheduleVaccinationReminders(
          vaccination,
          birthDate,
        );
      }
    }
  }

  /// Обновить прививку
  Future<void> updateVaccination(Vaccination vaccination, {DateTime? birthDate}) async {
    final vaccinations = await getVaccinations();
    final index = vaccinations.indexWhere((v) => v.id == vaccination.id);
    
    if (index != -1) {
      final oldVaccination = vaccinations[index];
      vaccinations[index] = vaccination;
      await _saveVaccinations(vaccinations);

      // Если прививка отмечена как сделанная, отменить уведомления
      if (vaccination.isDone && !oldVaccination.isDone) {
        await _notificationsService?.cancelVaccinationReminders(vaccination.id);
      }
      // Если прививка снова несделанная, запланировать уведомления
      else if (!vaccination.isDone && oldVaccination.isDone && birthDate != null) {
        await _notificationsService?.scheduleVaccinationReminders(
          vaccination,
          birthDate,
        );
      }
    }
  }

  /// Добавить новую прививку (не из календаря)
  Future<void> addCustomVaccination(Vaccination vaccination, {DateTime? birthDate}) async {
    final vaccinations = await getVaccinations();
    vaccinations.add(vaccination);
    await _saveVaccinations(vaccinations);

    // Запланировать уведомления для новой прививки
    if (!vaccination.isDone && birthDate != null) {
      await _notificationsService?.scheduleVaccinationReminders(
        vaccination,
        birthDate,
      );
    }
  }

  /// Удалить прививку (только пользовательскую)
  Future<void> deleteVaccination(String id) async {
    final vaccinations = await getVaccinations();
    final calendar = await _loadCalendar();
    
    // Проверяем, что это не прививка из календаря
    if (calendar.any((v) => v.id == id)) {
      return; // Не удаляем прививки из календаря
    }
    
    vaccinations.removeWhere((v) => v.id == id);
    await _saveVaccinations(vaccinations);
  }

  /// Сбросить все прививки (вернуть к начальному состоянию)
  Future<void> resetAllVaccinations() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_vaccinationsKey);
    
    // Отменить все уведомления о прививках
    if (_notificationsService != null) {
      final vaccinations = await _loadCalendar();
      for (var vaccination in vaccinations) {
        await _notificationsService!.cancelVaccinationNotification(vaccination.id);
      }
    }
  }

  /// Сохранить прививки
  Future<void> _saveVaccinations(List<Vaccination> vaccinations) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = json.encode(
      vaccinations.map((v) => v.toJson()).toList(),
    );
    await prefs.setString(_vaccinationsKey, jsonString);
  }

  /// Рассчитать рекомендуемую дату на основе даты рождения
  DateTime calculateRecommendedDate(DateTime birthDate, int recommendedAgeMonths) {
    if (recommendedAgeMonths == 0) {
      return birthDate;
    }
    
    // Для дробных месяцев (например, 4.5)
    final int months = recommendedAgeMonths.floor();
    final double fraction = recommendedAgeMonths - months;
    final int additionalDays = (fraction * 30).round();
    
    return DateTime(
      birthDate.year,
      birthDate.month + months,
      birthDate.day + additionalDays,
    );
  }

  /// Определить статус прививки
  VaccinationStatus getVaccinationStatus(
    Vaccination vaccination,
    DateTime birthDate,
    DateTime currentDate,
  ) {
    if (vaccination.isDone) {
      return VaccinationStatus.done;
    }
    
    final recommendedDate = calculateRecommendedDate(
      birthDate,
      vaccination.recommendedAgeMonths,
    );
    
    // Просрочена, если прошло более 30 дней от рекомендуемой даты
    final daysSinceRecommended = currentDate.difference(recommendedDate).inDays;
    
    if (daysSinceRecommended > 30) {
      return VaccinationStatus.overdue;
    }
    
    return VaccinationStatus.upcoming;
  }

  /// Получить прогресс прививок
  Future<Map<String, int>> getProgress() async {
    final vaccinations = await getVaccinations();
    final done = vaccinations.where((v) => v.isDone).length;
    final total = vaccinations.length;
    
    return {
      'done': done,
      'total': total,
    };
  }
}
