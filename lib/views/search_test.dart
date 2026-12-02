import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/temp_recipe_model.dart';


// Import your ItemModel file here

class ItemsListScreen extends StatelessWidget {
  const ItemsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final itemsRef = FirebaseFirestore.instance
        .collection('recipes')
        .withConverter<TempRecipeModel>(
          fromFirestore: TempRecipeModel.fromFirestore,
          toFirestore: (item, _) => item.toFirestore(),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('My Items')),
      body: StreamBuilder<QuerySnapshot<TempRecipeModel>>(
        stream: itemsRef.snapshots(),
        builder: (context, snapshot) {
          // 1. Handle Errors
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // 2. Handle Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 3. Extract the List of Models
          final docs = snapshot.data?.docs ?? [];
          final items = docs.map((doc) => doc.data()).toList();

          // 4. Handle Empty State
          if (items.isEmpty) {
            return const Center(child: Text('No items found.'));
          }

          // 5. Display the List
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.title),
                subtitle: Text(item.directions),
                onTap: () {
                  // Handle item tap
                },
              );
            },
          );
        },
      ),
    );
  }
}
