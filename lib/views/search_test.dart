import '../models/nutrition_data.dart';
import 'package:flutter/material.dart';

class SelectedIngredient {
  final String name;
  final TextEditingController amountController;

  SelectedIngredient({required this.name, String initialAmount = '1'})
      : amountController = TextEditingController(text: initialAmount);

  // Clean up the controller when the item is removed
  void dispose() {
    amountController.dispose();
  }
}

class IngredientSearchScreen extends StatefulWidget {
  const IngredientSearchScreen({super.key});

  @override
  State<IngredientSearchScreen> createState() => _IngredientSearchScreenState();
}

class _IngredientSearchScreenState extends State<IngredientSearchScreen> {
  static const String _csvAsset = 'assets/files/nutrition.csv';

  // Loaded nutrition data (null until the CSV asset has been read)
  NutritionData? _nutritionData;

  // 1. Master list of searchable items, populated from NutritionData.searchNames
  List<String> _allIngredients = [];

  bool _isLoading = true;
  String? _loadError;

  // 2. List holding selected items + their amounts
  final List<SelectedIngredient> _selectedIngredients = [];

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  /// Assets must be loaded asynchronously, so the CSV is read with
  /// NutritionData.fromAsset and the names are filled in once it arrives.
  Future<void> _loadIngredients() async {
    try {
      final data = await NutritionData.fromAsset(_csvAsset);
      if (!mounted) return;
      setState(() {
        _nutritionData = data;
        // An empty query returns every name in file order.
        _allIngredients = data.searchNames('');
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load nutrition data: $e';
        _isLoading = false;
      });
    }
  }

  void _addIngredient(String itemName) {
    // Optional: Prevent duplicates
    if (_selectedIngredients.any((item) => item.name == itemName)) return;

    setState(() {
      _selectedIngredients.add(SelectedIngredient(name: itemName));
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _selectedIngredients[index].dispose();
      _selectedIngredients.removeAt(index);
    });
  }

  @override
  void dispose() {
    for (var item in _selectedIngredients) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Ingredients & Amounts')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Text(_loadError!, style: const TextStyle(color: Colors.red)),
      );
    }

    return Column(
      children: [
        // SEARCH BAR
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            final query = textEditingValue.text;
            if (query.isEmpty || _nutritionData == null) {
              return const Iterable<String>.empty();
            }
            // Case-insensitive "contains" match from NutritionData
            return _nutritionData!.searchNames(query);
          },
          onSelected: (String selection) {
            _addIngredient(selection);
          },
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: 'Search ${_allIngredients.length} items...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
            );
          },
        ),
        const SizedBox(height: 20),

        // SELECTED LIST WITH AMOUNT INPUTS
        Expanded(
          child: ListView.builder(
            itemCount: _selectedIngredients.length,
            itemBuilder: (context, index) {
              final item = _selectedIngredients[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      // Ingredient Name
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      // Amount Text Box
                      SizedBox(
                        width: 80,
                        child: TextField(
                          controller: item.amountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            labelText: 'Qty',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      // Delete Button
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeIngredient(index),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
