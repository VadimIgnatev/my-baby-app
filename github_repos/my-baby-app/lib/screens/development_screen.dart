import 'package:flutter/material.dart';
import '../models/week.dart';
import '../services/weeks_service.dart';
import '../services/storage_service.dart';
import 'week_detail_screen.dart';

/// Экран "Развитие" с timeline недель
class DevelopmentScreen extends StatefulWidget {
  const DevelopmentScreen({super.key});

  @override
  State<DevelopmentScreen> createState() => _DevelopmentScreenState();
}

class _DevelopmentScreenState extends State<DevelopmentScreen> {
  final WeeksService _weeksService = WeeksService();
  final StorageService _storageService = StorageService();
  
  List<Week> _weeks = [];
  int? _currentWeek;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Загружаем недели
      final weeks = await _weeksService.getAllWeeks();
      
      // Загружаем профиль для расчёта текущей недели
      final profile = await _storageService.loadBabyProfile();
      int? currentWeek;
      
      if (profile != null) {
        currentWeek = WeeksService.calculateCurrentWeek(profile.birthDate);
      }

      setState(() {
        _weeks = weeks;
        _currentWeek = currentWeek;
        _isLoading = false;
      });

      // Автоматически прокручиваем к текущей неделе
      if (currentWeek != null && currentWeek > 5) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToCurrentWeek();
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Ошибка загрузки данных: $e';
        _isLoading = false;
      });
    }
  }

  void _scrollToCurrentWeek() {
    // Прокручиваем к текущей неделе (с небольшим отступом)
    // TODO: Реализовать прокрутку к текущей неделе при необходимости
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_weeks.isEmpty) {
      return const Center(
        child: Text('Данные о неделях не найдены'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _weeks.length,
        itemBuilder: (context, index) {
          final week = _weeks[index];
          final isCurrentWeek = week.weekNumber == _currentWeek;
          
          return _WeekCard(
            week: week,
            isCurrentWeek: isCurrentWeek,
            onTap: () => _openWeekDetail(week),
          );
        },
      ),
    );
  }

  void _openWeekDetail(Week week) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WeekDetailScreen(week: week),
      ),
    );
  }
}

/// Карточка недели в timeline
class _WeekCard extends StatelessWidget {
  final Week week;
  final bool isCurrentWeek;
  final VoidCallback onTap;

  const _WeekCard({
    required this.week,
    required this.isCurrentWeek,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        elevation: isCurrentWeek ? 8 : 2,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: isCurrentWeek
                  ? Border.all(
                      color: theme.colorScheme.primary,
                      width: 3,
                    )
                  : null,
              gradient: isCurrentWeek
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.colorScheme.primary.withOpacity(0.1),
                        theme.colorScheme.primary.withOpacity(0.05),
                      ],
                    )
                  : null,
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Номер недели
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isCurrentWeek
                        ? theme.colorScheme.primary
                        : theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${week.weekNumber}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isCurrentWeek
                              ? Colors.white
                              : theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        'нед',
                        style: TextStyle(
                          fontSize: 10,
                          color: isCurrentWeek
                              ? Colors.white
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Информация о неделе
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Заголовок
                      Text(
                        week.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isCurrentWeek
                              ? theme.colorScheme.primary
                              : theme.textTheme.bodyLarge?.color,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Возраст
                      Text(
                        week.getAgeLabel(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Краткое описание
                      Text(
                        week.getShortDescription(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Стрелка
                Icon(
                  Icons.chevron_right,
                  color: isCurrentWeek
                      ? theme.colorScheme.primary
                      : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
