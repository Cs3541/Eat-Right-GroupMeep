import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ingredient_amount_model.dart';



class RecipeModel {
  final String title;
  // final String recipeId;
  final String creatorID;
  final String creatorEmail;
  // double? rating;
  final String image;
  final String tags;
  final double servings;
  final double minutes;
  // final List<IngredientAmountModel> ingredients;
  final String directions;
  final String notes;


  RecipeModel({required this.title, /* required this.recipeId, */ required this.creatorID, required this.creatorEmail, /* this.rating, */ required this.image, required this.tags, required this.servings, required this.minutes, /* required this.ingredients, */ required this.directions, required this.notes});

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;


  static Future<List<RecipeModel>> fetchRecipes() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('recipes')
      // .where('title', isEqualTo: title)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      
      
      // final Map<String, Map<String, dynamic>> merged = {};
      // final allIngredients = data['ingredients'] as List<dynamic>? ?? [];
        
      // for (final item in allIngredients) {
      //   final name = (item['name'] as String).toLowerCase().trim();
      //   final amount = (item['amount'] as num).toDouble();
      //   final key = name;

      //   if (merged.containsKey(key)) {
      //     merged[key]!['amount'] =
      //       (merged[key]!['amount'] as double) + amount;
      //   } else {
      //     merged[key] = {
      //       'name': name,
      //       'amount': amount,
      //     };
      //   }
      // }

      return RecipeModel(
        title: data['title'],
        creatorID: data['creatorID'],
        creatorEmail: data['creatorEmail'],
        // rating: data['rating'],
        image: data['image'],
        tags: data['tags'],
        servings: (data['servings'] as num).toDouble(),
        minutes: (data['minutes'] as num).toDouble(),
        // ingredients: merged.values
        //   .map((e) => IngredientAmountModel.fromMap(e))
        //   .toList(),
        directions: data['directions'],
        notes: data['notes'],
        );
      }).toList();
    }

    static Future<void> addRecipe(String title, String creatorID, String creatorEmail, String image, String tags, double servings, double minutes, /* List<IngredientAmountModel> ingredients, */ String directions, String notes) async {

      final newRef = _firestore.collection('recipes').doc();
      await newRef.set({
        'title': title,
        'createdAt': FieldValue.serverTimestamp(),
        'creatorID': creatorID,
        'creatorEmail': creatorEmail,
        // 'rating': rating,
        'image': image,
        'tags': tags,
        'servings': servings,
        'minutes': minutes,
        // 'ingredients': ingredients.map((ingredient) => {
        //   'name': ingredient.name,
        //   'amount': ingredient.amount,
        // }).toList(),
        'directions': directions,
        'notes': notes,
      });
    }
}