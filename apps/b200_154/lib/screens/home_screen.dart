import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_store.dart';
import '../widgets/recipe_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    widget.store.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final RecipeStore store = widget.store;
        final List<Recipe> recipes = store.visibleRecipes;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: <Widget>[
              IconButton(
                tooltip: store.onlyFavorites
                    ? 'Show all recipes'
                    : 'Show favorites',
                onPressed: store.toggleOnlyFavorites,
                icon: Icon(
                  store.onlyFavorites ? Icons.favorite : Icons.favorite_border,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search recipes or ingredients',
                  leading: const Icon(Icons.search),
                  onChanged: store.setQuery,
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  scrollDirection: Axis.horizontal,
                  itemCount: store.categories.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String category = store.categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: store.category == category,
                      onSelected: (bool selected) =>
                          store.setCategory(category),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      recipes.length == 1
                          ? '1 recipe'
                          : '${recipes.length} recipes',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    if (store.favoriteCount > 0)
                      Text(
                        '${store.favoriteCount} saved',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(
                        emoji: store.onlyFavorites ? '💔' : '🍽️',
                        title: store.onlyFavorites
                            ? 'No favorites yet'
                            : 'No recipes found',
                        message: store.onlyFavorites
                            ? 'Tap the heart on a recipe to save it here.'
                            : 'Try a different search or clear the filters.',
                        onAction: _clearFilters,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: recipes.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Recipe recipe = recipes[index];
                          return RecipeCard(
                            recipe: recipe,
                            isFavorite: store.isFavorite(recipe.id),
                            onFavorite: () =>
                                store.toggleFavorite(recipe.id),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (BuildContext context) =>
                                      DetailScreen(
                                    store: store,
                                    recipeId: recipe.id,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.emoji,
    required this.title,
    required this.message,
    required this.onAction,
  });

  final String emoji;
  final String title;
  final String message;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onAction,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}
