import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'nutrition_data.dart';
import 'package:flutter/services.dart';
import 'package:csv/csv.dart';


class IngredientModel {
  final String name;
  final double serving_size_g;
  final double calories;
  final double total_fat_g;
  final double saturated_fat_g;
  final double cholesterol_mg;
  final double sodium_mg;
  final double choline_mg;
  final double folate_mcg;
  final double folic_acid_mcg;
  final double niacin_mg;
  final double pantothenic_acid_mg;
  final double riboflavin_mg;
  final double thiamin_mg;
  final double vitamin_a_IU;
  final double vitamin_a_rae_mcg;
  final double carotene_alpha_mcg;
  final double carotene_beta_mcg;
  final double cryptoxanthin_beta_mcg;
  final double lutein_zeaxanthin_mcg;
  final double vitamin_b12_mcg;
  final double vitamin_b6_mg;
  final double vitamin_c_mg;
  final double vitamin_d_IU;
  final double vitamin_e_mg;
  final double tocopherol_alpha_mg;
  final double vitamin_k_mcg;
  final double calcium_mg;
  final double copper_mg;
  final double irom_mg;
  final double magnesium_mg;
  final double manganese_mg;
  final double phosphorous_mg;
  final double potassium_mg;
  final double selenium_mcg;
  final double zink_mg;
  final double protein_g;
  final double alanine_g;
  final double arginine_g;
  final double aspartic_acid_g;
  final double cystine_g;
  final double glutamic_acid_g;
  final double glycine_g;
  final double histidine_g;
  final double hydroxyproline_g;
  final double isoleucine_g;
  final double leucine_g;
  final double lysine_g;
  final double methionine_g;
  final double phenylalanine_g;
  final double proline_g;
  final double serine_g;
  final double threonine_g;
  final double tryptophan_g;
  final double tyrosine_g;
  final double valine_g;
  final double carbohydrate_g;
  final double fiber_g;
  final double sugars_g;
  final double fructose_g;
  final double galactose_g;
  final double glucose_g;
  final double lactose_g;
  final double maltose_g;
  final double sucrose_g;
  final double fat_g;
  final double saturated_fatty_acids_g;
  final double monounsaturated_fatty_acids_g;
  final double polyunsaturated_fatty_acids_g;
  final double fatty_acids_total_trans_mg;
  final double alcohol_g;
  final double ash_g;
  final double caffeine_mg;
  final double theobromine_mg;
  final double water_g;

  IngredientModel({
    required this.name,
    required this.serving_size_g,
    required this.calories,
    required this.total_fat_g,
    required this.alanine_g,
    required this.alcohol_g,
    required this.arginine_g,
    required this.ash_g,
    required this.aspartic_acid_g,
    required this.caffeine_mg,
    required this.calcium_mg,
    required this.carbohydrate_g,
    required this.carotene_alpha_mcg,
    required this.carotene_beta_mcg,
    required this.cholesterol_mg,
    required this.choline_mg,
    required this.copper_mg,
    required this.cryptoxanthin_beta_mcg,
    required this.cystine_g,
    required this.fat_g,
    required this.fatty_acids_total_trans_mg,
    required this.fiber_g,
    required this.folate_mcg,
    required this.folic_acid_mcg,
    required this.fructose_g,
    required this.galactose_g,
    required this.glucose_g,
    required this.glutamic_acid_g,
    required this.glycine_g,
    required this.histidine_g,
    required this.hydroxyproline_g,
    required this.irom_mg,
    required this.isoleucine_g,
    required this.lactose_g,
    required this.leucine_g,
    required this.lutein_zeaxanthin_mcg,
    required this.lysine_g,
    required this.magnesium_mg,
    required this.maltose_g,
    required this.manganese_mg,
    required this.methionine_g,
    required this.monounsaturated_fatty_acids_g,
    required this.niacin_mg,
    required this.pantothenic_acid_mg,
    required this.phenylalanine_g,
    required this.phosphorous_mg,
    required this.polyunsaturated_fatty_acids_g,
    required this.potassium_mg,
    required this.proline_g,
    required this.protein_g,
    required this.riboflavin_mg,
    required this.saturated_fat_g,
    required this.saturated_fatty_acids_g,
    required this.selenium_mcg,
    required this.serine_g,
    required this.sodium_mg,
    required this.sucrose_g,
    required this.sugars_g,
    required this.theobromine_mg,
    required this.thiamin_mg,
    required this.threonine_g,
    required this.tocopherol_alpha_mg,
    required this.tryptophan_g,
    required this.tyrosine_g,
    required this.valine_g,
    required this.vitamin_a_IU,
    required this.vitamin_a_rae_mcg,
    required this.vitamin_b6_mg,
    required this.vitamin_b12_mcg,
    required this.vitamin_c_mg,
    required this.vitamin_d_IU,
    required this.vitamin_e_mg,
    required this.vitamin_k_mcg,
    required this.water_g,
    required this.zink_mg,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;


  // Loaded nutrition data (null until the CSV asset has been read)
  NutritionData? _nutritionData;

  bool _isLoading = true;
  String? _loadError;
  static const String _csvAsset = 'assets/files/nutrition.csv';

  factory IngredientModel.fromCsvRow(List<dynamic> row) {
    return IngredientModel(
      name: row[0].toString(),
      serving_size_g: double.parse(row[1].toString()),
      calories: double.parse(row[2].toString()),
      total_fat_g: double.parse(row[3].toString()),
      saturated_fat_g: double.parse(row[4].toString()),
      cholesterol_mg: double.parse(row[5].toString()),
      sodium_mg: double.parse(row[6].toString()),
      choline_mg: double.parse(row[7].toString()),
      folate_mcg: double.parse(row[8].toString()),
      folic_acid_mcg: double.parse(row[9].toString()),
      niacin_mg: double.parse(row[10].toString()),
      pantothenic_acid_mg: double.parse(row[11].toString()),
      riboflavin_mg: double.parse(row[12].toString()),
      thiamin_mg: double.parse(row[13].toString()),
      vitamin_a_IU: double.parse(row[14].toString()),
      vitamin_a_rae_mcg: double.parse(row[15].toString()),
      carotene_alpha_mcg: double.parse(row[16].toString()),
      carotene_beta_mcg: double.parse(row[17].toString()),
      cryptoxanthin_beta_mcg: double.parse(row[18].toString()),
      lutein_zeaxanthin_mcg: double.parse(row[19].toString()),
      vitamin_b12_mcg: double.parse(row[20].toString()),
      vitamin_b6_mg: double.parse(row[21].toString()),
      vitamin_c_mg: double.parse(row[22].toString()),
      vitamin_d_IU: double.parse(row[23].toString()),
      vitamin_e_mg: double.parse(row[24].toString()),
      tocopherol_alpha_mg: double.parse(row[25].toString()),
      vitamin_k_mcg: double.parse(row[26].toString()),
      calcium_mg: double.parse(row[27].toString()),
      copper_mg: double.parse(row[28].toString()),
      irom_mg: double.parse(row[29].toString()),
      magnesium_mg: double.parse(row[30].toString()),
      manganese_mg: double.parse(row[31].toString()),
      phosphorous_mg: double.parse(row[32].toString()),
      potassium_mg: double.parse(row[33].toString()),
      selenium_mcg: double.parse(row[34].toString()),
      zink_mg: double.parse(row[35].toString()),
      protein_g: double.parse(row[36].toString()),
      alanine_g: double.parse(row[37].toString()),
      arginine_g: double.parse(row[38].toString()),
      aspartic_acid_g: double.parse(row[39].toString()),
      cystine_g: double.parse(row[40].toString()),
      glutamic_acid_g: double.parse(row[41].toString()),
      glycine_g: double.parse(row[42].toString()),
      histidine_g: double.parse(row[43].toString()),
      hydroxyproline_g: double.parse(row[44].toString()),
      isoleucine_g: double.parse(row[45].toString()),
      leucine_g: double.parse(row[46].toString()),
      lysine_g: double.parse(row[47].toString()),
      methionine_g: double.parse(row[48].toString()),
      phenylalanine_g: double.parse(row[49].toString()),
      proline_g: double.parse(row[50].toString()),
      serine_g: double.parse(row[51].toString()),
      threonine_g: double.parse(row[52].toString()),
      tryptophan_g: double.parse(row[53].toString()),
      tyrosine_g: double.parse(row[54].toString()),
      valine_g: double.parse(row[55].toString()),
      carbohydrate_g: double.parse(row[56].toString()),
      fiber_g: double.parse(row[57].toString()),
      sugars_g: double.parse(row[58].toString()),
      fructose_g: double.parse(row[59].toString()),
      galactose_g: double.parse(row[60].toString()),
      glucose_g: double.parse(row[61].toString()),
      lactose_g: double.parse(row[62].toString()),
      maltose_g: double.parse(row[63].toString()),
      sucrose_g: double.parse(row[64].toString()),
      fat_g: double.parse(row[65].toString()),
      saturated_fatty_acids_g: double.parse(row[66].toString()),
      monounsaturated_fatty_acids_g: double.parse(row[67].toString()),
      polyunsaturated_fatty_acids_g: double.parse(row[68].toString()),
      fatty_acids_total_trans_mg: double.parse(row[69].toString()),
      alcohol_g: double.parse(row[70].toString()),
      ash_g: double.parse(row[71].toString()),
      caffeine_mg: double.parse(row[72].toString()),
      theobromine_mg: double.parse(row[73].toString()),
      water_g: double.parse(row[74].toString()),
    );
  }

  // Future<List<IngredientModel>> _fetchItems() async {
  //   final userId = _auth.currentUser?.uid;
  //   if (userId == null) return [];

  //   try {
  //     final data = await NutritionData.fromAsset(_csvAsset);
      
  //   } catch (e) {
  //     _loadError = 'Could not load nutrition data: $e';
  //     _isLoading = false;
  //   }
  // }

  static Future<List<IngredientModel>> fetchIngredients() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    // 1. Read the CSV file as a string
    final rawData = await rootBundle.loadString(_csvAsset);

    // 2. Parse the string into a list of rows (for csv ^7.0.0 / ^8.0.0)
    // Note: If on csv ^6.0.0, use: const CsvToListConverter().convert(rawData)
    final List<List<dynamic>> rows = csv.decode(rawData);

    // 3. Skip the header row (.skip(1)) and map each row to an Item
    return rows
        .skip(1)
        .where((row) => row.isNotEmpty) // Avoid trailing blank lines
        .map((row) => IngredientModel.fromCsvRow(row))
        .toList();
  }
}