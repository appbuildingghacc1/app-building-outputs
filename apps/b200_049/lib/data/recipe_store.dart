import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _recipes.addAll(_seedRecipes);
  }

  final List<Recipe> _recipes = <Recipe>[];
  final Set<String> _favoriteIds = <String>{};

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);

  int get favoriteCount => _favoriteIds.length;

  List<String> get categories {
    final Set<String> values = <String>{};
    for (final Recipe recipe in _recipes) {
      values.add(recipe.category);
    }
    final List<String> sorted = values.toList()..sort();
    return sorted;
  }

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  static const List<Recipe> _seedRecipes = <Recipe>[
    Recipe(
      id: 'avocado-toast',
      title: 'Avocado Toast',
      emoji: '🥑',
      category: 'Breakfast',
      description: 'Crispy sourdough topped with creamy avocado, lime and chili flakes.',
      minutes: 10,
      servings: 2,
      ingredients: <String>[
        '2 slices sourdough bread',
        '1 ripe avocado',
        '1/2 lime, juiced',
        'Pinch of chili flakes',
        'Salt and black pepper',
      ],
      steps: <String>[
        'Toast the sourdough until golden and crisp.',
        'Mash the avocado with lime juice, salt and pepper.',
        'Spread generously over the toast and finish with chili flakes.',
      ],
    ),
    Recipe(
      id: 'berry-smoothie-bowl',
      title: 'Berry Smoothie Bowl',
      emoji: '🍓',
      category: 'Breakfast',
      description: 'A thick, frosty berry bowl with yogurt, oats and crunchy toppings.',
      minutes: 8,
      servings: 1,
      ingredients: <String>[
        '1 cup frozen mixed berries',
        '1/2 cup Greek yogurt',
        '1/4 cup milk',
        '2 tbsp rolled oats',
        '1 tbsp honey',
      ],
      steps: <String>[
        'Blend the frozen berries, yogurt, milk and honey until smooth.',
        'Pour into a chilled bowl and smooth the top.',
        'Sprinkle with oats and extra berries before serving.',
      ],
    ),
    Recipe(
      id: 'caesar-salad',
      title: 'Classic Caesar Salad',
      emoji: '🥗',
      category: 'Lunch',
      description: 'Crunchy romaine, garlicky croutons and a bright creamy dressing.',
      minutes: 20,
      servings: 2,
      ingredients: <String>[
        '1 head romaine lettuce',
        '1 cup croutons',
        '1/3 cup grated parmesan',
        '3 tbsp Caesar dressing',
        '1 clove garlic, minced',
      ],
      steps: <String>[
        'Chop the romaine and rinse it well, then pat dry.',
        'Toss the leaves with dressing and minced garlic.',
        'Top with croutons and a generous shower of parmesan.',
      ],
    ),
    Recipe(
      id: 'spaghetti-carbonara',
      title: 'Spaghetti Carbonara',
      emoji: '🍝',
      category: 'Dinner',
      description: 'Silky pasta tossed with eggs, parmesan and crispy pancetta.',
      minutes: 25,
      servings: 3,
      ingredients: <String>[
        '300 g spaghetti',
        '120 g pancetta, diced',
        '2 egg yolks',
        '1 whole egg',
        '3/4 cup grated parmesan',
        'Black pepper to taste',
      ],
      steps: <String>[
        'Boil the spaghetti in salted water until al dente.',
        'Crisp the pancetta in a pan over medium heat.',
        'Whisk the eggs with parmesan and pepper.',
        'Toss the hot pasta with pancetta, then stir in the egg mixture off the heat until glossy.',
      ],
    ),
    Recipe(
      id: 'chicken-curry',
      title: 'Coconut Chicken Curry',
      emoji: '🍛',
      category: 'Dinner',
      description: 'Tender chicken simmered in a fragrant coconut curry sauce.',
      minutes: 35,
      servings: 4,
      ingredients: <String>[
        '500 g chicken breast, cubed',
        '1 can coconut milk',
        '2 tbsp curry paste',
        '1 onion, sliced',
        '1 cup green beans',
        'Steamed rice, to serve',
      ],
      steps: <String>[
        'Soften the onion in a large pan, then stir in the curry paste.',
        'Add the chicken and cook until it is no longer pink.',
        'Pour in the coconut milk and simmer for 15 minutes.',
        'Add the green beans, cook 5 more minutes, and serve over rice.',
      ],
    ),
    Recipe(
      id: 'chocolate-chip-cookies',
      title: 'Chocolate Chip Cookies',
      emoji: '🍪',
      category: 'Dessert',
      description: 'Chewy centres, crisp edges and pools of melted dark chocolate.',
      minutes: 30,
      servings: 12,
      ingredients: <String>[
        '1/2 cup butter, softened',
        '1/2 cup brown sugar',
        '1/4 cup white sugar',
        '1 egg',
        '1 1/4 cups flour',
        '1 cup chocolate chips',
      ],
      steps: <String>[
        'Cream the butter with both sugars until fluffy.',
        'Beat in the egg, then fold in the flour and chocolate chips.',
        'Scoop onto a lined tray and bake at 180 °C for 10 to 12 minutes.',
        'Cool on the tray for 5 minutes before moving to a rack.',
      ],
    ),
  ];
}
