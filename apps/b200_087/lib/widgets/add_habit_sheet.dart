import 'package:flutter/material.dart';

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.onAdd});

  final void Function(String name, IconData icon) onAdd;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<IconData> _icons = [
    Icons.fitness_center,
    Icons.menu_book,
    Icons.water_drop,
    Icons.bedtime,
    Icons.self_improvement,
    Icons.directions_run,
    Icons.spa,
    Icons.brush,
    Icons.music_note,
    Icons.code,
    Icons.local_cafe,
    Icons.eco,
  ];

  final TextEditingController _controller = TextEditingController();
  int _selectedIcon = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter a habit name');
      return;
    }
    widget.onAdd(name, _icons[_selectedIcon]);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create a habit',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk for 10 minutes',
                errorText: _error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < _icons.length; i++) _iconChoice(context, i),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _submit,
                  child: const Text('Add habit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconChoice(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final selected = index == _selectedIcon;
    return InkWell(
      onTap: () => setState(() => _selectedIcon = index),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? scheme.primary : scheme.surfaceContainerHighest,
          border: selected
              ? Border.all(color: scheme.onPrimary, width: 2)
              : null,
        ),
        child: Icon(
          _icons[index],
          size: 22,
          color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
