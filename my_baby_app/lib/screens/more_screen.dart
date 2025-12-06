import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/theme_provider.dart';
import '../services/storage_service.dart';
import '../services/data_export_service.dart';
import '../services/notifications_service.dart';
import '../models/baby_profile.dart';
import 'notifications_settings_screen.dart';
import 'edit_profile_screen.dart';
import 'faq_screen.dart';
import 'onboarding_screen.dart';

/// Экран "Ещё" (настройки)
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final DataExportService _exportService = DataExportService();
  final StorageService _storageService = StorageService();
  BabyProfile? _profile;
  Map<String, int>? _statistics;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final profile = await _storageService.loadBabyProfile();
    final stats = await _exportService.getUsageStatistics();
    
    if (mounted) {
      setState(() {
        _profile = profile;
        _statistics = stats;
        _isLoadingStats = false;
      });
    }
  }

  /// Экспорт данных
  Future<void> _exportData() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      await _exportService.shareData();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Данные успешно экспортированы'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка при экспорте: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Очистка всех данных
  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Очистить все данные?'),
        content: const Text(
          'Будут удалены:\n'
          '• Все замеры\n'
          '• Все прививки\n'
          '• Все зубы\n'
          '• Все записи о здоровье\n'
          '• Весь прогресс по навыкам\n\n'
          'Профиль ребёнка останется.\n\n'
          'Это действие необратимо!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить всё'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        await _exportService.clearAllData();
        await _loadData(); // Обновить статистику

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Все данные успешно удалены'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка при удалении: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  /// Удаление профиля
  Future<void> _deleteProfile() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Удалить профиль?'),
        content: const Text(
          'Будут удалены:\n'
          '• Профиль ребёнка\n'
          '• ВСЕ данные приложения\n\n'
          'Вы вернётесь к экрану онбординга.\n\n'
          'Это действие необратимо!\n\n'
          'Рекомендуем сначала экспортировать данные.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Удалить профиль'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        // Очистка всех данных
        await _exportService.clearAllData();
        
        // Отмена всех уведомлений
        final notificationsService = Provider.of<NotificationsService>(
          context,
          listen: false,
        );
        await notificationsService.cancelAll();

        if (mounted) {
          Navigator.pop(context); // Закрыть прогресс
          
          // Переход к онбордингу
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const OnboardingScreen(),
            ),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка при удалении профиля: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  /// Открыть email клиент
  Future<void> _contactUs() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@mybaby.app',
      query: 'subject=Обратная связь - Мой Малыш',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Не удалось открыть почтовый клиент'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email: support@mybaby.app'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Заголовок
                const Text(
                  'Ещё',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "ПРОФИЛЬ РЕБЁНКА" ==========
                _buildSectionTitle('Профиль ребёнка'),
                const SizedBox(height: 12),

                if (_profile != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Фото и основная информация
                          Row(
                            children: [
                              // Фото
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: colorScheme.primary.withOpacity(0.1),
                                backgroundImage: _profile!.photoPath != null
                                    ? FileImage(File(_profile!.photoPath!))
                                    : null,
                                child: _profile!.photoPath == null
                                    ? Icon(
                                        _profile!.gender == 'boy'
                                            ? Icons.boy
                                            : _profile!.gender == 'girl'
                                                ? Icons.girl
                                                : Icons.child_care,
                                        size: 40,
                                        color: colorScheme.primary,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              // Информация
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _profile!.name,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _profile!.age,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          _profile!.gender == 'boy'
                                              ? Icons.boy
                                              : _profile!.gender == 'girl'
                                                  ? Icons.girl
                                                  : Icons.help_outline,
                                          size: 16,
                                          color: _profile!.gender == 'boy'
                                              ? Colors.blue
                                              : _profile!.gender == 'girl'
                                                  ? Colors.pink
                                                  : Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _profile!.gender == 'boy'
                                              ? 'Мальчик'
                                              : _profile!.gender == 'girl'
                                                  ? 'Девочка'
                                                  : 'Не указан',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          // Кнопки
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditProfileScreen(profile: _profile!),
                                      ),
                                    );
                                    if (result == true) {
                                      _loadData();
                                    }
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Редактировать'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _deleteProfile,
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  label: const Text(
                                    'Удалить',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.red),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "СТАТИСТИКА" ==========
                _buildSectionTitle('Статистика использования'),
                const SizedBox(height: 12),

                if (_isLoadingStats)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (_statistics != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildStatItem(
                            icon: Icons.straighten,
                            label: 'Замеры',
                            value: _statistics!['measurements'] ?? 0,
                            color: colorScheme.primary,
                          ),
                          const Divider(height: 24),
                          _buildStatItem(
                            icon: Icons.vaccines,
                            label: 'Прививки выполнены',
                            value: _statistics!['vaccinations'] ?? 0,
                            color: Colors.green,
                          ),
                          const Divider(height: 24),
                          _buildStatItem(
                            icon: Icons.emoji_emotions,
                            label: 'Зубы прорезались',
                            value: _statistics!['teeth'] ?? 0,
                            color: Colors.orange,
                          ),
                          const Divider(height: 24),
                          _buildStatItem(
                            icon: Icons.child_care,
                            label: 'Навыки освоены',
                            value: _statistics!['skills'] ?? 0,
                            color: Colors.purple,
                          ),
                          const Divider(height: 24),
                          _buildStatItem(
                            icon: Icons.health_and_safety,
                            label: 'Записи о здоровье',
                            value: _statistics!['health_records'] ?? 0,
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "НАСТРОЙКИ ПРИЛОЖЕНИЯ" ==========
                _buildSectionTitle('Настройки приложения'),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      // Переключатель темы
                      ListTile(
                        leading: Icon(
                          themeProvider.isDarkMode
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Тёмная тема'),
                        subtitle: Text(
                          themeProvider.isDarkMode ? 'Включена' : 'Выключена',
                        ),
                        trailing: Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (value) {
                            themeProvider.toggleTheme();
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // Язык (заглушка)
                      ListTile(
                        leading: Icon(
                          Icons.language,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Язык'),
                        subtitle: const Text('Русский'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Пока доступен только русский язык'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "УВЕДОМЛЕНИЯ" ==========
                _buildSectionTitle('Уведомления'),
                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.notifications_active,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Настройки уведомлений'),
                    subtitle: const Text(
                      'Напоминания о прививках, замерах и упражнениях',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "ДАННЫЕ" ==========
                _buildSectionTitle('Данные'),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.file_download,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Экспортировать данные'),
                        subtitle: const Text('Сохранить резервную копию'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _exportData,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.file_upload,
                          color: Colors.grey[400],
                        ),
                        title: Text(
                          'Импортировать данные',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        subtitle: Text(
                          'В разработке',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        enabled: false,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_forever,
                          color: Colors.red,
                        ),
                        title: const Text(
                          'Очистить все данные',
                          style: TextStyle(color: Colors.red),
                        ),
                        subtitle: const Text('Удалить все записи (кроме профиля)'),
                        trailing: const Icon(Icons.chevron_right, color: Colors.red),
                        onTap: _clearAllData,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "ИНФОРМАЦИЯ" ==========
                _buildSectionTitle('Информация'),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Название приложения'),
                        subtitle: const Text('Мой Малыш 0–2 года'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.tag,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Версия'),
                        subtitle: const Text('1.0.0'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.description_outlined,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Описание'),
                        subtitle: const Text(
                          'Приложение для отслеживания развития ребёнка от рождения до 2 лет',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                        title: const Text('Разработчик'),
                        subtitle: const Text('Разработано с ❤️ для молодых мам'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.privacy_tip_outlined,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Политика конфиденциальности'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Раздел в разработке'),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.description,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Условия использования'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Раздел в разработке'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ========== РАЗДЕЛ "ПОМОЩЬ" ==========
                _buildSectionTitle('Помощь'),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.question_answer,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Часто задаваемые вопросы'),
                        subtitle: const Text('FAQ - ответы на популярные вопросы'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FAQScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.email,
                          color: colorScheme.primary,
                        ),
                        title: const Text('Связаться с нами'),
                        subtitle: const Text('support@mybaby.app'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _contactUs,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.star_outline,
                          color: Colors.grey[400],
                        ),
                        title: Text(
                          'Оценить приложение',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        subtitle: Text(
                          'В разработке',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        enabled: false,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Информация внизу
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.baby_changing_station,
                        size: 48,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Мой Малыш 0–2 года',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Сделано с ❤️ для молодых мам',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v1.0.0',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
