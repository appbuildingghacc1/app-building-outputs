import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            RecipeDetailScreen(store: widget.store, recipe: recipe),
      ),
    );
  }

  Future<void> _addRecipe() async {
    final Recipe? recipe = await showDialog<Recipe>(
      context: context,
      builder: (BuildContext context) => const _AddRecipeDialog(),
    );
    if (recipe != null) {
      widget.store.addRecipe(recipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final List<Recipe> recipes = widget.store.visibleRecipes;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: <Widget>[
              IconButton(
                tooltip: widget.store.favoritesOnly
                    ? 'Show all recipes'
                    : 'Show favourites',
                onPressed: widget.store.toggleFavoritesOnly,
                icon: Icon(
                  widget.store.favoritesOnly
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addRecipe,
            icon: const Icon(Icons.add),
            label: const Text('Add recipe'),
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: widget.store.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search recipes',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              widget.store.setQuery('');
                            },
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: recipes.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Recipe recipe = recipes[index];
                          return _RecipeCard(
                            recipe: recipe,
                            isFavorite: widget.store.isFavorite(recipe.id),
                            onTap: () => _openDetail(recipe),
                            onToggleFavorite: () =>
                                widget.store.toggleFavorite(recipe.id),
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

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Hero(
          tag: 'recipe-emoji-${recipe.id}',
          child: CircleAvatar(
            radius: 26,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Text(recipe.emoji, style: const TextStyle(fontSize: 26)),
          ),
        ),
        title: Text(
          recipe.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${recipe.minutes} min  •  ${recipe.servings} servings',
            style: theme.textTheme.bodySmall,
          ),
        ),
        trailing: IconButton(
          tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
          onPressed: onToggleFavorite,
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? theme.colorScheme.error : null,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.restaurant_menu,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text('No recipes found', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Try a different search or add a new recipe to your box.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRecipeDialog extends StatefulWidget {
  const _AddRecipeDialog();

  @override
  State<_AddRecipeDialog> createState() => _AddRecipeDialogState();
}

class _AddRecipeDialogState extends State<_AddRecipeDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _emojiController = TextEditingController(
    text: '🍽️',
  );
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController(
    text: '20',
  );
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _emojiController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final List<String> ingredients = _ingredientsController.text
        .split(',')
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList();
    final List<String> steps = _stepsController.text
        .split('\n')
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList();
    final int minutes = int.tryParse(_minutesController.text.trim()) ?? 20;
    final String emoji = _emojiController.text.trim();
    final String description = _descriptionController.text.trim();
    Navigator.of(context).pop<Recipe>(
      Recipe(
        id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        emoji: emoji.isEmpty ? '🍽️' : emoji,
        description: description.isEmpty
            ? 'A homemade recipe saved to your box.'
            : description,
        minutes: minutes <= 0 ? 20 : minutes,
        servings: 2,
        tags: const <String>['my recipe'],
        ingredients: ingredients.isEmpty
            ? const <String>['Add your ingredients here']
            : ingredients,
        steps: steps.isEmpty
            ? const <String>['Add your cooking steps here']
            : steps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New recipe'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (String? value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Please enter a title'
                        : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  SizedBox(
                    width: 72,
                    child: TextFormField(
                      controller: _emojiController,
                      textAlign: TextAlign.center,
                      maxLength: 2,
                      decoration: const InputDecoration(
                        labelText: 'Emoji',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minutesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                      ),
                      validator: (String? value) {
                        final int? minutes = int.tryParse(
                          value?.trim() ?? '',
                        );
                        return (minutes == null || minutes <= 0)
                            ? 'Enter a number'
                            : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Short description',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ingredientsController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ingredients (comma separated)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stepsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Steps (one per line)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
