import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBook extends ChangeNotifier {
  RecipeBook({List<Recipe>? initialRecipes})
      : _recipes = List<Recipe>.of(initialRecipes ?? sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  String _category = 'All';

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  String get category => _category;
  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final values = <String>{};
    for (final recipe in _recipes) {
      values.add(recipe.category);
    }
    return ['All', ...values];
  }

  List<Recipe> get visibleRecipes {
    final normalizedQuery = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesCategory =
          _category == 'All' || recipe.category == _category;
      final matchesQuery = normalizedQuery.isEmpty ||
          recipe.title.toLowerCase().contains(normalizedQuery) ||
          recipe.description.toLowerCase().contains(normalizedQuery) ||
          recipe.ingredients.any(
            (ingredient) => ingredient.toLowerCase().contains(normalizedQuery),
          );
      return matchesCategory && matchesQuery;
    }).toList();
  }

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = 'All';
    notifyListeners();
  }

  bool toggleFavorite(String recipeId) {
    final isNowFavorite = !_favoriteIds.remove(recipeId);
    if (isNowFavorite) {
      _favoriteIds.add(recipeId);
    }
    notifyListeners();
    return isNowFavorite;
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    _query = '';
    _category = 'All';
    notifyListeners();
  }
}
