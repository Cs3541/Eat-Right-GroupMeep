import 'package:flutter/material.dart';

class IngredientAmountModel{
  final String name;
  final double amount;

  IngredientAmountModel({required this.name, required this.amount});

  // Factory constructor to parse each map in the list
  factory IngredientAmountModel.fromMap(Map<String, dynamic> map) {
    return IngredientAmountModel(
      name: map['name'] ?? '',
      amount: map['amount'] ?? 0.toDouble(),
    );
  }
  // 1. Convert child object to a Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
    };
  }

}