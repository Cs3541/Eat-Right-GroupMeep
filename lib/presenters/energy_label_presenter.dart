import '../models/energy_label_model.dart';

class EnergyLabelPresenter {
  final List<EnergyLabel> _energyLabelId = [];

  List<EnergyLabel> get energyLabelId => _energyLabelId;

  Future<void> loadEnergyLabels() async {
    final fetched = await EnergyLabel.fetchEnergyLabels();
    _energyLabelId..clear()..addAll(fetched);
  }

  Future<void> addEnergyLabel(String energyLabelId) async {
    await EnergyLabel.addEnergyLabel(energyLabelId);
    _energyLabelId.add(EnergyLabel(energyLabelId: energyLabelId));
  }

}