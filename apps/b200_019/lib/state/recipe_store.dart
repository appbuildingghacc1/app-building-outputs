import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  final List<Recipe> _recipes = List<Recipe>.of(sampleRecipes);
  final Set<String> _favoriteIds = <String>{};

  String _query = '';
  RecipeCategory? _category;
  bool _favoritesOnly = false;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;

  RecipeCategory? get category => _category;

  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _favoriteIds.length;

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty || _category != null || _favoritesOnly;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  List<Recipe> get visibleRecipes {
    final normalizedQuery = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (_category != null && recipe.category != _category) {
        return false;
      }
      if (_favoritesOnly && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (normalizedQuery.isEmpty) {
        return true;
      }
      final haystack = <String>[
        recipe.title,
        recipe.description,
        recipe.category.label,
        recipe.difficulty,
        ...recipe.tags,
        for (final ingredient in recipe.ingredients) ingredient.name,
      ].join(' ').toLowerCase();
      return haystack.contains(normalizedQuery);
    }).toList(growable: false);
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(RecipeCategory? value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }
}
