import 'package:flutter/material.dart';

import '../state/recipe_store.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _emoji = TextEditingController();
  final TextEditingController _minutes = TextEditingController(text: '20');
  final TextEditingController _servings = TextEditingController(text: '2');
  final TextEditingController _ingredients = TextEditingController();
  final TextEditingController _steps = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _emoji.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _positiveNumber(String? value) {
    final String? requiredError = _required(value);
    if (requiredError != null) {
      return requiredError;
    }
    final int? number = int.tryParse(value!.trim());
    if (number == null || number <= 0) {
      return 'Enter a number greater than 0';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    widget.store.addRecipe(
      title: _title.text.trim(),
      description: _description.text.trim(),
      emoji: _emoji.text.trim(),
      minutes: int.parse(_minutes.text.trim()),
      servings: int.parse(_servings.text.trim()),
      ingredients: _lines(_ingredients),
      steps: _lines(_steps),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Recipe name',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Short description',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _emoji,
                    maxLength: 4,
                    decoration: const InputDecoration(
                      labelText: 'Emoji',
                      hintText: '🍝',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredients,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                helperText: 'One ingredient per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (_lines(_ingredients).isEmpty) {
                  return 'Add at least one ingredient';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _steps,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Method',
                helperText: 'One step per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (_lines(_steps).isEmpty) {
                  return 'Add at least one step';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Save recipe'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
