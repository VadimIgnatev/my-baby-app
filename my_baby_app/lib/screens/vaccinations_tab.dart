import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/vaccination.dart';
import '../models/baby_profile.dart';
import '../services/vaccinations_service.dart';
import '../services/storage_service.dart';

/// Подраздел "Прививки"
class VaccinationsTab extends StatefulWidget {
  const VaccinationsTab({super.key});

  @override
  State<VaccinationsTab> createState() => _VaccinationsTabState();
}

class _VaccinationsTabState extends State<VaccinationsTab> {
  final VaccinationsService _service = VaccinationsService();
  final StorageService _storageService = StorageService();
  
  List<Vaccination> _vaccinations = [];
  BabyProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    _profile = await _storageService.loadProfile();
    _vaccinations = await _service.getVaccinations();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _toggleVaccination(Vaccination vaccination) async {
    if (!vaccination.isDone) {
      // Показываем DatePicker для выбора даты
      final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: _profile?.birthDate ?? DateTime.now().subtract(const Duration(days: 730)),
        lastDate: DateTime.now(),
        locale: const Locale('ru', 'RU'),
        helpText: 'Выберите дату прививки',
        cancelText: 'Отмена',
        confirmText: 'Готово',
      );

      if (pickedDate != null) {
        final updated = vaccination.copyWith(
          isDone: true,
          dateCompleted: pickedDate,
        );
        await _service.updateVaccination(updated);
        await _loadData();
      }
    } else {
      // Отменяем отметку
      final updated = vaccination.copyWith(
        isDone: false,
        dateCompleted: null,
      );
      await _service.updateVaccination(updated);
      await _loadData();
    }
  }

  Future<void> _addCustomVaccination() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    int selectedMonths = 0;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить прививку'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              StatefulBuilder(
                builder: (context, setDialogState) => DropdownButtonFormField<int>(
                  value: selectedMonths,
                  decoration: const InputDecoration(
                    labelText: 'Рекомендуемый возраст',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(25, (index) => index)
                      .map((months) => DropdownMenuItem(
                            value: months,
                            child: Text('$months месяцев'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedMonths = value ?? 0;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.isNotEmpty) {
      final vaccination = Vaccination(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: nameController.text,
        description: descriptionController.text,
        recommendedAgeMonths: selectedMonths,
      );
      await _service.addCustomVaccination(vaccination);
      await _loadData();
    }
  }

  Color _getStatusColor(VaccinationStatus status) {
    switch (status) {
      case VaccinationStatus.done:
        return Colors.green;
      case VaccinationStatus.upcoming:
        return Colors.grey;
      case VaccinationStatus.overdue:
        return Colors.red;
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

    final doneCount = _vaccinations.where((v) => v.isDone).length;
    final totalCount = _vaccinations.length;
    final progress = totalCount > 0 ? doneCount / totalCount : 0.0;

    return Column(
      children: [
        // Прогресс-бар
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Прогресс прививок',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '$doneCount из $totalCount',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                ),
              ),
            ],
          ),
        ),

        // Список прививок
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _vaccinations.length,
            itemBuilder: (context, index) {
              final vaccination = _vaccinations[index];
              final status = _service.getVaccinationStatus(
                vaccination,
                _profile!.birthDate,
                DateTime.now(),
              );
              final recommendedDate = _service.calculateRecommendedDate(
                _profile!.birthDate,
                vaccination.recommendedAgeMonths,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _getStatusColor(status).withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Checkbox
                      Checkbox(
                        value: vaccination.isDone,
                        onChanged: (_) => _toggleVaccination(vaccination),
                        activeColor: Colors.green,
                      ),
                      const SizedBox(width: 12),

                      // Информация о прививке
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vaccination.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    decoration: vaccination.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              vaccination.description,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  vaccination.isDone && vaccination.dateCompleted != null
                                      ? 'Сделана: ${DateFormat('dd.MM.yyyy').format(vaccination.dateCompleted!)}'
                                      : 'Рекомендуется: ${DateFormat('dd.MM.yyyy').format(recommendedDate)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey[600],
                                      ),
                                ),
                              ],
                            ),
                            if (!vaccination.isDone && status == VaccinationStatus.overdue)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.warning,
                                      size: 14,
                                      color: Colors.red[700],
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Просрочена',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.red[700],
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Индикатор статуса
                      Container(
                        width: 8,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _getStatusColor(status),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
