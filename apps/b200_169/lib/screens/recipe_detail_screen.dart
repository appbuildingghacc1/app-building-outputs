import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.store,
    required this.recipe,
  });

  final RecipeStore store;
  final Recipe recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<String> _checkedIngredients = <String>{};

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final bool isFavorite = widget.store.isFavorite(widget.recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.recipe.title),
            actions: <Widget>[
              IconButton(
                tooltip:
                    isFavorite ? 'Remove from favourites' : 'Add to favourites',
                onPressed: () => widget.store.toggleFavorite(widget.recipe.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? theme.colorScheme.error : null,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: <Widget>[
              Center(
                child: Hero(
                  tag: 'recipe-emoji-${widget.recipe.id}',
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Text(
                      widget.recipe.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.recipe.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.recipe.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _InfoChip(
                    icon: Icons.schedule,
                    label: '${widget.recipe.minutes} min',
                  ),
                  _InfoChip(
                    icon: Icons.people_outline,
                    label: '${widget.recipe.servings} servings',
                  ),
                  for (final String tag in widget.recipe.tags)
                    _InfoChip(icon: Icons.label_outline, label: tag),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Ingredients',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final String ingredient in widget.recipe.ingredients)
                CheckboxListTile(
                  value: _checkedIngredients.contains(ingredient),
                  onChanged: (bool? checked) {
                    setState(() {
                      if (checked ?? false) {
                        _checkedIngredients.add(ingredient);
                      } else {
                        _checkedIngredients.remove(ingredient);
                      }
                    });
                  },
                  title: Text(ingredient),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              const SizedBox(height: 16),
              Text(
                'Method',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (int index = 0; index < widget.recipe.steps.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          '${index + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            widget.recipe.steps[index],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
