import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ingredient_amount_model.dart';

class TempRecipeModel {
  final String recipeId;
  final String title;
  final String creatorID;
  final String creatorEmail;
  // double? rating;
  final String image;
  final String tags;
  final double servings;
  final double minutes;
  final List<IngredientAmountModel> ingredients;
  final String directions;
  final String notes;

  TempRecipeModel({
    required this.recipeId,
    required this.title,
    required this.creatorID,
    required this.creatorEmail,
    required this.image,
    required this.tags,
    required this.servings,
    required this.minutes,
    required this.ingredients,
    required this.directions,
    required this.notes,
  });

  // Converts a Firestore DocumentSnapshot into a TempRecipeModel
  factory TempRecipeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final rawList = snapshot.data()?['ingredients'] as List<dynamic>? ?? [];

final List<IngredientAmountModel> ingredientList = rawList
    .map((item) => IngredientAmountModel.fromMap(Map<String, dynamic>.from(item as Map)))
    .toList();

    final data = snapshot.data();
    return TempRecipeModel(
      recipeId: snapshot.id,
      title: data?['title'] ?? '',
      creatorID: data?['creatorID'] ?? '',
      creatorEmail: data?['creatorEmail'] ?? '',
      image: data?['image'] ?? '',
      tags: data?['tags'] ?? '',
      servings: data?['servings'] ?? 0,
      minutes: data?['minutes'] ?? 0,
      
      ingredients: ingredientList,
      directions: data?['directions'] ?? '',
      notes: data?['notes'] ?? '',
    );
  }

  // Converts a TempRecipeModel back to a Map for writing to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'creatorID': creatorID,
      'creatorEmail': creatorEmail,
      'image': image,
      'tags': tags,
      'servings': servings,
      'minutes': minutes,
      'ingredients': ingredients.map((e) => e.toMap()).toList(),
      'directions': directions,
      'notes': notes,
    };
  }
}