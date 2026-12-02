// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/temp_recipe_model.dart';


// // Import your ItemModel file here

// class ItemsListScreen extends StatelessWidget {
//   const ItemsListScreen({super.key});

  

//   @override
//   Widget build(BuildContext context) {
//     final itemsRef = FirebaseFirestore.instance
//         .collection('recipes')
//         .withConverter<TempRecipeModel>(
//           fromFirestore: TempRecipeModel.fromFirestore,
//           toFirestore: (item, _) => item.toFirestore(),
//         );

//     return Scaffold(
//       appBar: AppBar(title: const Text('My Items')),
//       body: StreamBuilder<QuerySnapshot<TempRecipeModel>>(
//         stream: itemsRef.snapshots(),
//         builder: (context, snapshot) {
//           // 1. Handle Errors
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }

//           // 2. Handle Loading State
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           // 3. Extract the List of Models
//           final docs = snapshot.data?.docs ?? [];
//           final items = docs.map((doc) => doc.data()).toList();

//           // 4. Handle Empty State
//           if (items.isEmpty) {
//             return const Center(child: Text('No items found.'));
//           }

//           // 5. Display the List
//           return ListView.builder(
//             itemCount: items.length,
//             itemBuilder: (context, index) {
//               final item = items[index];
//               return ListTile(
//                 title: Text(item.title),
//                 subtitle: Text(item.directions),
//                 onTap: () {
//                   // Handle item tap
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }


// // Custom Function 2: mergeIngredients
// // Merges ingredients from multiple recipes for shopping list
// List<Map<String, dynamic>> mergeIngredients(List<dynamic> allIngredients) {
//   final Map<String, Map<String, dynamic>> merged = {};

//   for (final item in allIngredients) {
//     final name = (item['name'] as String).toLowerCase().trim();
//     final amount = (item['amount'] as num).toDouble();
//     final key = name;

//     if (merged.containsKey(key)) {
//       merged[key]!['amount'] =
//         (merged[key]!['amount'] as double) + amount;
//     } else {
//       merged[key] = {
//         'name': name,
//         'amount': amount,
//       };
//     }
//   }

//   return merged.values.toList()
//     ..sort((a, b) =>
//       (a['name'] as String).compareTo(b['name'] as String));
// }

// // Custom Function 3: formatIngredient
// // Formats ingredient for display: "2 cups flour"
// String formatIngredient(
//   double amount,
//   String name,
// ) {
//   // Remove trailing .0 for whole numbers
//   final amountStr = amount == amount.roundToDouble()
//     ? amount.toInt().toString()
//     : amount.toStringAsFixed(1);
//   return '$amountStr $name';
// }

// // Firestore Schema
// // Collection: recipes
// //   userId: String
// //   title: String
// //   description: String
// //   imageUrl: String
// //   prepTime: int (minutes)
// //   cookTime: int (minutes)
// //   servings: int
// //   difficulty: String (Easy | Medium | Hard)
// //   category: String (Breakfast | Lunch | Dinner | Dessert | Snack)
//   // ingredients: List<Map>
//   //   [{ name: 'flour', amount: 2.0}]
// //   rating: double
// //   isPublic: bool