import '../models/testOldRecipe_model.dart';

class OldRecipePresenter {
    final List<OldRecipeModel> _oldRecipes = [];

    List<OldRecipeModel> get oldRecipes => _oldRecipes;

    Future<void> loadRecipes() async {
      final fetched = await OldRecipeModel.fetchRecipes();
      _oldRecipes.clear();
      _oldRecipes.addAll(fetched);
    }

    Future<void> addRecipe(String title, String createdBy, /*double? rating, */ String image, String tags, double servings, double minutes, String ingredients, String directions, String notes) async {
      await OldRecipeModel.addRecipe(title, createdBy, /* rating, */ image, tags, servings, minutes, ingredients, directions, notes);
      _oldRecipes.add(OldRecipeModel(title: title, /* recipeId: '', */ /* rating: rating, */ servings: servings, minutes: minutes, createdBy: createdBy, image: image, tags: tags, ingredients: ingredients, directions: directions, notes: notes));
      // Note: The RecipeModel constructor does not include recipeId or rating as they are commented out in the model.
    }
}