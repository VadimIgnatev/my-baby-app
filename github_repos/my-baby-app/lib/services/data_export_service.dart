import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'storage_service.dart';
import 'measurements_service.dart';
import 'vaccinations_service.dart';
import 'teeth_service.dart';
import 'health_records_service.dart';
import 'weeks_service.dart';
import '../models/baby_profile.dart';

/// Сервис для экспорта, импорта и очистки данных приложения
class DataExportService {
  final StorageService _storageService = StorageService();

  /// Экспортировать все данные в JSON
  Future<Map<String, dynamic>> exportAllData() async {
    try {
      // Профиль ребёнка
      final BabyProfile? profile = await _storageService.loadBabyProfile();

      // Замеры
      final measurementsService = MeasurementsService();
      final measurements = await measurementsService.getMeasurements();

      // Прививки
      final vaccinationsService = VaccinationsService();
      final vaccinations = await vaccinationsService.getVaccinations();

      // Зубы
      final teethService = TeethService();
      final teeth = await teethService.getTeeth();

      // Записи о здоровье
      final healthRecordsService = HealthRecordsService();
      final healthRecords = await healthRecordsService.getRecords();

      // Прогресс по навыкам развития
      final weeksService = WeeksService();
      final allWeeks = await weeksService.getAllWeeks();
      final skillsProgress = <String, List<String>>{};
      
      for (var week in allWeeks) {
        final completedSkills = await weeksService.getCompletedSkills(week.weekNumber);
        if (completedSkills.isNotEmpty) {
          skillsProgress['week_${week.weekNumber}'] = completedSkills;
        }
      }

      // Создание JSON структуры
      final data = {
        'export_date': DateTime.now().toIso8601String(),
        'app_version': '1.0.0',
        'profile': profile?.toJson(),
        'measurements': measurements.map((m) => m.toJson()).toList(),
        'vaccinations': vaccinations.map((v) => v.toJson()).toList(),
        'teeth': teeth.map((t) => t.toJson()).toList(),
        'health_records': healthRecords.map((hr) => hr.toJson()).toList(),
        'skills_progress': skillsProgress,
      };

      return data;
    } catch (e) {
      throw Exception('Ошибка при экспорте данных: $e');
    }
  }

  /// Создать JSON файл и вернуть путь к нему
  Future<String> createJsonFile() async {
    try {
      final data = await exportAllData();
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      // Получение директории для сохранения
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final fileName = 'my_baby_backup_$timestamp.json';
      final file = File('${directory.path}/$fileName');

      // Запись в файл
      await file.writeAsString(jsonString);

      return file.path;
    } catch (e) {
      throw Exception('Ошибка при создании файла: $e');
    }
  }

  /// Поделиться данными через Share API
  Future<void> shareData() async {
    try {
      final filePath = await createJsonFile();
      final file = XFile(filePath);
      
      await Share.shareXFiles(
        [file],
        subject: 'Резервная копия данных - Мой Малыш',
        text: 'Резервная копия данных приложения "Мой Малыш 0–2 года"',
      );
    } catch (e) {
      throw Exception('Ошибка при шаринге данных: $e');
    }
  }

  /// Импортировать данные из JSON (заглушка для будущего)
  Future<bool> importData(String jsonString) async {
    try {
      // TODO: Реализовать импорт данных
      // Парсинг JSON
      // Валидация данных
      // Сохранение в соответствующие сервисы
      return false;
    } catch (e) {
      throw Exception('Ошибка при импорте данных: $e');
    }
  }

  /// Очистить все данные приложения
  Future<void> clearAllData() async {
    try {
      // Очистка всех сервисов
      await _storageService.clearAll();
      
      final measurementsService = MeasurementsService();
      await measurementsService.deleteAllMeasurements();

      final vaccinationsService = VaccinationsService();
      await vaccinationsService.resetAllVaccinations();

      final teethService = TeethService();
      await teethService.resetAllTeeth();

      final healthRecordsService = HealthRecordsService();
      await healthRecordsService.deleteAllRecords();

      final weeksService = WeeksService();
      await weeksService.clearProgress();
    } catch (e) {
      throw Exception('Ошибка при очистке данных: $e');
    }
  }

  /// Получить статистику использования приложения
  Future<Map<String, int>> getUsageStatistics() async {
    try {
      final measurementsService = MeasurementsService();
      final measurements = await measurementsService.getMeasurements();

      final vaccinationsService = VaccinationsService();
      final vaccinations = await vaccinationsService.getVaccinations();
      final completedVaccinations = vaccinations.where((v) => v.isDone).length;

      final teethService = TeethService();
      final teeth = await teethService.getTeeth();
      final eruptedTeeth = teeth.where((t) => t.hasErupted).length;

      final weeksService = WeeksService();
      final allWeeks = await weeksService.getAllWeeks();
      int totalCompletedSkills = 0;
      for (var week in allWeeks) {
        final completedSkills = await weeksService.getCompletedSkills(week.weekNumber);
        totalCompletedSkills += completedSkills.length;
      }

      final healthRecordsService = HealthRecordsService();
      final healthRecords = await healthRecordsService.getRecords();

      return {
        'measurements': measurements.length,
        'vaccinations': completedVaccinations,
        'teeth': eruptedTeeth,
        'skills': totalCompletedSkills,
        'health_records': healthRecords.length,
      };
    } catch (e) {
      return {
        'measurements': 0,
        'vaccinations': 0,
        'teeth': 0,
        'skills': 0,
        'health_records': 0,
      };
    }
  }
}
