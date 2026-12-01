import 'package:flutter/material.dart';
import '../presenters/energy_label_presenter.dart';

class EnergyLabelScreen extends StatefulWidget {
  const EnergyLabelScreen({super.key});

  @override
  State<EnergyLabelScreen> createState() => _EnergyLabelScreenState();
}

class _EnergyLabelScreenState extends State<EnergyLabelScreen> {
  final EnergyLabelPresenter presenter = EnergyLabelPresenter();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEnergyLabels();
  }

  Future<void> _loadEnergyLabels() async {
    await presenter.loadEnergyLabels();
    setState(() => _isLoading = false);
  }

  void _showAddEnergyLabelDialog() {
    String name = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Energy Label'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Label'),
                onChanged: (value) => name = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (name.trim().isNotEmpty) {
                  await presenter.addEnergyLabel(name.trim());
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
    final energyLabels = presenter.energyLabelId;

    return Scaffold(
      appBar: AppBar(title: const Text('Energy Labels')),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
        itemCount: energyLabels.length,
        itemBuilder: (context, index) {
          final label = energyLabels[index];
          return ListTile(
            title: Text(label.energyLabelId),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEnergyLabelDialog,
        child: const Icon(Icons.add),
      ),
    );

  }
  
  }
