import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tooth.dart';

/// Сервис для работы с зубами
class TeethService {
  static const String _teethKey = 'teeth';
  
  // 20 молочных зубов
  static const List<Map<String, dynamic>> _defaultTeeth = [
    // Верхняя челюсть (10 зубов)
    {'id': 'upper_1', 'name': 'Центральный резец', 'position': 'верх-1', 'positionNumber': 1, 'isUpper': true},
    {'id': 'upper_2', 'name': 'Центральный резец', 'position': 'верх-2', 'positionNumber': 2, 'isUpper': true},
    {'id': 'upper_3', 'name': 'Боковой резец', 'position': 'верх-3', 'positionNumber': 3, 'isUpper': true},
    {'id': 'upper_4', 'name': 'Боковой резец', 'position': 'верх-4', 'positionNumber': 4, 'isUpper': true},
    {'id': 'upper_5', 'name': 'Клык', 'position': 'верх-5', 'positionNumber': 5, 'isUpper': true},
    {'id': 'upper_6', 'name': 'Клык', 'position': 'верх-6', 'positionNumber': 6, 'isUpper': true},
    {'id': 'upper_7', 'name': 'Первый моляр', 'position': 'верх-7', 'positionNumber': 7, 'isUpper': true},
    {'id': 'upper_8', 'name': 'Первый моляр', 'position': 'верх-8', 'positionNumber': 8, 'isUpper': true},
    {'id': 'upper_9', 'name': 'Второй моляр', 'position': 'верх-9', 'positionNumber': 9, 'isUpper': true},
    {'id': 'upper_10', 'name': 'Второй моляр', 'position': 'верх-10', 'positionNumber': 10, 'isUpper': true},
    
    // Нижняя челюсть (10 зубов)
    {'id': 'lower_1', 'name': 'Центральный резец', 'position': 'низ-1', 'positionNumber': 1, 'isUpper': false},
    {'id': 'lower_2', 'name': 'Центральный резец', 'position': 'низ-2', 'positionNumber': 2, 'isUpper': false},
    {'id': 'lower_3', 'name': 'Боковой резец', 'position': 'низ-3', 'positionNumber': 3, 'isUpper': false},
    {'id': 'lower_4', 'name': 'Боковой резец', 'position': 'низ-4', 'positionNumber': 4, 'isUpper': false},
    {'id': 'lower_5', 'name': 'Клык', 'position': 'низ-5', 'positionNumber': 5, 'isUpper': false},
    {'id': 'lower_6', 'name': 'Клык', 'position': 'низ-6', 'positionNumber': 6, 'isUpper': false},
    {'id': 'lower_7', 'name': 'Первый моляр', 'position': 'низ-7', 'positionNumber': 7, 'isUpper': false},
    {'id': 'lower_8', 'name': 'Первый моляр', 'position': 'низ-8', 'positionNumber': 8, 'isUpper': false},
    {'id': 'lower_9', 'name': 'Второй моляр', 'position': 'низ-9', 'positionNumber': 9, 'isUpper': false},
    {'id': 'lower_10', 'name': 'Второй моляр', 'position': 'низ-10', 'positionNumber': 10, 'isUpper': false},
  ];

  /// Инициализация зубов (если ещё не созданы)
  Future<List<Tooth>> _initializeTeeth() async {
    return _defaultTeeth.map((data) => Tooth(
      id: data['id'] as String,
      name: data['name'] as String,
      position: data['position'] as String,
      positionNumber: data['positionNumber'] as int,
      isUpper: data['isUpper'] as bool,
    )).toList();
  }

  /// Получить все зубы
  Future<List<Tooth>> getTeeth() async {
    final prefs = await SharedPreferences.getInstance();
    final String? teethJson = prefs.getString(_teethKey);
    
    if (teethJson == null) {
      // Инициализируем зубы и сохраняем
      final teeth = await _initializeTeeth();
      await _saveTeeth(teeth);
      return teeth;
    }
    
    final List<dynamic> jsonList = json.decode(teethJson);
    return jsonList
        .map((json) => Tooth.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Обновить зуб
  Future<void> updateTooth(Tooth tooth) async {
    final teeth = await getTeeth();
    final index = teeth.indexWhere((t) => t.id == tooth.id);
    
    if (index != -1) {
      teeth[index] = tooth;
      await _saveTeeth(teeth);
    }
  }

  /// Сохранить зубы
  Future<void> _saveTeeth(List<Tooth> teeth) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = json.encode(
      teeth.map((t) => t.toJson()).toList(),
    );
    await prefs.setString(_teethKey, jsonString);
  }

  /// Сбросить все зубы (вернуть к начальному состоянию)
  Future<void> resetAllTeeth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_teethKey);
  }

  /// Получить прогресс прорезывания
  Future<Map<String, int>> getProgress() async {
    final teeth = await getTeeth();
    final erupted = teeth.where((t) => t.isErupted).length;
    final total = teeth.length;
    
    return {
      'erupted': erupted,
      'total': total,
    };
  }

  /// Информация о примерных сроках прорезывания
  static const Map<String, String> teethTimeline = {
    'Центральные резцы нижние': '6-10 месяцев',
    'Центральные резцы верхние': '8-12 месяцев',
    'Боковые резцы верхние': '9-13 месяцев',
    'Боковые резцы нижние': '10-16 месяцев',
    'Первые моляры': '13-19 месяцев',
    'Клыки': '16-22 месяца',
    'Вторые моляры': '25-33 месяца',
  };
}
