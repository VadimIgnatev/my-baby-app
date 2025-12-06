import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_settings.dart';
import '../models/vaccination.dart';

/// Типы уведомлений
enum NotificationType {
  vaccination,
  measurement,
  exercise,
  timer,
}

/// Сервис для управления локальными уведомлениями
class NotificationsService extends ChangeNotifier {
  static const String _settingsKey = 'notification_settings';
  
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  NotificationSettings _settings = const NotificationSettings();
  bool _initialized = false;
  bool _permissionsGranted = false;

  NotificationSettings get settings => _settings;
  bool get initialized => _initialized;
  bool get permissionsGranted => _permissionsGranted;

  /// ID для уведомлений
  static const int _vaccinationBaseId = 1000;
  static const int _measurementId = 2000;
  static const int _exerciseId = 3000;
  static const int _timerId = 4000;

  /// Инициализация сервиса
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Инициализация timezone
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Europe/Moscow'));

      // Настройки для Android
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // Настройки для iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      // Общие настройки инициализации
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Инициализация плагина с обработчиком нажатий
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Загрузка настроек
      await _loadSettings();

      _initialized = true;
      debugPrint('NotificationsService: инициализация завершена');
      notifyListeners();
    } catch (e) {
      debugPrint('NotificationsService: ошибка инициализации - $e');
    }
  }

  /// Запрос разрешений на уведомления
  Future<bool> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        // Android 13+ требует явного разрешения
        final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        
        if (androidPlugin != null) {
          _permissionsGranted = await androidPlugin.requestNotificationsPermission() ?? false;
        } else {
          _permissionsGranted = true; // Старые версии Android
        }
      } else if (Platform.isIOS) {
        // iOS запрос разрешений
        final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        
        if (iosPlugin != null) {
          _permissionsGranted = await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ?? false;
        }
      } else {
        _permissionsGranted = false; // Web и другие платформы
      }

      notifyListeners();
      return _permissionsGranted;
    } catch (e) {
      debugPrint('NotificationsService: ошибка запроса разрешений - $e');
      return false;
    }
  }

  /// Проверка разрешений
  Future<bool> checkPermissions() async {
    try {
      if (Platform.isAndroid) {
        final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        
        if (androidPlugin != null) {
          _permissionsGranted = await androidPlugin.areNotificationsEnabled() ?? false;
        } else {
          _permissionsGranted = true;
        }
      } else if (Platform.isIOS) {
        // Для iOS предполагаем, что разрешения есть если не было явного отказа
        _permissionsGranted = true;
      }

      notifyListeners();
      return _permissionsGranted;
    } catch (e) {
      debugPrint('NotificationsService: ошибка проверки разрешений - $e');
      return false;
    }
  }

  /// Загрузка настроек из SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? settingsJson = prefs.getString(_settingsKey);
      
      if (settingsJson != null) {
        final Map<String, dynamic> json = jsonDecode(settingsJson);
        _settings = NotificationSettings.fromJson(json);
        debugPrint('NotificationsService: настройки загружены - $_settings');
      }
    } catch (e) {
      debugPrint('NotificationsService: ошибка загрузки настроек - $e');
    }
  }

  /// Сохранение настроек в SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String settingsJson = jsonEncode(_settings.toJson());
      await prefs.setString(_settingsKey, settingsJson);
      debugPrint('NotificationsService: настройки сохранены');
    } catch (e) {
      debugPrint('NotificationsService: ошибка сохранения настроек - $e');
    }
  }

  /// Обновление настроек
  Future<void> updateSettings(NotificationSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    notifyListeners();

    // Перепланировать уведомления в соответствии с новыми настройками
    await _rescheduleNotifications();
  }

  /// Перепланирование всех уведомлений
  Future<void> _rescheduleNotifications() async {
    // Отменить все текущие уведомления
    await cancelAllReminders();

    // Запланировать новые в соответствии с настройками
    if (_settings.measurementsEnabled) {
      await _scheduleMeasurementReminders();
    }

    if (_settings.exercisesEnabled) {
      await _scheduleExerciseReminders();
    }
  }

  /// Планирование напоминаний о замерах
  Future<void> _scheduleMeasurementReminders() async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledDate;

      if (_settings.measurementFrequency == MeasurementFrequency.weekly) {
        // Еженедельное напоминание
        scheduledDate = _nextWeekday(
          now,
          _settings.measurementWeekday,
          _settings.measurementTime,
        );
      } else {
        // Ежемесячное напоминание (1-го числа каждого месяца)
        scheduledDate = tz.TZDateTime(
          tz.local,
          now.month == 12 ? now.year + 1 : now.year,
          now.month == 12 ? 1 : now.month + 1,
          1,
          _settings.measurementTime.hour,
          _settings.measurementTime.minute,
        );

        // Если уже прошло в этом месяце, запланировать на следующий
        if (scheduledDate.isBefore(now)) {
          scheduledDate = tz.TZDateTime(
            tz.local,
            scheduledDate.month == 12 ? scheduledDate.year + 1 : scheduledDate.year,
            scheduledDate.month == 12 ? 1 : scheduledDate.month + 1,
            1,
            _settings.measurementTime.hour,
            _settings.measurementTime.minute,
          );
        }
      }

      await _notifications.zonedSchedule(
        _measurementId,
        'Напоминание о замерах',
        'Пора добавить новые замеры роста и веса малыша! 📏',
        scheduledDate,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: _settings.measurementFrequency == MeasurementFrequency.weekly
            ? DateTimeComponents.dayOfWeekAndTime
            : DateTimeComponents.dayOfMonthAndTime,
        payload: 'measurements',
      );

      debugPrint('NotificationsService: запланировано напоминание о замерах на $scheduledDate');
    } catch (e) {
      debugPrint('NotificationsService: ошибка планирования напоминаний о замерах - $e');
    }
  }

  /// Планирование напоминаний об упражнениях
  Future<void> _scheduleExerciseReminders() async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      
      // Ежедневное напоминание
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        _settings.exerciseTime.hour,
        _settings.exerciseTime.minute,
      );

      // Если время уже прошло сегодня, запланировать на завтра
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        _exerciseId,
        'Напоминание об упражнениях',
        'Не забудьте сделать упражнения с малышом сегодня! 🤸',
        scheduledDate,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'exercises',
      );

      debugPrint('NotificationsService: запланировано напоминание об упражнениях на $scheduledDate');
    } catch (e) {
      debugPrint('NotificationsService: ошибка планирования напоминаний об упражнениях - $e');
    }
  }

  /// Планирование напоминаний о прививках
  Future<void> scheduleVaccinationReminders(
    Vaccination vaccination,
    DateTime birthDate,
  ) async {
    if (!_settings.vaccinationsEnabled || vaccination.isDone) {
      return;
    }

    try {
      final vaccinationDate = _calculateVaccinationDate(vaccination, birthDate);
      final now = DateTime.now();

      // Уведомление за 3 дня
      final threeDaysBefore = vaccinationDate.subtract(const Duration(days: 3));
      if (threeDaysBefore.isAfter(now)) {
        final scheduledDate = tz.TZDateTime.from(threeDaysBefore, tz.local);
        
        await _notifications.zonedSchedule(
          _vaccinationBaseId + vaccination.id.hashCode,
          'Скоро прививка!',
          'Через 3 дня рекомендуется сделать прививку: ${vaccination.name} 💉',
          scheduledDate,
          _notificationDetails(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'vaccination_${vaccination.id}',
        );

        debugPrint('NotificationsService: запланировано напоминание о прививке за 3 дня - ${vaccination.name}');
      }

      // Уведомление в день прививки
      if (vaccinationDate.isAfter(now)) {
        final scheduledDate = tz.TZDateTime(
          tz.local,
          vaccinationDate.year,
          vaccinationDate.month,
          vaccinationDate.day,
          9, // 9:00 утра
          0,
        );

        await _notifications.zonedSchedule(
          _vaccinationBaseId + vaccination.id.hashCode + 1,
          'Сегодня прививка!',
          'Сегодня рекомендуется сделать прививку: ${vaccination.name} 💉',
          scheduledDate,
          _notificationDetails(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'vaccination_${vaccination.id}',
        );

        debugPrint('NotificationsService: запланировано напоминание о прививке в день - ${vaccination.name}');
      }
    } catch (e) {
      debugPrint('NotificationsService: ошибка планирования напоминаний о прививке - $e');
    }
  }

  /// Планирование уведомления об окончании таймера
  Future<void> scheduleTimerEndNotification(Duration duration) async {
    if (!_settings.timerEnabled) {
      return;
    }

    try {
      final scheduledDate = tz.TZDateTime.now(tz.local).add(duration);

      await _notifications.zonedSchedule(
        _timerId,
        'Таймер завершён',
        'Воспроизведение белого шума завершено ⏰',
        scheduledDate,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'timer',
      );

      debugPrint('NotificationsService: запланировано уведомление о таймере через ${duration.inMinutes} минут');
    } catch (e) {
      debugPrint('NotificationsService: ошибка планирования уведомления о таймере - $e');
    }
  }

  /// Отмена напоминаний о прививке
  Future<void> cancelVaccinationReminders(String vaccinationId) async {
    try {
      await _notifications.cancel(_vaccinationBaseId + vaccinationId.hashCode);
      await _notifications.cancel(_vaccinationBaseId + vaccinationId.hashCode + 1);
      debugPrint('NotificationsService: отменены напоминания о прививке $vaccinationId');
    } catch (e) {
      debugPrint('NotificationsService: ошибка отмены напоминаний о прививке - $e');
    }
  }

  /// Отмена уведомления о таймере
  Future<void> cancelTimerNotification() async {
    try {
      await _notifications.cancel(_timerId);
      debugPrint('NotificationsService: отменено уведомление о таймере');
    } catch (e) {
      debugPrint('NotificationsService: ошибка отмены уведомления о таймере - $e');
    }
  }

  /// Отмена уведомлений по типу
  Future<void> cancelRemindersByType(NotificationType type) async {
    try {
      switch (type) {
        case NotificationType.measurement:
          await _notifications.cancel(_measurementId);
          break;
        case NotificationType.exercise:
          await _notifications.cancel(_exerciseId);
          break;
        case NotificationType.vaccination:
          // Отменить все уведомления о прививках (сложнее, т.к. их много)
          await cancelAllReminders();
          break;
        case NotificationType.timer:
          await cancelTimerNotification();
          break;
      }
      debugPrint('NotificationsService: отменены напоминания типа $type');
    } catch (e) {
      debugPrint('NotificationsService: ошибка отмены напоминаний типа $type - $e');
    }
  }

  /// Отмена всех напоминаний
  Future<void> cancelAllReminders() async {
    try {
      await _notifications.cancelAll();
      debugPrint('NotificationsService: все напоминания отменены');
    } catch (e) {
      debugPrint('NotificationsService: ошибка отмены всех напоминаний - $e');
    }
  }

  /// Отправка тестового уведомления
  Future<void> showTestNotification() async {
    try {
      await _notifications.show(
        99999,
        'Тестовое уведомление',
        'Уведомления работают правильно! ✅',
        _notificationDetails(),
        payload: 'test',
      );
      debugPrint('NotificationsService: тестовое уведомление отправлено');
    } catch (e) {
      debugPrint('NotificationsService: ошибка отправки тестового уведомления - $e');
    }
  }

  /// Получение списка запланированных уведомлений
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      debugPrint('NotificationsService: ошибка получения списка уведомлений - $e');
      return [];
    }
  }

  /// Детали уведомления
  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'my_baby_app_channel',
        'Напоминания',
        channelDescription: 'Напоминания о прививках, замерах и упражнениях',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Обработчик нажатия на уведомление
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    debugPrint('NotificationsService: нажатие на уведомление с payload: $payload');
    
    // TODO: Навигация будет реализована через GlobalKey<NavigatorState>
    // в main.dart после интеграции
  }

  /// Вычисление даты прививки на основе возраста
  DateTime _calculateVaccinationDate(Vaccination vaccination, DateTime birthDate) {
    return birthDate.add(Duration(days: vaccination.ageInDays));
  }

  /// Вычисление следующего дня недели
  tz.TZDateTime _nextWeekday(
    tz.TZDateTime from,
    int weekday,
    TimeOfDay time,
  ) {
    var scheduledDate = tz.TZDateTime(
      tz.local,
      from.year,
      from.month,
      from.day,
      time.hour,
      time.minute,
    );

    // Добавить дни до нужного дня недели
    while (scheduledDate.weekday != weekday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Если время уже прошло, взять следующую неделю
    if (scheduledDate.isBefore(from)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }

    return scheduledDate;
  }
}
