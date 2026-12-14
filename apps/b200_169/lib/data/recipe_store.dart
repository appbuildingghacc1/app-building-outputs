import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? initial}) : _recipes = initial ?? _seedRecipes();

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};
  String _query = '';
  bool _favoritesOnly = false;

  List<Recipe> get allRecipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;

  List<Recipe> get visibleRecipes {
    final String needle = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      final bool matchesFavorite =
          !_favoritesOnly || _favoriteIds.contains(recipe.id);
      if (!matchesFavorite) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.tags.any((String tag) => tag.toLowerCase().contains(needle));
    }).toList();
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }
}

List<Recipe> _seedRecipes() {
  return const <Recipe>[
    Recipe(
      id: 'pancakes',
      title: 'Fluffy Pancakes',
      emoji: '🥞',
      description:
          'Tall, pillowy pancakes with a golden crust — perfect for a slow weekend morning.',
      minutes: 25,
      servings: 4,
      tags: <String>['breakfast', 'vegetarian'],
      ingredients: <String>[
        '2 cups all-purpose flour',
        '2 tbsp sugar',
        '2 tsp baking powder',
        '1/2 tsp salt',
        '2 eggs',
        '1 1/2 cups milk',
        '3 tbsp melted butter',
      ],
      steps: <String>[
        'Whisk the flour, sugar, baking powder, and salt together.',
        'Beat the eggs with the milk and melted butter.',
        'Fold the wet mixture into the dry ingredients until just combined.',
        'Cook on a buttered skillet until bubbles form, then flip.',
        'Serve warm with syrup and fresh fruit.',
      ],
    ),
    Recipe(
      id: 'pasta',
      title: 'Tomato Basil Pasta',
      emoji: '🍝',
      description:
          'A bright weeknight pasta tossed with garlic, ripe tomatoes, and plenty of basil.',
      minutes: 30,
      servings: 2,
      tags: <String>['dinner', 'vegetarian'],
      ingredients: <String>[
        '250 g spaghetti',
        '3 cloves garlic, sliced',
        '400 g cherry tomatoes',
        'Handful of fresh basil',
        '3 tbsp olive oil',
        'Salt and black pepper',
      ],
      steps: <String>[
        'Boil the spaghetti in well-salted water until al dente.',
        'Warm the olive oil and gently fry the garlic until fragrant.',
        'Add the tomatoes and cook until they begin to burst.',
        'Toss the drained pasta through the sauce with a splash of pasta water.',
        'Finish with basil, salt, pepper, and a drizzle of olive oil.',
      ],
    ),
    Recipe(
      id: 'salad',
      title: 'Crunchy Garden Salad',
      emoji: '🥗',
      description:
          'Crisp greens, crunchy vegetables, and a tangy lemon dressing in one bowl.',
      minutes: 15,
      servings: 2,
      tags: <String>['lunch', 'healthy'],
      ingredients: <String>[
        'Mixed salad leaves',
        '1 cucumber, sliced',
        '1 carrot, grated',
        '10 cherry tomatoes',
        '1 lemon, juiced',
        '2 tbsp olive oil',
      ],
      steps: <String>[
        'Wash and dry the salad leaves.',
        'Combine the leaves, cucumber, carrot, and tomatoes in a bowl.',
        'Whisk the lemon juice with the olive oil and a pinch of salt.',
        'Pour the dressing over the salad and toss gently.',
      ],
    ),
    Recipe(
      id: 'cookies',
      title: 'Chocolate Chip Cookies',
      emoji: '🍪',
      description:
          'Chewy centres, crisp edges, and pools of dark chocolate in every bite.',
      minutes: 35,
      servings: 12,
      tags: <String>['dessert', 'baking'],
      ingredients: <String>[
        '115 g softened butter',
        '100 g brown sugar',
        '50 g white sugar',
        '1 egg',
        '1 tsp vanilla extract',
        '175 g flour',
        '1/2 tsp baking soda',
        '150 g chocolate chips',
      ],
      steps: <String>[
        'Preheat the oven to 180°C and line a baking tray.',
        'Cream the butter with both sugars until light and fluffy.',
        'Beat in the egg and vanilla extract.',
        'Fold in the flour, baking soda, and chocolate chips.',
        'Spoon onto the tray and bake for 10–12 minutes.',
        'Cool on the tray for five minutes before serving.',
      ],
    ),
    Recipe(
      id: 'soup',
      title: 'Roasted Butternut Soup',
      emoji: '🍲',
      description:
          'Silky roasted squash soup with a hint of ginger and a swirl of cream.',
      minutes: 50,
      servings: 4,
      tags: <String>['dinner', 'cosy'],
      ingredients: <String>[
        '1 butternut squash, cubed',
        '1 onion, chopped',
        '2 cm fresh ginger, grated',
        '2 cloves garlic',
        '750 ml vegetable stock',
        '2 tbsp cream',
      ],
      steps: <String>[
        'Roast the squash with the onion and garlic until tender.',
        'Transfer to a pot with the ginger and vegetable stock.',
        'Simmer for 15 minutes, then blend until smooth.',
        'Season to taste and swirl in the cream before serving.',
      ],
    ),
  ];
}
