import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = List<Recipe>.unmodifiable(sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};

  String _query = '';
  String _category = 'All';
  bool _onlyFavorites = false;

  List<Recipe> get recipes => _recipes;
  String get query => _query;
  String get category => _category;
  bool get onlyFavorites => _onlyFavorites;
  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final Set<String> unique = <String>{'All'};
    for (final Recipe recipe in _recipes) {
      unique.add(recipe.category);
    }
    return unique.toList();
  }

  List<Recipe> get visibleRecipes {
    final String search = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      if (_onlyFavorites && !_favoriteIds.contains(recipe.id)) {
        return false;
      }
      if (_category != 'All' && recipe.category != _category) {
        return false;
      }
      if (search.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(search) ||
          recipe.description.toLowerCase().contains(search) ||
          recipe.category.toLowerCase().contains(search) ||
          recipe.ingredients
              .any((String item) => item.toLowerCase().contains(search));
    }).toList();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Recipe? recipeById(String id) {
    for (final Recipe recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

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

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _category = 'All';
    _onlyFavorites = false;
    notifyListeners();
  }
}
