import 'package:flutter/material.dart';
import '../presenters/energy_log_presenter.dart';
import '../presenters/energy_label_presenter.dart';

class EnergyLogScreen extends StatefulWidget {
  const EnergyLogScreen({super.key});

  @override
  State<EnergyLogScreen> createState() => _EnergyLogScreenState();
}

class _EnergyLogScreenState extends State<EnergyLogScreen> {
  final EnergyLogPresenter _presenter = EnergyLogPresenter();
  final EnergyLabelPresenter _labelPresenter = EnergyLabelPresenter();

  bool _isLoading = true;
  String? _selectedEnergyLabelFilter;
  String? _newEnergyLog;
  List<String> _energyLevelLabels = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _presenter.loadEnergyLogs();
    await _labelPresenter.loadEnergyLabels();
    setState(() {
      _isLoading = false;
      _energyLevelLabels = _labelPresenter.energyLabelId.map((c) => c.energyLabelId).toList();
    });
  }

  Future<void> _loadEnergyLogs() async {
    await _presenter.loadEnergyLogs();
    setState(() => _isLoading = false);
  }

  void _showAddEnergyLogDialog() {
    String newDate = '';
    String newLog = '';
    _newEnergyLog = _energyLevelLabels.isNotEmpty ? _energyLevelLabels.first : null;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
          title: const Text('Add Energy Log'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'enter log date',
                ),
                onChanged: (value) => newDate = value,
              ),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'enter energy log',
                ),
                onChanged: (value) {
                  newLog = value;
                },
              ),
              const SizedBox(height: 10),
              DropdownButton<String>(
                value: _newEnergyLog,
                items: _energyLevelLabels.map((label) {
                  return DropdownMenuItem(value: label, child: Text(label));
                }).toList(),
                onChanged: (value) => setDialogState(() => _newEnergyLog = value),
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
                if (newDate.trim().isNotEmpty && _newEnergyLog != null) {
                  await _presenter.addEnergyLog(newDate.trim(), _newEnergyLog!, newLog.trim());
                  setState(() {});
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
          }
        );
        
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final energyLogs = _presenter.energyLog;
    final displayedEnergyLogs = _selectedEnergyLabelFilter == null ? energyLogs : energyLogs.where((a) => a.energyLabelIdLog == _selectedEnergyLabelFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Energy Logs'),
        actions: [
          if (_energyLevelLabels.isNotEmpty) DropdownButton<String>(hint: const Text(
            'Filter by Energy Level',
            style: TextStyle(color: Colors.white),
          ),
          dropdownColor: Colors.green,
          value: _selectedEnergyLabelFilter,
          onChanged: (value) {
            setState(() {
              _selectedEnergyLabelFilter = value;
            });
          },
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('All Levels'),
            ),
            ..._energyLevelLabels.map(
              (label) => DropdownMenuItem(value: label, child: Text(label)),
            ),
          ],
          ),
        ],
      ),

      body: _isLoading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
        itemCount: displayedEnergyLogs.length,
        itemBuilder: (context, index) {
          final energyLog = displayedEnergyLogs[index];
          return ListTile(
            title: Text(energyLog.dateEnergy),
            subtitle: Text('Date: ${energyLog.dateEnergy} | Level: ${energyLog.energyLabelIdLog}'),
          );
        }
      )
    );
  }
}

