import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = buildSampleRecipes();

  final List<Recipe> _recipes;
  int _nextId = 100;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  List<Recipe> get favorites =>
      _recipes.where((Recipe recipe) => recipe.isFavorite).toList();

  Recipe findByTitle(String title) =>
      _recipes.firstWhere((Recipe recipe) => recipe.title == title);

  void toggleFavorite(Recipe recipe) {
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String description,
    required String emoji,
    required int minutes,
    required int servings,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: 'custom-${_nextId++}',
        title: title,
        description: description,
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }
}
