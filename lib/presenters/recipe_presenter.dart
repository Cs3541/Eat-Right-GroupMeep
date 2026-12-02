import '../models/recipe_model.dart';
// import '../models/ingredient_amount_model.dart';

class RecipePresenter {
    final List<RecipeModel> _recipes = [];

    List<RecipeModel> get recipes => _recipes;

    Future<void> loadRecipes() async {
      final fetched = await RecipeModel.fetchRecipes();
      _recipes.clear();
      _recipes.addAll(fetched);
    }

    Future<void> addRecipe(String title, String creatorID, String creatorEmail, String image, String tags, double servings, double minutes, /* List<IngredientAmountModel> ingredients, */ String directions, String notes) async {
      await RecipeModel.addRecipe(title, creatorID, creatorEmail, image, tags, servings, minutes, /* ingredients, */ directions, notes);
      _recipes.add(RecipeModel(title: title, creatorID: creatorID, creatorEmail: creatorEmail, image: image, tags: tags, servings: servings, minutes: minutes, /* ingredients: ingredients, */ directions: directions, notes: notes));
      // Note: The RecipeModel constructor does not include recipeId or rating as they are commented out in the model.
    }
}