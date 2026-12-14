import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

class RecipeEditScreen extends StatefulWidget {
  const RecipeEditScreen({super.key, required this.store, this.recipe});

  final RecipeStore store;
  final Recipe? recipe;

  @override
  State<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends State<RecipeEditScreen> {
  static const List<String> _emojis = <String>[
    '🍳',
    '🥗',
    '🍝',
    '🌮',
    '🍰',
    '🍜',
    '🥘',
    '🍲',
    '🥪',
    '🍕',
    '🍣',
    '🥞',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _minutes;
  late final TextEditingController _servings;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;
  late final List<String> _categories;

  late String _category;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _title = TextEditingController(text: recipe?.title ?? '');
    _description = TextEditingController(text: recipe?.description ?? '');
    _minutes = TextEditingController(text: '${recipe?.minutes ?? 20}');
    _servings = TextEditingController(text: '${recipe?.servings ?? 2}');
    _ingredients = TextEditingController(
      text: recipe?.ingredients.join('\n') ?? '',
    );
    _steps = TextEditingController(text: recipe?.steps.join('\n') ?? '');
    final existing = widget.store.categories
        .where((category) => category != 'All')
        .toList();
    if (existing.isEmpty) {
      existing.add('Dinner');
    }
    final current = recipe?.category;
    if (current != null && !existing.contains(current)) {
      existing.add(current);
    }
    _categories = existing;
    _category = current ?? existing.first;
    _emoji = recipe?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ingredients = _ingredients.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final steps = _steps.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final description = _description.text.trim();
    final recipe = Recipe(
      id: widget.recipe?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      description:
          description.isEmpty ? 'A homemade favorite from my recipe box.' : description,
      category: _category,
      minutes: int.parse(_minutes.text.trim()),
      servings: int.parse(_servings.text.trim()),
      emoji: _emoji,
      ingredients: ingredients,
      steps: steps,
      favorite: widget.recipe?.favorite ?? false,
    );
    if (widget.recipe == null) {
      widget.store.addRecipe(recipe);
    } else {
      widget.store.updateRecipe(recipe);
    }
    Navigator.of(context).pop();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _positiveNumber(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 1) {
      return 'Enter a number of at least 1';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.recipe != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit recipe' : 'New recipe'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Short description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(),
                    ),
                    validator: _positiveNumber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Servings',
                      border: OutlineInputBorder(),
                    ),
                    validator: _positiveNumber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Category',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _categories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Icon',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((emoji) {
                final selected = _emoji == emoji;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _emoji = emoji),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredients,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredients (one per line)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _steps,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Method (one step per line)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(editing ? 'Save changes' : 'Add to recipe box'),
            ),
          ],
        ),
      ),
    );
  }
}
