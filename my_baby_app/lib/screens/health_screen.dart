import 'package:flutter/material.dart';
import 'vaccinations_tab.dart';
import 'teeth_tab.dart';
import 'health_records_tab.dart';

/// Экран "Здоровье" с тремя подразделами
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Здоровье'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.secondary,
          labelColor: theme.colorScheme.onPrimary,
          unselectedLabelColor: theme.colorScheme.onPrimary.withOpacity(0.7),
          tabs: const [
            Tab(
              icon: Icon(Icons.vaccines),
              text: 'Прививки',
            ),
            Tab(
              icon: Icon(Icons.sentiment_satisfied_alt),
              text: 'Зубы',
            ),
            Tab(
              icon: Icon(Icons.medical_services),
              text: 'Лекарства',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          VaccinationsTab(),
          TeethTab(),
          HealthRecordsTab(),
        ],
      ),
    );
  }
}
