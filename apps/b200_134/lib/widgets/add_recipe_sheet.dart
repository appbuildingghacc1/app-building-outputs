import 'package:flutter/material.dart';

import '../models/recipe.dart';

class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key});

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  static const _categories = ['Breakfast', 'Lunch', 'Dinner', 'Baking'];
  static const _emojiByCategory = {
    'Breakfast': '🍳',
    'Lunch': '🥪',
    'Dinner': '🍲',
    'Baking': '🧁',
  };
  static const _accentByCategory = {
    'Breakfast': Color(0xFFAA5A27),
    'Lunch': Color(0xFF4D7858),
    'Dinner': Color(0xFFB14736),
    'Baking': Color(0xFF9B5A34),
  };

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minutesController = TextEditingController(text: '25');
  final _servingsController = TextEditingController(text: '4');
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  String _category = 'Dinner';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _lines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _validateLines(String? value, String message) {
    return _lines(value ?? '').isEmpty ? message : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final minutes = int.tryParse(_minutesController.text.trim()) ?? 25;
    final servings = int.tryParse(_servingsController.text.trim()) ?? 4;

    Navigator.of(context).pop(
      Recipe(
        id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        description: description.isEmpty
            ? 'A homemade addition to your recipe box.'
            : description,
        category: _category,
        minutes: minutes,
        servings: servings,
        ingredients: List<String>.unmodifiable(
          _lines(_ingredientsController.text),
        ),
        steps: List<String>.unmodifiable(_lines(_stepsController.text)),
        emoji: _emojiByCategory[_category] ?? '🍽️',
        accent: _accentByCategory[_category] ?? const Color(0xFF91542F),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add a recipe',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'It will stay in your recipe box for this session.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Recipe name',
                  hintText: 'Sunday morning pancakes',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give your recipe a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Short description',
                  hintText: 'What makes this one special?',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: [
                        for (final category in _categories)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      controller: _minutesController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Minutes'),
                      validator: (value) {
                        final minutes = int.tryParse(value?.trim() ?? '');
                        if (minutes == null || minutes <= 0) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _servingsController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Servings'),
                validator: (value) {
                  final servings = int.tryParse(value?.trim() ?? '');
                  if (servings == null || servings <= 0) {
                    return 'Enter a valid number of servings';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ingredientsController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Ingredients',
                  hintText: 'One ingredient per line',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    _validateLines(value, 'Add at least one ingredient'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stepsController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Method',
                  hintText: 'One step per line',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    _validateLines(value, 'Add at least one step'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add to recipe box'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
