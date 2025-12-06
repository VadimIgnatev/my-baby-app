# Этап 4 (часть 2): Система локальных push-уведомлений

## Обзор

На этом этапе была реализована полноценная система локальных push-уведомлений для Flutter-приложения "Мой Малыш 0–2 года". Система автоматически напоминает родителям о важных событиях: прививках, замерах, упражнениях и завершении таймера белого шума.

## Реализованные функции

### 1. Типы уведомлений

#### Уведомления о прививках 💉
- **За 3 дня до прививки**: напоминание о предстоящей вакцинации
- **В день прививки**: напоминание в 9:00 утра
- Автоматическая отмена при отметке прививки как сделанной
- Планирование для всех несделанных прививок из календаря

#### Напоминания о замерах 📏
- **Еженедельные**: в выбранный день недели (по умолчанию понедельник)
- **Ежемесячные**: 1-го числа каждого месяца
- Настраиваемое время напоминания (по умолчанию 10:00)
- Напоминание о добавлении роста, веса и окружности головы

#### Напоминания об упражнениях 🤸
- **Ежедневные**: в настраиваемое время (по умолчанию 9:00)
- Напоминание о рекомендуемых упражнениях текущей недели развития

#### Уведомление о таймере ⏰
- Автоматическое уведомление при завершении таймера белого шума
- Только если приложение в фоне
- Автоматическая отмена при остановке таймера

### 2. Файловая структура

```
lib/
├── models/
│   ├── notification_settings.dart      # Модель настроек уведомлений
│   └── vaccination.dart                # Обновлена: добавлен getter ageInDays
├── services/
│   ├── notifications_service.dart      # Главный сервис управления уведомлениями
│   ├── vaccinations_service.dart       # Обновлён: интеграция с уведомлениями
│   └── audio_player_service.dart       # Обновлён: уведомления о таймере
└── screens/
    ├── notifications_settings_screen.dart  # Экран настроек уведомлений
    ├── dashboard_screen.dart              # Обновлён: карточка предстоящих напоминаний
    └── more_screen.dart                   # Обновлён: ссылка на настройки уведомлений
```

### 3. Модель NotificationSettings

**Файл**: `lib/models/notification_settings.dart`

```dart
class NotificationSettings {
  // Уведомления о прививках
  final bool vaccinationsEnabled;

  // Напоминания о замерах
  final bool measurementsEnabled;
  final MeasurementFrequency measurementFrequency;
  final int measurementWeekday;
  final TimeOfDay measurementTime;

  // Напоминания об упражнениях
  final bool exercisesEnabled;
  final TimeOfDay exerciseTime;

  // Уведомления о таймере
  final bool timerEnabled;
}
```

**Особенности**:
- Сохранение в `shared_preferences` через JSON
- Методы `toJson()` и `fromJson()` для сериализации
- Метод `copyWith()` для иммутабельных обновлений
- Enum `MeasurementFrequency` для выбора частоты напоминаний

### 4. NotificationsService

**Файл**: `lib/services/notifications_service.dart`

#### Основные возможности:

1. **Инициализация**
   - Настройка `flutter_local_notifications`
   - Инициализация timezone (Europe/Moscow)
   - Загрузка сохранённых настроек

2. **Управление разрешениями**
   - `requestPermissions()` - запрос разрешений (Android 13+, iOS)
   - `checkPermissions()` - проверка статуса разрешений

3. **Планирование уведомлений**
   - `scheduleVaccinationReminders()` - прививки (за 3 дня + в день)
   - `_scheduleMeasurementReminders()` - замеры (еженедельно/ежемесячно)
   - `_scheduleExerciseReminders()` - упражнения (ежедневно)
   - `scheduleTimerEndNotification()` - таймер белого шума

4. **Отмена уведомлений**
   - `cancelVaccinationReminders()` - для конкретной прививки
   - `cancelTimerNotification()` - уведомление о таймере
   - `cancelRemindersByType()` - по типу уведомления
   - `cancelAllReminders()` - все уведомления

5. **Дополнительные функции**
   - `showTestNotification()` - тестовое уведомление
   - `getPendingNotifications()` - список запланированных
   - `_onNotificationTapped()` - обработка нажатий

#### ID уведомлений:
- **1000-1999**: Прививки
- **2000**: Замеры
- **3000**: Упражнения
- **4000**: Таймер

### 5. Интеграция с VaccinationsService

**Обновлённый файл**: `lib/services/vaccinations_service.dart`

Изменения:
```dart
class VaccinationsService {
  final NotificationsService? _notificationsService;
  
  VaccinationsService({NotificationsService? notificationsService})
      : _notificationsService = notificationsService;
      
  // Новые методы:
  Future<void> scheduleNotificationsForAll(DateTime birthDate);
  
  // Обновлённые методы с автоматическим управлением уведомлениями:
  Future<void> updateVaccination(Vaccination vaccination, {DateTime? birthDate});
  Future<void> addCustomVaccination(Vaccination vaccination, {DateTime? birthDate});
}
```

**Автоматические действия**:
- При отметке прививки как сделанной → отмена уведомлений
- При добавлении новой прививки → планирование уведомлений
- При загрузке прививок → планирование для всех несделанных

### 6. Интеграция с AudioPlayerService

**Обновлённый файл**: `lib/services/audio_player_service.dart`

Изменения:
```dart
class AudioPlayerService extends ChangeNotifier {
  final NotificationsService? _notificationsService;
  
  AudioPlayerService({NotificationsService? notificationsService})
      : _notificationsService = notificationsService;
      
  // Обновлённые методы:
  void setTimer(Duration? duration) {
    // Планирование уведомления при установке таймера
  }
  
  Future<void> stop() async {
    // Отмена уведомления при остановке
  }
}
```

### 7. Экран настроек уведомлений

**Файл**: `lib/screens/notifications_settings_screen.dart`

#### Разделы UI:

1. **Промпт разрешений**
   - Показывается, если разрешения не предоставлены
   - Кнопка для запроса разрешений
   - Информативное описание

2. **Уведомления о прививках**
   - Простой переключатель вкл/выкл
   - Иконка: 💉 (красная)

3. **Напоминания о замерах**
   - Переключатель вкл/выкл
   - Выбор частоты (еженедельно/ежемесячно)
   - Выбор дня недели (для еженедельных)
   - Выбор времени (TimePicker)
   - Иконка: 📏 (синяя)

4. **Напоминания об упражнениях**
   - Переключатель вкл/выкл
   - Выбор времени (TimePicker)
   - Иконка: 🤸 (зелёная)

5. **Уведомления о таймере**
   - Простой переключатель вкл/выкл
   - Иконка: ⏰ (фиолетовая)

6. **Тестирование**
   - Кнопка "Отправить тестовое уведомление"
   - Для проверки работоспособности

### 8. Обновление Dashboard

**Обновлённый файл**: `lib/screens/dashboard_screen.dart`

Добавлена **карточка "Предстоящие напоминания"**:
- Показывается только если есть запланированные уведомления
- Отображает количество напоминаний
- Список первых 3 напоминаний с иконками
- Клик открывает настройки уведомлений
- Красивый дизайн с градиентом (оранжевый)

### 9. Интеграция в main.dart

**Обновлённый файл**: `lib/main.dart`

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация локализации
  await initializeDateFormatting('ru', null);
  
  // Создание и инициализация NotificationsService
  final notificationsService = NotificationsService();
  await notificationsService.initialize();
  await notificationsService.checkPermissions();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider.value(value: notificationsService),
        ChangeNotifierProxyProvider<NotificationsService, AudioPlayerService>(
          create: (context) => AudioPlayerService(
            notificationsService: notificationsService,
          ),
          update: (context, notifications, audio) =>
              audio ?? AudioPlayerService(notificationsService: notifications),
        ),
      ],
      child: const MyBabyApp(),
    ),
  );
}
```

### 10. Навигация

**Обновлённый файл**: `lib/screens/more_screen.dart`

Добавлен раздел **"Уведомления"** с карточкой:
- Заголовок: "Настройки уведомлений"
- Подзаголовок: "Напоминания о прививках, замерах и упражнениях"
- Иконка: 🔔
- Клик → `NotificationsSettingsScreen`

## Технические детали

### Зависимости

**pubspec.yaml**:
```yaml
dependencies:
  flutter_local_notifications: ^17.0.0
  timezone: ^0.9.2
```

### Timezone

Используется **Europe/Moscow** (UTC+3) для корректного планирования уведомлений для российских пользователей.

### Периодичность уведомлений

- **Прививки**: разовые (за 3 дня + в день)
- **Замеры**: повторяющиеся (еженедельно/ежемесячно)
- **Упражнения**: повторяющиеся (ежедневно)
- **Таймер**: разовые (через заданное время)

### Обработка разрешений

#### Android 13+
Требуется явный запрос разрешения через:
```dart
androidPlugin.requestNotificationsPermission()
```

#### iOS
Запрос разрешений через:
```dart
iosPlugin.requestPermissions(
  alert: true,
  badge: true,
  sound: true,
)
```

#### Web
Уведомления не поддерживаются (graceful degradation)

### Persistance

Настройки уведомлений сохраняются в `shared_preferences` в формате JSON:
```json
{
  "vaccinationsEnabled": true,
  "measurementsEnabled": true,
  "measurementFrequency": "weekly",
  "measurementWeekday": 1,
  "measurementTimeHour": 10,
  "measurementTimeMinute": 0,
  "exercisesEnabled": true,
  "exerciseTimeHour": 9,
  "exerciseTimeMinute": 0,
  "timerEnabled": true
}
```

## Пользовательский опыт

### Первый запуск

1. При первом открытии настроек уведомлений появляется промпт с запросом разрешений
2. После предоставления разрешений пользователь видит все настройки
3. Настройки по умолчанию уже активны (замеры по понедельникам в 10:00, упражнения в 9:00)

### Взаимодействие

1. **Dashboard**: 
   - Карточка "Предстоящие напоминания" показывает активные уведомления
   - Клик на карточку → настройки уведомлений

2. **Настройки (Ещё)**:
   - Раздел "Уведомления" → настройки уведомлений

3. **Настройки уведомлений**:
   - Переключатели для каждого типа
   - Настройка времени через нативные пикеры
   - Тестовая кнопка для проверки

### Автоматизация

Система полностью автоматическая:
- Уведомления планируются при создании профиля
- При изменении настроек уведомления пересоздаются
- При отметке прививки уведомления отменяются
- При запуске таймера планируется уведомление о завершении

## Тестирование

### Функция тестирования

В настройках уведомлений есть кнопка **"Отправить тестовое уведомление"**, которая:
- Показывает уведомление немедленно
- Помогает проверить, работают ли уведомления
- Показывает snackbar с подтверждением

### Отладка

Для отладки используются `debugPrint` сообщения:
```dart
debugPrint('NotificationsService: запланировано напоминание о замерах на $scheduledDate');
```

## Будущие улучшения

1. **Rich notifications**:
   - Изображения в уведомлениях
   - Действия (кнопки) прямо в уведомлении
   - Большой текст с подробностями

2. **Умные напоминания**:
   - Адаптивное время на основе активности пользователя
   - Группировка связанных напоминаний

3. **Статистика**:
   - История отправленных уведомлений
   - Метрики открытия уведомлений

4. **Кастомизация**:
   - Выбор звука уведомления
   - Настройка вибрации
   - Персонализация текста

5. **Интеграция с календарём**:
   - Добавление напоминаний в системный календарь
   - Синхронизация с Google Calendar

## Ограничения

1. **Web**: Уведомления не работают на веб-платформе
2. **Background**: Некоторые Android производители могут ограничивать фоновые уведомления
3. **Battery optimization**: Может потребоваться отключение оптимизации батареи для надёжной работы

## Выводы

Система уведомлений полностью интегрирована в приложение и предоставляет родителям удобный способ не забывать о важных моментах в развитии ребёнка. Все типы уведомлений настраиваются независимо, а система автоматически управляет планированием и отменой уведомлений в зависимости от действий пользователя.
