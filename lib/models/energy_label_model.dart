import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EnergyLabel {
  final String energyLabelId;
  EnergyLabel({required this.energyLabelId});

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<EnergyLabel>> fetchEnergyLabels() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore.collection('energy_labels').where('userId', isEqualTo: userId).get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return EnergyLabel(
        energyLabelId: data['energyLabelId'],
      );
    }).toList();
  }

  static Future<void> addEnergyLabel(String energyLabelId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore.collection('energy_labels').add({
      'energyLabelId': energyLabelId,
      'userId': userId,
    });
  }
}