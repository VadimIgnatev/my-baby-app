# 🏗️ Архитектура приложения "Мой Малыш 0–2 года"

## 📂 Структура проекта

```
my_baby_app/
├── lib/
│   ├── models/              # Модели данных
│   │   └── baby_profile.dart
│   ├── screens/             # Экраны приложения
│   │   ├── onboarding_screen.dart
│   │   ├── create_profile_screen.dart
│   │   ├── main_screen.dart
│   │   ├── dashboard_screen.dart
│   │   ├── development_screen.dart
│   │   ├── measurements_screen.dart
│   │   ├── health_screen.dart
│   │   └── more_screen.dart
│   ├── services/            # Бизнес-логика и сервисы
│   │   ├── storage_service.dart
│   │   └── theme_provider.dart
│   ├── theme/               # Конфигурация тем
│   │   └── app_theme.dart
│   ├── widgets/             # Переиспользуемые виджеты
│   └── main.dart            # Точка входа
├── test/                    # Тесты
│   └── widget_test.dart
├── web/                     # Конфигурация для Web
│   ├── index.html
│   └── manifest.json
├── pubspec.yaml             # Зависимости
└── README.md
```

## 🎯 Архитектурные принципы

### 1. Разделение ответственности (Separation of Concerns)

- **Models** - чистые модели данных без бизнес-логики
- **Screens** - UI компоненты и взаимодействие с пользователем
- **Services** - бизнес-логика, работа с API и хранилищем
- **Theme** - визуальное оформление приложения

### 2. State Management

**Provider** - используется для управления глобальным состоянием:
- `ThemeProvider` - управление темой приложения (светлая/тёмная)

### 3. Local Storage

**SharedPreferences** - для хранения:
- Флаг завершения онбординга
- Профиль ребёнка (JSON)
- Настройки темы

## 🔄 Поток данных

```
User Input → Screen → Service → Storage → Screen → UI Update
```

### Пример: Создание профиля
1. Пользователь заполняет форму (`CreateProfileScreen`)
2. Нажимает "Сохранить профиль"
3. Данные передаются в `StorageService.saveBabyProfile()`
4. Сервис сохраняет данные в `SharedPreferences`
5. Навигация на `MainScreen`
6. `DashboardScreen` загружает профиль и отображает

## 🎨 UI Компоненты

### Основные экраны

#### 1. Splash Screen
- Проверка состояния приложения
- Определение первого экрана (онбординг/профиль/dashboard)

#### 2. Onboarding Screen
- 3 страницы с PageView
- Индикаторы страниц
- Кнопки "Пропустить" и "Далее/Начать"

#### 3. Create Profile Screen
- Форма с валидацией
- Выбор фото (камера/галерея)
- Выбор пола (Radio buttons)
- DatePicker для даты рождения

#### 4. Main Screen
- BottomNavigationBar (5 вкладок)
- Контейнер для текущего экрана

#### 5. Dashboard Screen
- Карточка профиля с градиентом
- Расчёт и отображение возраста
- Placeholder-карточки будущих функций

## 🎨 Дизайн-система

### Цветовая палитра

**Светлая тема:**
- Primary: `#FFB6C1` (розовый)
- Secondary: `#ADD8E6` (голубой)
- Tertiary: `#FFDAB9` (персиковый)
- Background: `#FAFAFA`
- Surface: `#FFFFFF`

**Тёмная тема:**
- Primary: `#FFB6C1`
- Background: `#1A1A2E`
- Surface: `#16213E`
- Accent: `#0F3460`

### Типографика
- Заголовки: Bold, 24-32px
- Основной текст: Regular, 14-16px
- Кнопки: Semi-bold, 16-18px

### Компоненты
- Скругление: 16-24px
- Тени: мягкие с opacity 0.1-0.3
- Padding: 16-24px
- Анимации: 300ms ease-in-out

## 📊 Модели данных

### BabyProfile
```dart
class BabyProfile {
  String name;
  DateTime birthDate;
  String gender; // 'boy', 'girl', 'not_specified'
  String? photoPath;
  
  String getAgeString(); // Расчёт возраста
}
```

## 🔐 Хранение данных

### SharedPreferences Keys
- `onboarding_completed` - Boolean
- `baby_profile` - JSON String
- `theme_mode` - Boolean (isDark)

## 🚀 Навигация

### Логика маршрутизации

```
App Start
    ↓
Splash Screen
    ↓
Is Onboarding Completed?
    ├─ No → Onboarding → Create Profile → Dashboard
    └─ Yes → Has Profile?
              ├─ No → Create Profile → Dashboard
              └─ Yes → Dashboard
```

## 🎭 Особенности реализации

### 1. Расчёт возраста
- Меньше 12 недель: "X недель и Y дней"
- Больше 12 недель: "X месяцев и Y недель"
- Правильные окончания для русского языка

### 2. Валидация форм
- Обязательные поля: имя, дата рождения
- Проверка перед сохранением
- Пользовательские сообщения об ошибках

### 3. Работа с изображениями
- ImagePicker для выбора фото
- Поддержка камеры и галереи
- Оптимизация размера (800x800, quality 85%)

### 4. Темы
- Provider для управления темой
- Сохранение выбора в SharedPreferences
- Плавное переключение

## 🔮 Будущие улучшения (Этап 2+)

1. **Развитие**
   - Информация по неделям/месяцам
   - Чек-листы развития
   - Вехи развития

2. **Замеры**
   - График роста и веса
   - Сравнение с нормами ВОЗ
   - История измерений

3. **Здоровье**
   - Календарь прививок
   - Напоминания
   - Визиты к врачу

4. **Дневник**
   - Записи о днях
   - Фотоальбом
   - Первые достижения

## 🧪 Тестирование

- Widget тесты для основных экранов
- Unit тесты для бизнес-логики
- Integration тесты для критических путей

## 📱 Поддерживаемые платформы

- ✅ Android (API 21+)
- ✅ iOS (iOS 11+)
- ✅ Web (Chrome, Safari, Firefox)
- 🔄 Windows/macOS/Linux (в планах)

## 📦 Зависимости

- `flutter` - фреймворк
- `provider` - state management
- `shared_preferences` - локальное хранилище
- `image_picker` - выбор фото
- `intl` - интернационализация

## 🎓 Принятые решения

1. **Provider вместо Bloc** - простота для MVP
2. **SharedPreferences вместо Hive** - достаточно для текущих данных
3. **Встроенная навигация** - нет необходимости в go_router для MVP
4. **Material 3** - современный дизайн

---

**Версия:** 1.0.0 (Этап 1 - MVP)
**Дата:** Декабрь 2025
