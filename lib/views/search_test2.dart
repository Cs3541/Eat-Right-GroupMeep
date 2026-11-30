import 'package:flutter/material.dart';
import '../presenters/ingredient_presenter.dart';
import '../models/ingredient_model.dart';

class SelectedItem {
  final String name;
  final TextEditingController amountController;

  SelectedItem({required this.name, String initialAmount = '1'})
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
    final IngredientPresenter presenter = IngredientPresenter();
    bool _isLoading = true;

    @override
    void initState() {
        super.initState();
        _loadIngredients();
    }

    Future<void> _loadIngredients() async {
        await presenter.loadIngredients();
        setState(() => _isLoading = false);
    }


    @override
    Widget build (BuildContext context) {
        final ingredients = presenter.ingredients;

        return Scaffold(
            appBar: AppBar(title: const Text('Ingredients')),
            body: 
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      itemCount: ingredients.length,
                      itemBuilder: (context, index) {
                          final ingredient = ingredients[index];
                          return ListTile(
                              title: Text(ingredient.name),
                          );
                      },
                  ),
        );
    }
}