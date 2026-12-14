import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeRepository extends ChangeNotifier {
  RecipeRepository({List<Recipe>? seed})
      : _recipes = List<Recipe>.of(seed ?? defaultRecipes);

  final List<Recipe> _recipes;

  String _query = '';
  String _category = 'All';
  bool _favoritesOnly = false;

  List<Recipe> get all => List<Recipe>.unmodifiable(_recipes);

  String get query => _query;
  String get category => _category;
  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  List<String> get categories {
    final values = <String>{'All'};
    values.addAll(_recipes.map((r) => r.category));
    return values.toList();
  }

  List<Recipe> get visible {
    final query = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesQuery = query.isEmpty ||
          recipe.title.toLowerCase().contains(query) ||
          recipe.category.toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query) ||
          recipe.ingredients
              .any((ingredient) => ingredient.toLowerCase().contains(query));
      final matchesCategory =
          _category == 'All' || recipe.category == _category;
      final matchesFavorite = !_favoritesOnly || recipe.isFavorite;
      return matchesQuery && matchesCategory && matchesFavorite;
    }).toList();
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (value == _category) return;
    _category = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (value == _favoritesOnly) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  void resetFilters() {
    _query = '';
    _category = 'All';
    _favoritesOnly = false;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] =
        _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }
}

const List<Recipe> defaultRecipes = <Recipe>[
  Recipe(
    id: 'pasta',
    title: 'Creamy Tomato Pasta',
    description:
        'A weeknight staple: silky tomato sauce, garlic and a splash of cream.',
    category: 'Dinner',
    emoji: '🍝',
    minutes: 25,
    servings: 4,
    ingredients: <String>[
      '350 g rigatoni',
      '2 tbsp olive oil',
      '3 garlic cloves, minced',
      '400 g crushed tomatoes',
      '120 ml heavy cream',
      '50 g parmesan, grated',
      'Fresh basil and salt to taste',
    ],
    steps: <String>[
      'Cook the pasta in salted water until al dente, reserving a cup of pasta water.',
      'Warm the olive oil and cook the garlic for 30 seconds until fragrant.',
      'Add the crushed tomatoes and simmer for 8 minutes.',
      'Stir in the cream and parmesan, then fold in the pasta with a splash of pasta water.',
      'Finish with basil, salt and extra parmesan.',
    ],
  ),
  Recipe(
    id: 'pancakes',
    title: 'Fluffy Buttermilk Pancakes',
    description: 'Tall, tender pancakes that are ready before the coffee is.',
    category: 'Breakfast',
    emoji: '🥞',
    minutes: 20,
    servings: 3,
    isFavorite: true,
    ingredients: <String>[
      '250 g all-purpose flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '1/2 tsp baking soda',
      '300 ml buttermilk',
      '2 eggs',
      '3 tbsp melted butter',
      'Maple syrup for serving',
    ],
    steps: <String>[
      'Whisk the flour, sugar, baking powder and baking soda together.',
      'Beat the buttermilk, eggs and melted butter in a second bowl.',
      'Fold the wet mix into the dry mix until just combined; small lumps are fine.',
      'Cook ladlefuls on a buttered pan for 2 minutes per side.',
      'Stack high and serve with maple syrup.',
    ],
  ),
  Recipe(
    id: 'salad',
    title: 'Crunchy Rainbow Salad',
    description: 'A bright, crunchy bowl with a honey-lemon dressing.',
    category: 'Lunch',
    emoji: '🥗',
    minutes: 15,
    servings: 2,
    ingredients: <String>[
      '1 head romaine, chopped',
      '1 carrot, ribboned',
      '1/2 cucumber, sliced',
      '150 g cherry tomatoes, halved',
      '1 avocado, cubed',
      '2 tbsp olive oil',
      '1 tbsp lemon juice',
      '1 tsp honey',
    ],
    steps: <String>[
      'Toss the greens, carrot, cucumber and tomatoes in a large bowl.',
      'Whisk the olive oil, lemon juice and honey with a pinch of salt.',
      'Drizzle the dressing over the salad and top with avocado.',
    ],
  ),
  Recipe(
    id: 'brownies',
    title: 'Fudgy Dark Chocolate Brownies',
    description: 'Crackly tops and a gooey, deeply chocolate centre.',
    category: 'Dessert',
    emoji: '🍫',
    minutes: 40,
    servings: 9,
    isFavorite: true,
    ingredients: <String>[
      '200 g dark chocolate',
      '150 g butter',
      '200 g sugar',
      '3 eggs',
      '100 g flour',
      '30 g cocoa powder',
      '1/2 tsp sea salt',
    ],
    steps: <String>[
      'Heat the oven to 180°C and line a square tin.',
      'Melt the chocolate and butter together, then stir in the sugar.',
      'Beat in the eggs one at a time and fold in the flour and cocoa.',
      'Pour into the tin, sprinkle with sea salt and bake for 22-25 minutes.',
      'Cool before slicing into squares.',
    ],
  ),
  Recipe(
    id: 'soup',
    title: 'Roasted Squash Soup',
    description: 'Velvety, warming soup with ginger and toasted seeds.',
    category: 'Dinner',
    emoji: '🥣',
    minutes: 45,
    servings: 4,
    ingredients: <String>[
      '1 butternut squash, cubed',
      '1 onion, quartered',
      '2 garlic cloves',
      '1 tbsp grated ginger',
      '700 ml vegetable stock',
      '2 tbsp olive oil',
      'Pumpkin seeds to garnish',
    ],
    steps: <String>[
      'Roast the squash, onion and garlic with olive oil at 200°C for 30 minutes.',
      'Blend the roasted vegetables with the ginger and stock until smooth.',
      'Simmer for 10 minutes and season to taste.',
      'Serve topped with toasted pumpkin seeds.',
    ],
  ),
  Recipe(
    id: 'toast',
    title: 'Avocado Smash Toast',
    description: 'Five minutes, one pan, endless topping ideas.',
    category: 'Snack',
    emoji: '🥑',
    minutes: 10,
    servings: 1,
    ingredients: <String>[
      '2 slices sourdough',
      '1 ripe avocado',
      '1 tsp lime juice',
      'Chilli flakes',
      'Flaky salt',
      '1 soft-boiled egg (optional)',
    ],
    steps: <String>[
      'Toast the sourdough until golden and crisp.',
      'Smash the avocado with lime juice, salt and chilli flakes.',
      'Pile onto the toast and top with a halved soft-boiled egg if you like.',
    ],
  ),
];
