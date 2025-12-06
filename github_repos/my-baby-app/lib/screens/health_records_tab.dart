import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/health_record.dart';
import '../services/health_records_service.dart';

/// Подраздел "Лекарства и температура"
class HealthRecordsTab extends StatefulWidget {
  const HealthRecordsTab({super.key});

  @override
  State<HealthRecordsTab> createState() => _HealthRecordsTabState();
}

class _HealthRecordsTabState extends State<HealthRecordsTab> {
  final HealthRecordsService _service = HealthRecordsService();
  List<HealthRecord> _records = [];
  HealthRecordType? _filterType;
  bool _isLoading = true;
  bool _showForm = false;

  // Form controllers
  HealthRecordType _selectedType = HealthRecordType.temperature;
  DateTime _selectedDate = DateTime.now();
  final _valueController = TextEditingController();
  final _medicationNameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  @override
  void dispose() {
    _valueController.dispose();
    _medicationNameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadRecords() async {
    setState(() {
      _isLoading = true;
    });

    _records = await _service.getRecords();

    setState(() {
      _isLoading = false;
    });
  }

  List<HealthRecord> get _filteredRecords {
    if (_filterType == null) {
      return _records;
    }
    return _records.where((r) => r.type == _filterType).toList();
  }

  Future<void> _saveRecord() async {
    // Валидация
    if (_selectedType == HealthRecordType.temperature && _valueController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите значение температуры')),
      );
      return;
    }
    if (_selectedType == HealthRecordType.medication && _medicationNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название лекарства')),
      );
      return;
    }

    final record = HealthRecord(
      id: 'record_${DateTime.now().millisecondsSinceEpoch}',
      date: _selectedDate,
      type: _selectedType,
      value: _selectedType == HealthRecordType.temperature
          ? double.tryParse(_valueController.text)
          : null,
      medicationName: _selectedType == HealthRecordType.medication
          ? _medicationNameController.text
          : null,
      dosage: _selectedType == HealthRecordType.medication
          ? _dosageController.text
          : null,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    await _service.addRecord(record);
    await _loadRecords();

    // Очистка формы
    _valueController.clear();
    _medicationNameController.clear();
    _dosageController.clear();
    _notesController.clear();
    
    setState(() {
      _showForm = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запись сохранена')),
      );
    }
  }

  Future<void> _deleteRecord(String id) async {
    await _service.deleteRecord(id);
    await _loadRecords();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запись удалена')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Форма добавления записи
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _showForm ? null : 0,
          child: _showForm ? _buildForm() : const SizedBox(),
        ),

        // Кнопка добавления
        if (!_showForm)
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _showForm = true;
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Добавить запись'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),

        // График температуры
        if (_records.any((r) => r.type == HealthRecordType.temperature))
          _buildTemperatureChart(),

        // Фильтр
        _buildFilter(),

        // Список записей
        Expanded(
          child: _filteredRecords.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.medical_services_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Нет записей',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredRecords.length,
                  itemBuilder: (context, index) {
                    final record = _filteredRecords[index];
                    return _buildRecordCard(record);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Новая запись',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _showForm = false;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Дата и время
            InkWell(
              onTap: () async {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now(),
                  locale: const Locale('ru', 'RU'),
                );

                if (pickedDate != null && mounted) {
                  final TimeOfDay? pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_selectedDate),
                  );

                  if (pickedTime != null) {
                    setState(() {
                      _selectedDate = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  }
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Дата и время',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  DateFormat('dd.MM.yyyy HH:mm').format(_selectedDate),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Тип записи
            DropdownButtonFormField<HealthRecordType>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Тип записи',
                border: OutlineInputBorder(),
              ),
              items: HealthRecordType.values
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Text(
                              HealthRecord.getTypeIcon(type),
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(HealthRecord.getTypeName(type)),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Условные поля в зависимости от типа
            if (_selectedType == HealthRecordType.temperature)
              TextField(
                controller: _valueController,
                decoration: const InputDecoration(
                  labelText: 'Температура (°C)',
                  border: OutlineInputBorder(),
                  hintText: '36.6',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),

            if (_selectedType == HealthRecordType.medication) ...[
              TextField(
                controller: _medicationNameController,
                decoration: const InputDecoration(
                  labelText: 'Название лекарства',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Дозировка',
                  border: OutlineInputBorder(),
                  hintText: 'Например: 5 мл, 1 таблетка',
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Заметки
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Заметки',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Кнопка сохранения
            ElevatedButton(
              onPressed: _saveRecord,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ChoiceChip(
              label: const Text('Все'),
              selected: _filterType == null,
              onSelected: (selected) {
                setState(() {
                  _filterType = null;
                });
              },
            ),
            const SizedBox(width: 8),
            ...HealthRecordType.values.map((type) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Row(
                    children: [
                      Text(HealthRecord.getTypeIcon(type)),
                      const SizedBox(width: 4),
                      Text(HealthRecord.getTypeName(type)),
                    ],
                  ),
                  selected: _filterType == type,
                  onSelected: (selected) {
                    setState(() {
                      _filterType = selected ? type : null;
                    });
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordCard(HealthRecord record) {
    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteRecord(record.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    HealthRecord.getTypeIcon(record.type),
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          HealthRecord.getTypeName(record.type),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          DateFormat('dd.MM.yyyy HH:mm').format(record.date),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Детали в зависимости от типа
              if (record.type == HealthRecordType.temperature && record.value != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTemperatureColor(record.value!).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.thermostat,
                        color: _getTemperatureColor(record.value!),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${record.value!.toStringAsFixed(1)} °C',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getTemperatureColor(record.value!),
                        ),
                      ),
                    ],
                  ),
                ),

              if (record.type == HealthRecordType.medication) ...[
                if (record.medicationName != null)
                  Text(
                    'Препарат: ${record.medicationName}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                if (record.dosage != null)
                  Text(
                    'Дозировка: ${record.dosage}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
              ],

              if (record.notes != null && record.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  record.notes!,
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemperatureChart() {
    return FutureBuilder<List<HealthRecord>>(
      future: _service.getTemperatureRecords(7),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }

        final records = snapshot.data!;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'График температуры (последние 7 дней)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 && value.toInt() < records.length) {
                                return Text(
                                  DateFormat('dd.MM').format(records[value.toInt()].date),
                                  style: const TextStyle(fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toStringAsFixed(1)}°',
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: records.asMap().entries.map((entry) {
                            return FlSpot(
                              entry.key.toDouble(),
                              entry.value.value ?? 36.6,
                            );
                          }).toList(),
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                        ),
                      ],
                      minY: 35,
                      maxY: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getTemperatureColor(double temp) {
    if (temp < 36.0) return Colors.blue;
    if (temp < 37.0) return Colors.green;
    if (temp < 38.0) return Colors.orange;
    return Colors.red;
  }
}
