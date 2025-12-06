import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/measurement.dart';
import '../models/baby_profile.dart';
import '../services/measurements_service.dart';
import '../services/storage_service.dart';

/// Экран замеров физических показателей
class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({Key? key}) : super(key: key);

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  final MeasurementsService _measurementsService = MeasurementsService();
  final StorageService _storageService = StorageService();
  
  List<Measurement> _measurements = [];
  BabyProfile? _profile;
  Map<String, List<Map<String, double>>>? _whoData;
  bool _isLoading = true;
  bool _isFormExpanded = false;

  // Контроллеры формы
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _headController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _editingId; // ID редактируемого замера

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _headController.dispose();
    super.dispose();
  }

  /// Загрузка данных
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Предзагрузка норм ВОЗ
      await _measurementsService.preloadStandards();
      
      // Загрузка профиля
      _profile = await _storageService.loadProfile();
      
      // Загрузка замеров
      _measurements = await _measurementsService.getMeasurements();
      
      // Загрузка данных ВОЗ для графиков
      if (_profile != null) {
        _whoData = await _measurementsService.getWHOChartData(_profile!.gender);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки данных: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Сохранение замера
  Future<void> _saveMeasurement() async {
    // Валидация
    if (_heightController.text.isEmpty ||
        _weightController.text.isEmpty ||
        _headController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пожалуйста, заполните все поля')),
      );
      return;
    }

    final double? height = double.tryParse(_heightController.text);
    final double? weight = double.tryParse(_weightController.text);
    final double? head = double.tryParse(_headController.text);

    if (height == null || weight == null || head == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректные числовые значения')),
      );
      return;
    }

    // Проверка на разумные пределы
    if (height < 30 || height > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Рост должен быть от 30 до 120 см')),
      );
      return;
    }

    if (weight < 1 || weight > 25) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Вес должен быть от 1 до 25 кг')),
      );
      return;
    }

    if (head < 25 || head > 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Обхват головы должен быть от 25 до 60 см')),
      );
      return;
    }

    try {
      final measurement = Measurement(
        id: _editingId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        date: _selectedDate,
        height: height,
        weight: weight,
        headCircumference: head,
      );

      if (_editingId != null) {
        await _measurementsService.updateMeasurement(measurement);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Замер обновлён')),
        );
      } else {
        await _measurementsService.addMeasurement(measurement);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Замер добавлен')),
        );
      }

      // Очистка формы
      _clearForm();
      
      // Обновление списка
      await _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка сохранения: $e')),
      );
    }
  }

  /// Очистка формы
  void _clearForm() {
    _heightController.clear();
    _weightController.clear();
    _headController.clear();
    _selectedDate = DateTime.now();
    _editingId = null;
    setState(() => _isFormExpanded = false);
  }

  /// Редактирование замера
  void _editMeasurement(Measurement measurement) {
    setState(() {
      _heightController.text = measurement.height.toStringAsFixed(1);
      _weightController.text = measurement.weight.toStringAsFixed(2);
      _headController.text = measurement.headCircumference.toStringAsFixed(1);
      _selectedDate = measurement.date;
      _editingId = measurement.id;
      _isFormExpanded = true;
    });
  }

  /// Удаление замера
  Future<void> _deleteMeasurement(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить замер?'),
        content: const Text('Это действие нельзя отменить'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _measurementsService.deleteMeasurement(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Замер удалён')),
      );
      await _loadData();
    }
  }

  /// Выбор даты
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: _profile?.birthDate ?? DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('ru'),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_profile == null) {
      return const Center(
        child: Text('Профиль не найден. Создайте профиль ребёнка.'),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Форма добавления/редактирования
              _buildForm(),
              const SizedBox(height: 16),
              
              // История замеров
              _buildHistoryTable(),
              const SizedBox(height: 24),
              
              // Графики и перцентили
              if (_measurements.isNotEmpty) ...[
                _buildHeightChart(),
                const SizedBox(height: 24),
                _buildWeightChart(),
                const SizedBox(height: 24),
                _buildHeadChart(),
              ] else
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text(
                      'Добавьте первый замер, чтобы увидеть графики',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Виджет формы добавления/редактирования
  Widget _buildForm() {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        initiallyExpanded: _isFormExpanded,
        onExpansionChanged: (expanded) {
          setState(() => _isFormExpanded = expanded);
        },
        title: Text(
          _editingId != null ? 'Редактировать замер' : 'Добавить замер',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: Icon(
          _editingId != null ? Icons.edit : Icons.add_circle,
          color: Theme.of(context).primaryColor,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Выбор даты
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Дата замера'),
                  subtitle: Text(DateFormat('dd MMMM yyyy', 'ru').format(_selectedDate)),
                  onTap: _selectDate,
                  tileColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                const SizedBox(height: 12),
                
                // Рост
                TextField(
                  controller: _heightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Рост (см)',
                    prefixIcon: Icon(Icons.height),
                    border: OutlineInputBorder(),
                    hintText: 'Например: 75.5',
                  ),
                ),
                const SizedBox(height: 12),
                
                // Вес
                TextField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Вес (кг)',
                    prefixIcon: Icon(Icons.monitor_weight),
                    border: OutlineInputBorder(),
                    hintText: 'Например: 9.5',
                  ),
                ),
                const SizedBox(height: 12),
                
                // Обхват головы
                TextField(
                  controller: _headController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Обхват головы (см)',
                    prefixIcon: Icon(Icons.face),
                    border: OutlineInputBorder(),
                    hintText: 'Например: 46.0',
                  ),
                ),
                const SizedBox(height: 16),
                
                // Кнопки
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (_editingId != null)
                      TextButton(
                        onPressed: _clearForm,
                        child: const Text('Отмена'),
                      ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _saveMeasurement,
                      child: Text(_editingId != null ? 'Обновить' : 'Сохранить'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Виджет таблицы истории
  Widget _buildHistoryTable() {
    if (_measurements.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              children: const [
                Icon(Icons.timeline, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  'Пока нет замеров',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'История замеров',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _measurements.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final measurement = _measurements[index];
                final ageInMonths = _measurementsService.calculateAgeInMonths(
                  _profile!.birthDate,
                  measurement.date,
                );
                
                return Dismissible(
                  key: Key(measurement.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (direction) async {
                    return await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Удалить замер?'),
                        content: const Text('Это действие нельзя отменить'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Отмена'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                  onDismissed: (direction) {
                    _measurementsService.deleteMeasurement(measurement.id);
                    setState(() {
                      _measurements.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Замер удалён')),
                    );
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      child: Text(
                        '${ageInMonths}м',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      DateFormat('dd MMMM yyyy', 'ru').format(measurement.date),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      'Рост: ${measurement.height.toStringAsFixed(1)} см  •  '
                      'Вес: ${measurement.weight.toStringAsFixed(2)} кг  •  '
                      'Голова: ${measurement.headCircumference.toStringAsFixed(1)} см',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _editMeasurement(measurement),
                    ),
                    onTap: () => _editMeasurement(measurement),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Виджет графика роста
  Widget _buildHeightChart() {
    return _buildChartCard(
      title: 'График роста',
      metric: 'height',
      unit: 'см',
      color: Colors.blue,
    );
  }

  /// Виджет графика веса
  Widget _buildWeightChart() {
    return _buildChartCard(
      title: 'График веса',
      metric: 'weight',
      unit: 'кг',
      color: Colors.green,
    );
  }

  /// Виджет графика обхвата головы
  Widget _buildHeadChart() {
    return _buildChartCard(
      title: 'График обхвата головы',
      metric: 'headCircumference',
      unit: 'см',
      color: Colors.orange,
    );
  }

  /// Универсальный виджет карточки с графиком
  Widget _buildChartCard({
    required String title,
    required String metric,
    required String unit,
    required Color color,
  }) {
    if (_whoData == null || _measurements.isEmpty) {
      return const SizedBox.shrink();
    }

    // Подготовка данных пользователя
    final List<FlSpot> userSpots = [];
    for (var measurement in _measurements) {
      final ageInMonths = _measurementsService.calculateAgeInMonths(
        _profile!.birthDate,
        measurement.date,
      ).toDouble();
      
      double value;
      switch (metric) {
        case 'height':
          value = measurement.height;
          break;
        case 'weight':
          value = measurement.weight;
          break;
        case 'headCircumference':
          value = measurement.headCircumference;
          break;
        default:
          value = 0;
      }
      
      userSpots.add(FlSpot(ageInMonths, value));
    }

    // Подготовка данных ВОЗ
    final String metricKey = metric == 'height' ? 'height' : 
                             metric == 'weight' ? 'weight' : 'head';
    final List<FlSpot> p3Spots = _whoData!['${metricKey}P3']!
        .map((d) => FlSpot(d['month']!, d['value']!))
        .toList();
    final List<FlSpot> p50Spots = _whoData!['${metricKey}P50']!
        .map((d) => FlSpot(d['month']!, d['value']!))
        .toList();
    final List<FlSpot> p97Spots = _whoData!['${metricKey}P97']!
        .map((d) => FlSpot(d['month']!, d['value']!))
        .toList();

    // Расчёт перцентиля последнего замера
    final lastMeasurement = _measurements.first;
    final lastAge = _measurementsService.calculateAgeInMonths(
      _profile!.birthDate,
      lastMeasurement.date,
    );
    
    double lastValue;
    switch (metric) {
      case 'height':
        lastValue = lastMeasurement.height;
        break;
      case 'weight':
        lastValue = lastMeasurement.weight;
        break;
      case 'headCircumference':
        lastValue = lastMeasurement.headCircumference;
        break;
      default:
        lastValue = 0;
    }

    final percentile = _measurementsService.calculatePercentile(
      value: lastValue,
      ageInMonths: lastAge,
      gender: _profile!.gender,
      metric: metric,
    );

    final interpretation = _measurementsService.getPercentileInterpretation(percentile);
    final isOutOfRange = _measurementsService.isOutOfNormalRange(percentile);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // График
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true, drawVerticalLine: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                      axisNameWidget: Text(unit, style: const TextStyle(fontSize: 12)),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 3,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                      axisNameWidget: const Text('Возраст (месяцы)', style: TextStyle(fontSize: 12)),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  minX: 0,
                  maxX: 24,
                  lineBarsData: [
                    // Данные пользователя
                    LineChartBarData(
                      spots: userSpots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                    // P3 (3-й перцентиль)
                    LineChartBarData(
                      spots: p3Spots,
                      isCurved: true,
                      color: Colors.red.withOpacity(0.5),
                      barWidth: 1.5,
                      dotData: FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                    // P50 (50-й перцентиль)
                    LineChartBarData(
                      spots: p50Spots,
                      isCurved: true,
                      color: Colors.green.withOpacity(0.7),
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                    // P97 (97-й перцентиль)
                    LineChartBarData(
                      spots: p97Spots,
                      isCurved: true,
                      color: Colors.red.withOpacity(0.5),
                      barWidth: 1.5,
                      dotData: FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Легенда
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem('Ваши данные', color),
                _buildLegendItem('P50 (норма)', Colors.green),
                _buildLegendItem('P3/P97 (границы)', Colors.red),
              ],
            ),
            const SizedBox(height: 16),
            
            // Перцентиль
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isOutOfRange ? Colors.red[50] : Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isOutOfRange ? Colors.red : Colors.blue,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isOutOfRange ? Icons.warning : Icons.info,
                        color: isOutOfRange ? Colors.red : Colors.blue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ваш ребёнок в ${percentile.toStringAsFixed(0)}-м перцентиле — $interpretation',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: isOutOfRange ? Colors.red[900] : Colors.blue[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isOutOfRange) ...[
                    const SizedBox(height: 8),
                    Text(
                      '⚠️ Показатель за пределами нормы. Рекомендуем обратиться к врачу',
                      style: TextStyle(
                        color: Colors.red[900],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Виджет элемента легенды
  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 3,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
