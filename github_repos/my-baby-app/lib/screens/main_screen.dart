import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'development_screen.dart';
import 'measurements_screen.dart';
import 'health_screen.dart';
import 'more_screen.dart';

/// Главный экран приложения с нижней навигацией
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const DevelopmentScreen(),
    const MeasurementsScreen(),
    const HealthScreen(),
    const MoreScreen(),
  ];

  final List<String> _titles = [
    'Главная',
    'Развитие',
    'Замеры',
    'Здоровье',
    'Ещё',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0
          ? null // Не показываем AppBar на главном экране
          : AppBar(
              title: Text(_titles[_currentIndex]),
            ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Домой',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.child_care),
            label: 'Развитие',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.straighten),
            label: 'Замеры',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Здоровье',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'Ещё',
          ),
        ],
      ),
    );
  }
}
