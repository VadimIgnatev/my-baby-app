import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/health_record.dart';

/// Сервис для работы с записями о здоровье
class HealthRecordsService {
  static const String _recordsKey = 'health_records';

  /// Получить все записи
  Future<List<HealthRecord>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final String? recordsJson = prefs.getString(_recordsKey);
    
    if (recordsJson == null) {
      return [];
    }
    
    final List<dynamic> jsonList = json.decode(recordsJson);
    return jsonList
        .map((json) => HealthRecord.fromJson(json as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Сортировка по дате (новые сверху)
  }

  /// Добавить новую запись
  Future<void> addRecord(HealthRecord record) async {
    final records = await getRecords();
    records.insert(0, record);
    await _saveRecords(records);
  }

  /// Обновить запись
  Future<void> updateRecord(HealthRecord record) async {
    final records = await getRecords();
    final index = records.indexWhere((r) => r.id == record.id);
    
    if (index != -1) {
      records[index] = record;
      await _saveRecords(records);
    }
  }

  /// Удалить запись
  Future<void> deleteRecord(String id) async {
    final records = await getRecords();
    records.removeWhere((r) => r.id == id);
    await _saveRecords(records);
  }

  /// Удалить все записи о здоровье
  Future<void> deleteAllRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recordsKey);
  }

  /// Сохранить записи
  Future<void> _saveRecords(List<HealthRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString = json.encode(
      records.map((r) => r.toJson()).toList(),
    );
    await prefs.setString(_recordsKey, jsonString);
  }

  /// Получить записи по типу
  Future<List<HealthRecord>> getRecordsByType(HealthRecordType type) async {
    final records = await getRecords();
    return records.where((r) => r.type == type).toList();
  }

  /// Получить данные для графика температуры за последние N дней
  Future<List<HealthRecord>> getTemperatureRecords(int days) async {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    
    final records = await getRecordsByType(HealthRecordType.temperature);
    return records
        .where((r) => r.date.isAfter(startDate))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date)); // Сортировка по возрастанию для графика
  }
}
