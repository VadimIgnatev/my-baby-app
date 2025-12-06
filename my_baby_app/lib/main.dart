import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/storage_service.dart';
import 'services/theme_provider.dart';
import 'services/audio_player_service.dart';
import 'services/notifications_service.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/create_profile_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация локализации для русского языка
  await initializeDateFormatting('ru', null);
  
  // Создание и инициализация сервисов
  final notificationsService = NotificationsService();
  await notificationsService.initialize();
  
  // Проверка разрешений на уведомления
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

class MyBabyApp extends StatelessWidget {
  const MyBabyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Мой Малыш 0–2 года',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
    );
  }
}

/// Экран загрузки с проверкой онбординга и профиля
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAppState();
  }

  /// Проверка состояния приложения и выбор первого экрана
  Future<void> _checkAppState() async {
    // Небольшая задержка для плавности
    await Future.delayed(const Duration(seconds: 1));

    final storageService = StorageService();

    // Проверяем, был ли пройден онбординг
    final isOnboardingCompleted = await storageService.isOnboardingCompleted();
    
    if (!isOnboardingCompleted) {
      // Если онбординг не пройден - показываем его
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const OnboardingScreen(),
          ),
        );
      }
      return;
    }

    // Проверяем, создан ли профиль
    final hasProfile = await storageService.hasProfile();
    
    if (!hasProfile) {
      // Если профиль не создан - показываем форму создания
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const CreateProfileScreen(),
          ),
        );
      }
      return;
    }

    // Если всё готово - показываем главный экран
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const MainScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary,
              colorScheme.secondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Иконка приложения
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.child_care,
                  size: 60,
                  color: colorScheme.primary,
                ),
              ),

              const SizedBox(height: 24),

              // Название приложения
              const Text(
                'Мой Малыш',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                '0–2 года',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
              ),

              const SizedBox(height: 40),

              // Индикатор загрузки
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
