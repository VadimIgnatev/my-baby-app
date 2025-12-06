import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import '../models/baby_profile.dart';
import '../models/week.dart';
import '../services/storage_service.dart';
import '../services/weeks_service.dart';
import '../services/audio_player_service.dart';
import '../services/notifications_service.dart';
import 'week_detail_screen.dart';
import 'white_noise_screen.dart';
import 'notifications_settings_screen.dart';

/// Главный экран Dashboard
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  BabyProfile? _profile;
  Week? _currentWeek;
  int? _currentWeekNumber;
  double _currentWeekProgress = 0.0;
  bool _isLoading = true;

  final WeeksService _weeksService = WeeksService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final storageService = StorageService();
    final profile = await storageService.loadBabyProfile();
    
    setState(() {
      _profile = profile;
    });

    // Загружаем данные о текущей неделе
    if (profile != null) {
      await _loadCurrentWeek(profile);
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadCurrentWeek(BabyProfile profile) async {
    try {
      // Рассчитываем текущую неделю
      final weekNumber = WeeksService.calculateCurrentWeek(profile.birthDate);
      
      // Загружаем данные о неделе
      final week = await _weeksService.getWeekByNumber(weekNumber);
      
      // Загружаем прогресс
      double progress = 0.0;
      if (week != null) {
        progress = await _weeksService.getWeekProgress(weekNumber);
      }

      setState(() {
        _currentWeekNumber = weekNumber;
        _currentWeek = week;
        _currentWeekProgress = progress;
        _isLoading = false;
      });
    } catch (e) {
      print('Ошибка загрузки текущей недели: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_profile == null) {
      return const Center(
        child: Text('Профиль не найден'),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final greeting = _getGreeting();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Приветствие
              Text(
                greeting,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'С возвращением! 👋',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              // Большая карточка профиля ребёнка
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Фото ребёнка
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: _profile!.photoPath != null
                            ? ClipOval(
                                child: Image.file(
                                  File(_profile!.photoPath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Icon(
                                _profile!.gender == 'boy'
                                    ? Icons.boy
                                    : _profile!.gender == 'girl'
                                        ? Icons.girl
                                        : Icons.child_care,
                                size: 50,
                                color: colorScheme.primary,
                              ),
                      ),

                      const SizedBox(height: 16),

                      // Имя ребёнка
                      Text(
                        _profile!.name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Возраст
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _profile!.getAgeString(),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Карточка "Эта неделя"
              if (_currentWeek != null) ...[
                _buildCurrentWeekCard(context),
                const SizedBox(height: 24),
              ],

              // Карточка "Предстоящие напоминания"
              Consumer<NotificationsService>(
                builder: (context, notificationsService, child) {
                  return _buildUpcomingNotificationsCard(context, notificationsService);
                },
              ),

              const SizedBox(height: 24),

              // Заголовок секции
              const Text(
                'Быстрый доступ',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // Карточка "Белый шум" (активная)
              Consumer<AudioPlayerService>(
                builder: (context, audioService, child) {
                  return _buildActiveFeatureCard(
                    context,
                    icon: Icons.nightlight_round,
                    title: 'Белый шум',
                    description: audioService.isPlaying && audioService.currentSound != null
                        ? 'Играет: ${audioService.currentSound!.name}'
                        : 'Успокаивающие звуки для сна',
                    color: const Color(0xFF9575CD),
                    isActive: audioService.isPlaying,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WhiteNoiseScreen(),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 12),

              // Остальные карточки (пустые)
              _buildFeatureCard(
                context,
                icon: Icons.vaccines,
                title: 'Прививки',
                description: 'Календарь прививок и напоминания',
                color: const Color(0xFFFFDAB9),
              ),

              const SizedBox(height: 12),

              _buildFeatureCard(
                context,
                icon: Icons.article,
                title: 'Дневник',
                description: 'Записывайте важные моменты',
                color: const Color(0xFFB5EAD7),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'Доброй ночи';
    if (hour < 12) return 'Доброе утро';
    if (hour < 18) return 'Добрый день';
    return 'Добрый вечер';
  }

  Widget _buildCurrentWeekCard(BuildContext context) {
    final theme = Theme.of(context);
    final week = _currentWeek!;
    final skills = week.getSkills();
    final completedCount = (_currentWeekProgress * skills.length).round();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.15),
              theme.colorScheme.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Эта неделя',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Неделя $_currentWeekNumber',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Заголовок недели
              Text(
                week.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Краткое описание
              Text(
                week.getShortDescription(),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              if (skills.isNotEmpty) ...[
                const SizedBox(height: 16),

                // Прогресс навыков
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Навыки',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$completedCount из ${skills.length}',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _currentWeekProgress,
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Кнопка "Подробнее"
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WeekDetailScreen(week: week),
                      ),
                    ).then((_) {
                      // Обновляем прогресс при возврате
                      if (_profile != null) {
                        _loadCurrentWeek(_profile!);
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Подробнее',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: isActive ? 4 : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      icon,
                      color: color,
                      size: 28,
                    ),
                    if (isActive)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: isActive ? color : Colors.grey[600],
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: color,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.lock_outline,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  /// Карточка с предстоящими уведомлениями
  Widget _buildUpcomingNotificationsCard(
    BuildContext context,
    NotificationsService notificationsService,
  ) {
    return FutureBuilder<List<PendingNotificationRequest>>(
      future: notificationsService.getPendingNotifications(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final notifications = snapshot.data!;
        final colorScheme = Theme.of(context).colorScheme;

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.shade50,
                Colors.deepOrange.shade50,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.orange.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsSettingsScreen(),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications_active,
                            color: Colors.orange.shade700,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Предстоящие напоминания',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${notifications.length} ${_getNotificationEnding(notifications.length)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                    if (notifications.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      ...notifications.take(3).map((notification) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                _getNotificationIcon(notification.id),
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  notification.title ?? 'Напоминание',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[700],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      if (notifications.length > 3)
                        Text(
                          'И ещё ${notifications.length - 3}...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Получить окончание для слова "напоминание"
  String _getNotificationEnding(int count) {
    if (count % 10 == 1 && count % 100 != 11) {
      return 'напоминание';
    } else if ([2, 3, 4].contains(count % 10) &&
        ![12, 13, 14].contains(count % 100)) {
      return 'напоминания';
    } else {
      return 'напоминаний';
    }
  }

  /// Получить иконку для уведомления по ID
  IconData _getNotificationIcon(int id) {
    if (id >= 1000 && id < 2000) {
      return Icons.vaccines; // Прививки
    } else if (id == 2000) {
      return Icons.straighten; // Замеры
    } else if (id == 3000) {
      return Icons.accessibility_new; // Упражнения
    } else if (id == 4000) {
      return Icons.timer; // Таймер
    }
    return Icons.notifications;
  }
}
