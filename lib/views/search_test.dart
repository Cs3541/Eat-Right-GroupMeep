import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class IngredientSearchScreen extends StatefulWidget {
  const IngredientSearchScreen({super.key});

  @override
  State<IngredientSearchScreen> createState() => _IngredientSearchScreenState();
}

class _IngredientSearchScreenState extends State<IngredientSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Builds the Firestore stream based on the current search query
  Stream<QuerySnapshot> _getSearchStream() {
    // Replace 'your_collection' with your actual collection name
    final collection = FirebaseFirestore.instance.collection('nutrition');

    if (_searchQuery.isEmpty) {
      // Return a default limited list when the search bar is empty
      return collection.limit(20).snapshots();
    }

    // Prefix search on the Document ID
    return collection
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: _searchQuery)
        .where(FieldPath.documentId, isLessThan: '$_searchQuery\uf8ff')
        .limit(20)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Ingredients'),
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Enter Document ID...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
              },
            ),
          ),

          // 2. Live Results List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getSearchStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(child: Text('No matching documents found.'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return ListTile(
                      title: Text(
                        doc.id, // Displays the Document ID
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // Replace 'name' with a field from your document
                      subtitle: Text(data['name']?.toString() ?? 'No details'),
                      onTap: () {
                        // Handle tapping on a search result
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}









// import 'package:flutter/material.dart';
// import '../presenters/ingredient_presenter.dart';
// import '../models/ingredient_model.dart';

// class SelectedItem {
//   final String name;
//   final TextEditingController amountController;

//   SelectedItem({required this.name, String initialAmount = '1'})
//       : amountController = TextEditingController(text: initialAmount);

//   // Clean up the controller when the item is removed
//   void dispose() {
//     amountController.dispose();
//   }
// }

// class ItemSelectorScreen extends StatefulWidget {
//   const ItemSelectorScreen({super.key});

//   @override
//   State<ItemSelectorScreen> createState() => _ItemSelectorScreenState();
// }

// class _ItemSelectorScreenState extends State<ItemSelectorScreen> {
//   // 1. Your master list of searchable items
//   // final List<String> _allItems = [
//   //   'Apples',
//   //   'Bananas',
//   //   'Carrots',
//   //   'Chicken Breast',
//   //   'Olive Oil',
//   //   'Rice',
//   //   'Tomatoes',
//   // ];

//   final IngredientPresenter presenter = IngredientPresenter();
//   List<IngredientModel> get _allIngredients => presenter.ingredients;
//   bool _isLoading = true;

  

//   // 2. Your new list holding selected items + their amounts
//   final List<SelectedItem> _selectedIngredients = [];

//   void _addItem(String itemName) {
//     // Optional: Prevent duplicates
//     if (_selectedIngredients.any((item) => item.name == itemName)) return;

//     setState(() {
//       _selectedIngredients.add(SelectedItem(name: itemName));
//     });
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _selectedIngredients[index].dispose();
//       _selectedIngredients.removeAt(index);
//     });
//   }

//   @override
//   void dispose() {
//     for (var item in _selectedIngredients) {
//       item.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Select Items & Amounts')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             // SEARCH BAR
//             Autocomplete<String>(
//               optionsBuilder: (TextEditingValue textEditingValue) {
//                 if (textEditingValue.text.isEmpty) {
//                   return const Iterable<String>.empty();
//                 }
//                 return _allIngredients.where((item) => item.name
//                     .toLowerCase()
//                     .contains(textEditingValue.text.toLowerCase()))
//                     .map((item) => item.name); //maybe fix? nope.
//               },
//               onSelected: (String selection) {
//                 _addItem(selection);
//               },
//               fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
//                 return TextField(
//                   controller: controller,
//                   focusNode: focusNode,
//                   decoration: const InputDecoration(
//                     labelText: 'Search items...',
//                     prefixIcon: Icon(Icons.search),
//                     border: OutlineInputBorder(),
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(height: 20),

//             // SELECTED LIST WITH AMOUNT INPUTS
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _selectedIngredients.length,
//                 itemBuilder: (context, index) {
//                   final item = _selectedIngredients[index];
//                   return Card(
//                     margin: const EdgeInsets.only(bottom: 8),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 12, vertical: 8),
//                       child: Row(
//                         children: [
//                           // Item Name
//                           Expanded(
//                             child: Text(
//                               item.name,
//                               style: const TextStyle(fontSize: 16),
//                             ),
//                           ),
//                           // Amount Text Box
//                           SizedBox(
//                             width: 80,
//                             child: TextField(
//                               controller: item.amountController,
//                               keyboardType: TextInputType.number,
//                               textAlign: TextAlign.center,
//                               decoration: const InputDecoration(
//                                 labelText: 'Qty',
//                                 border: OutlineInputBorder(),
//                                 isDense: true,
//                               ),
//                             ),
//                           ),
//                           // Delete Button
//                           IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () => _removeItem(index),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }