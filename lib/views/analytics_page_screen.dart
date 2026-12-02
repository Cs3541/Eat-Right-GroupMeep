import 'package:flutter/material.dart';
import '../home_screen.dart';
import 'nutrition_log_screen.dart';
import 'energy_log_screen.dart';
import 'planner_screen.dart' show sumNutritionForEvents, sumCompletedNutritionForEvents;



class AnalyticsPageScreen extends StatefulWidget {
  const AnalyticsPageScreen({super.key});

  @override State<AnalyticsPageScreen> createState() => _AnalyticsPageScreenState();

}

class _AnalyticsPageScreenState extends State<AnalyticsPageScreen> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [
    const EnergyLogScreen(),
    const NutritionLogScreen(),
  ];

  List<MapEntry<String, double>> _planned = [];
  List<MapEntry<String, double>> _eaten = [];

  @override
  void initState() {
    super.initState();
    _loadTotals();
  }

  Future<void> _loadTotals() async {
    // 1) All events this month (endDate defaults to now)
    final planned = await sumNutritionForEvents(
      startDate: DateTime(2026, 11, 1),
    );

    // 2) Only completed events, same range
    final eaten = await sumCompletedNutritionForEvents(
      startDate: DateTime(2026, 11, 1),
    );

    for (final e in planned) {
      debugPrint('planned ${e.key}: ${e.value.toStringAsFixed(2)}');
    }
    for (final e in eaten) {
      debugPrint('eaten   ${e.key}: ${e.value.toStringAsFixed(2)}');
    }

    if (!mounted) return;
    setState(() {
      _planned = planned;
      _eaten = eaten;
    });
  }


  void _onItemTapped(int index)  {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        children: [
          const ListTile(title: Text('Planned (all events)')),
          for (final e in _planned) ListTile(
            dense: true,
            title: Text(e.key),
            trailing: Text(e.value.toStringAsFixed(1)),
          ),
          const Divider(),
          const ListTile(title: Text('Eaten (completed only)')),
          for (final e in _eaten) ListTile(
            dense: true,
            title: Text(e.key),
            trailing: Text(e.value.toStringAsFixed(1)),
          )
        ]
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.electric_bolt),
            label: 'Energy',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lunch_dining),
            label: 'Nutrition',
          )
        ]
      )
    );
  }
}