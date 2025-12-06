import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notification_settings.dart';
import '../services/notifications_service.dart';

/// Экран настроек уведомлений
class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  late NotificationSettings _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = context.read<NotificationsService>();
    
    // Проверить разрешения
    if (!service.permissionsGranted) {
      await service.checkPermissions();
    }
    
    setState(() {
      _settings = service.settings;
      _isLoading = false;
    });
  }

  Future<void> _requestPermissions() async {
    final service = context.read<NotificationsService>();
    final granted = await service.requestPermissions();

    if (mounted) {
      if (granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Разрешения на уведомления получены!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Не удалось получить разрешения. Проверьте настройки приложения.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _sendTestNotification() async {
    final service = context.read<NotificationsService>();
    await service.showTestNotification();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Тестовое уведомление отправлено!'),
        ),
      );
    }
  }

  Future<void> _updateSettings(NotificationSettings newSettings) async {
    setState(() {
      _settings = newSettings;
    });

    final service = context.read<NotificationsService>();
    await service.updateSettings(newSettings);
  }

  Future<void> _selectTime(BuildContext context, TimeOfDay currentTime,
      Function(TimeOfDay) onSelected) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).cardColor,
              hourMinuteTextColor: Theme.of(context).colorScheme.primary,
              dayPeriodTextColor: Theme.of(context).colorScheme.primary,
              dialHandColor: Theme.of(context).colorScheme.primary,
              dialBackgroundColor:
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
              entryModeIconColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Настройки уведомлений'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки уведомлений'),
        elevation: 0,
      ),
      body: Consumer<NotificationsService>(
        builder: (context, service, child) {
          if (!service.permissionsGranted) {
            return _buildPermissionPrompt();
          }

          return ListView(
            children: [
              _buildPermissionStatus(service),
              const Divider(height: 1),
              _buildVaccinationsSection(),
              const Divider(height: 1),
              _buildMeasurementsSection(),
              const Divider(height: 1),
              _buildExercisesSection(),
              const Divider(height: 1),
              _buildTimerSection(),
              const Divider(height: 1),
              _buildTestSection(),
            ],
          );
        },
      ),
    );
  }

  /// Промпт запроса разрешений
  Widget _buildPermissionPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'Разрешения на уведомления',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Для работы уведомлений необходимо предоставить разрешения. '
              'Вы будете получать напоминания о прививках, замерах и упражнениях.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _requestPermissions,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Предоставить разрешения'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Статус разрешений
  Widget _buildPermissionStatus(NotificationsService service) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.green.withOpacity(0.1),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.green[700],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Уведомления включены',
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Секция уведомлений о прививках
  Widget _buildVaccinationsSection() {
    return _buildSection(
      icon: Icons.vaccines,
      iconColor: Colors.red,
      title: 'Уведомления о прививках',
      subtitle: 'Напоминания за 3 дня и в день прививки',
      enabled: _settings.vaccinationsEnabled,
      onToggle: (value) {
        _updateSettings(_settings.copyWith(vaccinationsEnabled: value));
      },
    );
  }

  /// Секция напоминаний о замерах
  Widget _buildMeasurementsSection() {
    return Column(
      children: [
        _buildSection(
          icon: Icons.straighten,
          iconColor: Colors.blue,
          title: 'Напоминания о замерах',
          subtitle: 'Напоминания добавить рост, вес и окружность головы',
          enabled: _settings.measurementsEnabled,
          onToggle: (value) {
            _updateSettings(_settings.copyWith(measurementsEnabled: value));
          },
        ),
        if (_settings.measurementsEnabled) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                // Частота
                Row(
                  children: [
                    const SizedBox(width: 56),
                    Expanded(
                      child: DropdownButtonFormField<MeasurementFrequency>(
                        value: _settings.measurementFrequency,
                        decoration: const InputDecoration(
                          labelText: 'Частота',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: MeasurementFrequency.values.map((frequency) {
                          return DropdownMenuItem(
                            value: frequency,
                            child: Text(frequency.displayName),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _updateSettings(
                              _settings.copyWith(measurementFrequency: value),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // День недели (только для еженедельных)
                if (_settings.measurementFrequency ==
                    MeasurementFrequency.weekly)
                  Row(
                    children: [
                      const SizedBox(width: 56),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _settings.measurementWeekday,
                          decoration: const InputDecoration(
                            labelText: 'День недели',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          items: List.generate(7, (index) {
                            final weekday = index + 1;
                            return DropdownMenuItem(
                              value: weekday,
                              child: Text(weekday.weekdayName),
                            );
                          }),
                          onChanged: (value) {
                            if (value != null) {
                              _updateSettings(
                                _settings.copyWith(measurementWeekday: value),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                if (_settings.measurementFrequency ==
                    MeasurementFrequency.weekly)
                  const SizedBox(height: 12),
                // Время
                Row(
                  children: [
                    const SizedBox(width: 56),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          _selectTime(
                            context,
                            _settings.measurementTime,
                            (time) {
                              _updateSettings(
                                _settings.copyWith(measurementTime: time),
                              );
                            },
                          );
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Время',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            suffixIcon: Icon(Icons.access_time),
                          ),
                          child: Text(
                            _settings.measurementTime.format(context),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Секция напоминаний об упражнениях
  Widget _buildExercisesSection() {
    return Column(
      children: [
        _buildSection(
          icon: Icons.accessibility_new,
          iconColor: Colors.green,
          title: 'Напоминания об упражнениях',
          subtitle: 'Ежедневные напоминания о рекомендуемых упражнениях',
          enabled: _settings.exercisesEnabled,
          onToggle: (value) {
            _updateSettings(_settings.copyWith(exercisesEnabled: value));
          },
        ),
        if (_settings.exercisesEnabled) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const SizedBox(width: 56),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _selectTime(
                        context,
                        _settings.exerciseTime,
                        (time) {
                          _updateSettings(
                            _settings.copyWith(exerciseTime: time),
                          );
                        },
                      );
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Время',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      child: Text(
                        _settings.exerciseTime.format(context),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Секция уведомлений о таймере
  Widget _buildTimerSection() {
    return _buildSection(
      icon: Icons.timer,
      iconColor: Colors.purple,
      title: 'Уведомления о таймере',
      subtitle: 'Уведомление об окончании таймера белого шума',
      enabled: _settings.timerEnabled,
      onToggle: (value) {
        _updateSettings(_settings.copyWith(timerEnabled: value));
      },
    );
  }

  /// Секция тестирования
  Widget _buildTestSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Тестирование',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Отправить тестовое уведомление для проверки работы',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _sendTestNotification,
            icon: const Icon(Icons.send),
            label: const Text('Отправить тестовое уведомление'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }

  /// Общий виджет секции настроек
  Widget _buildSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool enabled,
    required ValueChanged<bool> onToggle,
  }) {
    return SwitchListTile(
      secondary: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.1),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.grey,
        ),
      ),
      value: enabled,
      onChanged: onToggle,
    );
  }
}
