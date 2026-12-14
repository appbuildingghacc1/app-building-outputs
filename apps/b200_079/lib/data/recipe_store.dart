import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? recipes})
      : _recipes = List<Recipe>.of(recipes ?? _seed);

  final List<Recipe> _recipes;

  String _query = '';
  String _category = 'All';
  bool _favoritesOnly = false;

  String get query => _query;
  String get category => _category;
  bool get favoritesOnly => _favoritesOnly;

  List<String> get categories {
    final names = <String>{};
    for (final recipe in _recipes) {
      names.add(recipe.category);
    }
    final sorted = names.toList()..sort();
    return <String>['All', ...sorted];
  }

  List<Recipe> get visibleRecipes {
    final needle = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (_favoritesOnly && !recipe.favorite) {
        return false;
      }
      if (_category != 'All' && recipe.category != _category) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return recipe.title.toLowerCase().contains(needle) ||
          recipe.description.toLowerCase().contains(needle) ||
          recipe.ingredients
              .any((ingredient) => ingredient.toLowerCase().contains(needle));
    }).toList();
  }

  int get favoriteCount => _recipes.where((recipe) => recipe.favorite).length;

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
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

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) {
      return;
    }
    _favoritesOnly = value;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void updateRecipe(Recipe recipe) {
    final index = _recipes.indexWhere((item) => item.id == recipe.id);
    if (index == -1) {
      return;
    }
    _recipes[index] = recipe;
    notifyListeners();
  }

  void deleteRecipe(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    final removed = _recipes.removeAt(index);
    if (_category == removed.category &&
        !_recipes.any((recipe) => recipe.category == removed.category)) {
      _category = 'All';
    }
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) {
      return;
    }
    final recipe = _recipes[index];
    _recipes[index] = recipe.copyWith(favorite: !recipe.favorite);
    notifyListeners();
  }

  static const List<Recipe> _seed = <Recipe>[
    Recipe(
      id: 'avocado-toast',
      title: 'Avocado Toast',
      description: 'Crunchy sourdough piled with smashed avocado, chili flakes and a soft egg.',
      category: 'Breakfast',
      minutes: 10,
      servings: 2,
      emoji: '🥑',
      ingredients: <String>[
        '2 slices sourdough bread',
        '1 ripe avocado',
        '2 eggs',
        '1 tbsp lemon juice',
        'Chili flakes and salt',
      ],
      steps: <String>[
        'Toast the bread until golden and crisp.',
        'Mash the avocado with lemon juice, salt and chili flakes.',
        'Fry or poach the eggs to your liking.',
        'Spread the avocado on the toast and top with the eggs.',
      ],
    ),
    Recipe(
      id: 'garden-pasta',
      title: 'Garden Pasta',
      description: 'A bright weeknight pasta with tomatoes, spinach and plenty of garlic.',
      category: 'Dinner',
      minutes: 25,
      servings: 4,
      emoji: '🍝',
      ingredients: <String>[
        '400 g spaghetti',
        '3 cloves garlic',
        '250 g cherry tomatoes',
        '2 handfuls spinach',
        'Parmesan and olive oil',
      ],
      steps: <String>[
        'Cook the pasta in salted water until al dente.',
        'Soften the garlic in olive oil, then add the tomatoes.',
        'Stir in the spinach until it wilts.',
        'Toss with the pasta and finish with parmesan.',
      ],
    ),
    Recipe(
      id: 'chickpea-salad',
      title: 'Chickpea Salad',
      description: 'A fresh, protein-packed salad that keeps well for next-day lunches.',
      category: 'Lunch',
      minutes: 15,
      servings: 2,
      emoji: '🥗',
      ingredients: <String>[
        '1 can chickpeas, drained',
        '1 cucumber, diced',
        'Handful cherry tomatoes',
        'Feta cheese',
        'Lemon and olive oil dressing',
      ],
      steps: <String>[
        'Rinse and drain the chickpeas.',
        'Chop the cucumber and tomatoes.',
        'Combine everything in a bowl.',
        'Dress with lemon, olive oil and a pinch of salt.',
      ],
    ),
    Recipe(
      id: 'berry-pancakes',
      title: 'Berry Pancakes',
      description: 'Fluffy pancakes folded with berries and served with maple syrup.',
      category: 'Breakfast',
      minutes: 20,
      servings: 3,
      emoji: '🥞',
      ingredients: <String>[
        '200 g flour',
        '2 eggs',
        '250 ml milk',
        '1 tsp baking powder',
        '150 g mixed berries',
      ],
      steps: <String>[
        'Whisk flour, eggs, milk and baking powder into a batter.',
        'Fold in half of the berries.',
        'Cook spoonfuls in a hot buttered pan until bubbles form.',
        'Flip, finish cooking and serve with the remaining berries.',
      ],
    ),
    Recipe(
      id: 'spicy-tacos',
      title: 'Spicy Tacos',
      description: 'Smoky black bean tacos with quick-pickled onions and lime crema.',
      category: 'Dinner',
      minutes: 30,
      servings: 4,
      emoji: '🌮',
      ingredients: <String>[
        '8 corn tortillas',
        '2 cans black beans',
        '1 red onion',
        '2 limes',
        'Smoked paprika and cumin',
      ],
      steps: <String>[
        'Thinly slice the onion and pickle it in lime juice and salt.',
        'Fry the beans with spices until hot and fragrant.',
        'Warm the tortillas in a dry pan.',
        'Fill the tortillas and top with pickled onion and crema.',
      ],
    ),
    Recipe(
      id: 'mug-cake',
      title: 'Chocolate Mug Cake',
      description: 'A single-serving chocolate cake ready in five minutes flat.',
      category: 'Dessert',
      minutes: 5,
      servings: 1,
      emoji: '🍰',
      ingredients: <String>[
        '4 tbsp flour',
        '2 tbsp cocoa powder',
        '3 tbsp sugar',
        '3 tbsp milk',
        '2 tbsp melted butter',
      ],
      steps: <String>[
        'Stir the dry ingredients together in a mug.',
        'Add the milk and butter and mix until smooth.',
        'Microwave on high for 60 to 90 seconds.',
        'Let it cool for a minute before digging in.',
      ],
    ),
    Recipe(
      id: 'veggie-omelette',
      title: 'Veggie Omelette',
      description: 'A speedy omelette stuffed with peppers, mushrooms and cheddar.',
      category: 'Breakfast',
      minutes: 12,
      servings: 2,
      emoji: '🍳',
      ingredients: <String>[
        '4 eggs',
        '1 bell pepper',
        '100 g mushrooms',
        '50 g cheddar',
        'Butter and chives',
      ],
      steps: <String>[
        'Sauté the pepper and mushrooms in butter.',
        'Beat the eggs with a pinch of salt.',
        'Pour the eggs over the vegetables and cook gently.',
        'Add cheddar, fold and sprinkle with chives.',
      ],
    ),
    Recipe(
      id: 'tomato-soup',
      title: 'Roasted Tomato Soup',
      description: 'Slow-roasted tomatoes blended into a velvety, comforting soup.',
      category: 'Lunch',
      minutes: 35,
      servings: 4,
      emoji: '🍲',
      ingredients: <String>[
        '1 kg ripe tomatoes',
        '1 onion',
        '3 cloves garlic',
        '500 ml vegetable stock',
        'Basil and cream',
      ],
      steps: <String>[
        'Roast the tomatoes, onion and garlic until caramelised.',
        'Transfer to a pot and add the stock.',
        'Simmer for 15 minutes, then blend until smooth.',
        'Finish with basil and a swirl of cream.',
      ],
    ),
  ];
}
