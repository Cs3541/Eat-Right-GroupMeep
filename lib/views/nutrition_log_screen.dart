import 'package:flutter/material.dart';
import '../presenters/nutrition_log_presenter.dart';
import '../theme/app_theme.dart';

class NutritionLogScreen extends StatefulWidget {
  const NutritionLogScreen({super.key});

  @override
  State<NutritionLogScreen> createState() => _NutritionLogScreenState();
}

class _NutritionLogScreenState extends State<NutritionLogScreen> {
  final NutritionLogPresenter _presenter = NutritionLogPresenter();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _presenter.loadNutritionLogs();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      // Keep your existing screen updates here
    });
  }

  Future<void> _loadNutritionLogs() async {
    await _presenter.loadNutritionLogs();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showAddNutritionLogDialog() {
    String newDate = '';
    String newLog = '';
    String newCalories = '';
    String newProteins = '';
    String newFats = '';
    String newCarbs = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(
              color: AppTheme.mediumGreen,
              width: 1.5,
            ),
          ),
          title: const Text(
            'Add Nutrition Log',
            style: TextStyle(
              color: AppTheme.darkBrown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  onChanged: (value) => newDate = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Nutrition Logs',
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                  onChanged: (value) => newLog = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Proteins',
                    prefixIcon: Icon(Icons.fitness_center),
                  ),
                  onChanged: (value) => newProteins = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Carbs',
                    prefixIcon: Icon(Icons.grain),
                  ),
                  onChanged: (value) => newCarbs = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Fats',
                    prefixIcon: Icon(Icons.water_drop),
                  ),
                  onChanged: (value) => newFats = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Calories',
                    prefixIcon: Icon(Icons.local_fire_department),
                  ),
                  onChanged: (value) => newCalories = value,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.mutedRed),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.darkGreen,
                foregroundColor: AppTheme.white,
              ),
              onPressed: () async {
                if (newDate.trim().isNotEmpty) {
                  await _presenter.addNutritionLog(
                    newDate.trim(),
                    newLog,
                    newCalories,
                    newProteins,
                    newFats,
                    newCarbs,
                  );
                  setState(() {});
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final nutritionLogs = _presenter.nutritionLog;

    return Scaffold(
      backgroundColor: AppTheme.lightGreen,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: AppTheme.lightGreen,
        elevation: 0,
        title: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.darkGreen,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.mediumGreen,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.mutedRed,
                    width: 2.5,
                  ),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: AppTheme.mutedRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Nutrition Logs',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.darkGreen,
              ),
            )
          : nutritionLogs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.mediumGreen,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.restaurant_menu,
                            size: 42,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Nutrition Logs Yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkBrown,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap the + button to add your first nutrition log.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.darkBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: nutritionLogs.length,
                  itemBuilder: (context, index) {
                    final nutritionLog = nutritionLogs[index];

                    return Card(
                      color: AppTheme.white,
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(
                          color: AppTheme.originalLightGreen,
                          width: 1.2,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGreen,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.mediumGreen,
                            ),
                          ),
                          child: const Icon(
                            Icons.restaurant,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                        title: Text(
                          nutritionLog.date,
                          style: const TextStyle(
                            color: AppTheme.darkBrown,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: nutritionLog.log != null
                            ? Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  nutritionLog.log!,
                                  style: const TextStyle(
                                    color: AppTheme.darkBrown,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddNutritionLogDialog,
        backgroundColor: AppTheme.darkGreen,
        foregroundColor: AppTheme.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppTheme.mediumGreen,
            width: 2,
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}