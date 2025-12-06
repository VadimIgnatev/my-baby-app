import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tooth.dart';
import '../services/teeth_service.dart';

/// Подраздел "Зубы"
class TeethTab extends StatefulWidget {
  const TeethTab({super.key});

  @override
  State<TeethTab> createState() => _TeethTabState();
}

class _TeethTabState extends State<TeethTab> {
  final TeethService _service = TeethService();
  List<Tooth> _teeth = [];
  bool _isLoading = true;
  bool _showInfo = false;

  @override
  void initState() {
    super.initState();
    _loadTeeth();
  }

  Future<void> _loadTeeth() async {
    setState(() {
      _isLoading = true;
    });

    _teeth = await _service.getTeeth();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _showToothDialog(Tooth tooth) async {
    final dateController = TextEditingController(
      text: tooth.dateErupted != null
          ? DateFormat('dd.MM.yyyy').format(tooth.dateErupted!)
          : '',
    );
    final notesController = TextEditingController(text: tooth.notes ?? '');
    bool isErupted = tooth.isErupted;
    DateTime? selectedDate = tooth.dateErupted;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(tooth.name),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox для отметки прорезывания
                CheckboxListTile(
                  title: const Text('Прорезался'),
                  value: isErupted,
                  onChanged: (value) {
                    setDialogState(() {
                      isErupted = value ?? false;
                      if (!isErupted) {
                        selectedDate = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Выбор даты
                if (isErupted)
                  InkWell(
                    onTap: () async {
                      final DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedDate ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(const Duration(days: 730)),
                        lastDate: DateTime.now(),
                        locale: const Locale('ru', 'RU'),
                        helpText: 'Дата прорезывания',
                        cancelText: 'Отмена',
                        confirmText: 'Готово',
                      );

                      if (pickedDate != null) {
                        setDialogState(() {
                          selectedDate = pickedDate;
                          dateController.text = DateFormat('dd.MM.yyyy').format(pickedDate);
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Дата прорезывания',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        selectedDate != null
                            ? DateFormat('dd.MM.yyyy').format(selectedDate!)
                            : 'Выберите дату',
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Заметки
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Заметки о симптомах',
                    border: OutlineInputBorder(),
                    hintText: 'Температура, капризность, и т.д.',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updated = tooth.copyWith(
                  isErupted: isErupted,
                  dateErupted: selectedDate,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                );
                await _service.updateTooth(updated);
                await _loadTeeth();
                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final upperTeeth = _teeth.where((t) => t.isUpper).toList();
    final lowerTeeth = _teeth.where((t) => !t.isUpper).toList();
    final eruptedCount = _teeth.where((t) => t.isErupted).length;
    final totalCount = _teeth.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Счётчик
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Прорезалось зубов',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '$eruptedCount из $totalCount',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Информационная карточка
          Card(
            color: Colors.blue[50],
            child: ExpansionTile(
              title: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  const Text('Примерные сроки прорезывания'),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: TeethService.teethTimeline.entries
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: TextStyle(color: Colors.grey[700]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Схема зубов
          Text(
            'Верхняя челюсть',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          _buildTeethRow(upperTeeth),
          const SizedBox(height: 32),

          Text(
            'Нижняя челюсть',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          _buildTeethRow(lowerTeeth),
          const SizedBox(height: 16),

          // Легенда
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Легенда',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.blue, width: 2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Прорезался'),
                      const SizedBox(width: 24),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          border: Border.all(color: Colors.grey, width: 2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Не прорезался'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeethRow(List<Tooth> teeth) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: teeth.map((tooth) => _buildToothWidget(tooth)).toList(),
    );
  }

  Widget _buildToothWidget(Tooth tooth) {
    return InkWell(
      onTap: () => _showToothDialog(tooth),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 60,
        height: 80,
        decoration: BoxDecoration(
          color: tooth.isErupted ? Colors.white : Colors.grey[300],
          border: Border.all(
            color: tooth.isErupted ? Colors.blue : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.tooth,
              size: 32,
              color: tooth.isErupted ? Colors.blue : Colors.grey[600],
            ),
            const SizedBox(height: 4),
            Text(
              '${tooth.positionNumber}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: tooth.isErupted ? Colors.blue[700] : Colors.grey[600],
              ),
            ),
            if (tooth.isErupted && tooth.dateErupted != null)
              Text(
                DateFormat('dd.MM').format(tooth.dateErupted!),
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
