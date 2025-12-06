import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/baby_profile.dart';

/// Сервис для работы с локальным хранилищем
class StorageService {
  static const String _onboardingKey = 'onboarding_completed';
  static const String _profileKey = 'baby_profile';

  /// Проверка, пройден ли онбординг
  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  /// Отметка онбординга как пройденного
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  /// Сохранение профиля ребёнка
  Future<void> saveBabyProfile(BabyProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(profile.toJson());
    await prefs.setString(_profileKey, jsonString);
  }

  /// Загрузка профиля ребёнка
  Future<BabyProfile?> loadBabyProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_profileKey);
    
    if (jsonString == null) {
      return null;
    }
    
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return BabyProfile.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Проверка, создан ли профиль
  Future<bool> hasProfile() async {
    final profile = await loadBabyProfile();
    return profile != null;
  }

  /// Удаление профиля
  Future<void> deleteProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }

  /// Сброс всех данных (для отладки)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
