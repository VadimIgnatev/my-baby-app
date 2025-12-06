import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/measurement.dart';

/// Сервис для работы с замерами физических показателей
class MeasurementsService {
  static const String _measurementsKey = 'measurements';
  
  // Кэш норм ВОЗ
  Map<String, dynamic>? _boysStandards;
  Map<String, dynamic>? _girlsStandards;

  /// Получить все замеры
  Future<List<Measurement>> getMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    final String? measurementsJson = prefs.getString(_measurementsKey);
    
    if (measurementsJson == null) {
      return [];
    }
    
    final List<dynamic> jsonList = json.decode(measurementsJson);
    return jsonList
        .map((json) => Measurement.fromJson(json as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Сортировка по дате (новые сверху)
  }

  /// Добавить новый замер
  Future<void> addMeasurement(Measurement measurement) async {
    final measurements = await getMeasurements();
    measurements.insert(0, measurement);
    await _saveMeasurements(measurements);
  }

  /// Обновить существующий замер
  Future<void> updateMeasurement(Measurement measurement) async {
    final measurements = await getMeasurements();
    final index = measurements.indexWhere((m) => m.id == measurement.id);
    
    if (index != -1) {
      measurements[index] = measurement;
      await _saveMeasurements(measurements);
    }
  }

  /// Удалить замер
  Future<void> deleteMeasurement(String id) async {
    final measurements = await getMeasurements();
    measurements.removeWhere((m) => m.id == id);
    await _saveMeasurements(measurements);
  }

  /// Удалить все замеры
  Future<void> deleteAllMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_measurementsKey);
  }

  /// Сохранить список замеров
  Future<void> _saveMeasurements(List<Measurement> measurements) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = measurements.map((m) => m.toJson()).toList();
    await prefs.setString(_measurementsKey, json.encode(jsonList));
  }

  /// Загрузить нормы ВОЗ для мальчиков
  Future<Map<String, dynamic>> _loadBoysStandards() async {
    if (_boysStandards != null) return _boysStandards!;
    
    final String data = await rootBundle.loadString('assets/who_standards_boys.json');
    _boysStandards = json.decode(data) as Map<String, dynamic>;
    return _boysStandards!;
  }

  /// Загрузить нормы ВОЗ для девочек
  Future<Map<String, dynamic>> _loadGirlsStandards() async {
    if (_girlsStandards != null) return _girlsStandards!;
    
    final String data = await rootBundle.loadString('assets/who_standards_girls.json');
    _girlsStandards = json.decode(data) as Map<String, dynamic>;
    return _girlsStandards!;
  }

  /// Получить нормы ВОЗ для заданного пола
  Future<Map<String, dynamic>> getWHOStandards(String gender) async {
    if (gender == 'boy' || gender == 'male' || gender == 'Мальчик') {
      return await _loadBoysStandards();
    } else {
      return await _loadGirlsStandards();
    }
  }

  /// Рассчитать возраст в месяцах на момент замера
  int calculateAgeInMonths(DateTime birthDate, DateTime measurementDate) {
    int months = (measurementDate.year - birthDate.year) * 12;
    months += measurementDate.month - birthDate.month;
    
    // Если день замера раньше дня рождения в текущем месяце, вычитаем месяц
    if (measurementDate.day < birthDate.day) {
      months--;
    }
    
    return months < 0 ? 0 : months;
  }

  /// Рассчитать перцентиль для заданного значения
  /// Возвращает приближённый перцентиль (0-100)
  double calculatePercentile({
    required double value,
    required int ageInMonths,
    required String gender,
    required String metric, // 'height', 'weight', 'headCircumference'
  }) {
    // Ограничиваем возраст до 24 месяцев
    if (ageInMonths > 24) ageInMonths = 24;
    if (ageInMonths < 0) ageInMonths = 0;

    // Загружаем нормы синхронно из кэша
    final standards = gender == 'boy' || gender == 'male' || gender == 'Мальчик'
        ? _boysStandards
        : _girlsStandards;

    if (standards == null) return 50.0; // Если данные не загружены, возвращаем средний перцентиль

    final List<dynamic> standardsList = standards['standards'] as List<dynamic>;
    final Map<String, dynamic> monthData = standardsList.firstWhere(
      (s) => s['month'] == ageInMonths,
      orElse: () => standardsList[0],
    ) as Map<String, dynamic>;

    final Map<String, dynamic> metricData = monthData[metric] as Map<String, dynamic>;
    final double p3 = (metricData['p3'] as num).toDouble();
    final double p50 = (metricData['p50'] as num).toDouble();
    final double p97 = (metricData['p97'] as num).toDouble();

    // Упрощённый расчёт перцентиля на основе интерполяции
    if (value <= p3) {
      // Ниже 3-го перцентиля
      final ratio = value / p3;
      return 3.0 * ratio.clamp(0, 1);
    } else if (value <= p50) {
      // Между 3-м и 50-м перцентилями
      final ratio = (value - p3) / (p50 - p3);
      return 3.0 + (47.0 * ratio);
    } else if (value <= p97) {
      // Между 50-м и 97-м перцентилями
      final ratio = (value - p50) / (p97 - p50);
      return 50.0 + (47.0 * ratio);
    } else {
      // Выше 97-го перцентиля
      final ratio = value / p97;
      final excess = (ratio - 1.0) * 3.0;
      return (97.0 + excess).clamp(97.0, 100.0);
    }
  }

  /// Получить данные норм ВОЗ для графика
  Future<Map<String, List<Map<String, double>>>> getWHOChartData(String gender) async {
    final standards = await getWHOStandards(gender);
    final List<dynamic> standardsList = standards['standards'] as List<dynamic>;

    final List<Map<String, double>> heightP3 = [];
    final List<Map<String, double>> heightP50 = [];
    final List<Map<String, double>> heightP97 = [];
    
    final List<Map<String, double>> weightP3 = [];
    final List<Map<String, double>> weightP50 = [];
    final List<Map<String, double>> weightP97 = [];
    
    final List<Map<String, double>> headP3 = [];
    final List<Map<String, double>> headP50 = [];
    final List<Map<String, double>> headP97 = [];

    for (var standard in standardsList) {
      final month = (standard['month'] as int).toDouble();
      
      // Рост
      final height = standard['height'] as Map<String, dynamic>;
      heightP3.add({'month': month, 'value': (height['p3'] as num).toDouble()});
      heightP50.add({'month': month, 'value': (height['p50'] as num).toDouble()});
      heightP97.add({'month': month, 'value': (height['p97'] as num).toDouble()});
      
      // Вес
      final weight = standard['weight'] as Map<String, dynamic>;
      weightP3.add({'month': month, 'value': (weight['p3'] as num).toDouble()});
      weightP50.add({'month': month, 'value': (weight['p50'] as num).toDouble()});
      weightP97.add({'month': month, 'value': (weight['p97'] as num).toDouble()});
      
      // Обхват головы
      final head = standard['headCircumference'] as Map<String, dynamic>;
      headP3.add({'month': month, 'value': (head['p3'] as num).toDouble()});
      headP50.add({'month': month, 'value': (head['p50'] as num).toDouble()});
      headP97.add({'month': month, 'value': (head['p97'] as num).toDouble()});
    }

    return {
      'heightP3': heightP3,
      'heightP50': heightP50,
      'heightP97': heightP97,
      'weightP3': weightP3,
      'weightP50': weightP50,
      'weightP97': weightP97,
      'headP3': headP3,
      'headP50': headP50,
      'headP97': headP97,
    };
  }

  /// Получить интерпретацию перцентиля на русском языке
  String getPercentileInterpretation(double percentile) {
    if (percentile < 3) {
      return 'значительно ниже среднего';
    } else if (percentile < 25) {
      return 'ниже среднего';
    } else if (percentile < 75) {
      return 'средний показатель';
    } else if (percentile < 97) {
      return 'выше среднего';
    } else {
      return 'значительно выше среднего';
    }
  }

  /// Проверка, находится ли значение за пределами нормы
  bool isOutOfNormalRange(double percentile) {
    return percentile < 3 || percentile > 97;
  }

  /// Предзагрузка норм ВОЗ в память (вызывать при инициализации)
  Future<void> preloadStandards() async {
    await _loadBoysStandards();
    await _loadGirlsStandards();
  }
}
