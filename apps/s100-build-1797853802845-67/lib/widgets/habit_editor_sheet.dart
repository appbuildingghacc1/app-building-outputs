import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '🚶',
  '📖',
  '🧘',
  '🏋️',
  '🌿',
  '☀️',
  '🎯',
  '🥗',
  '😴',
];

const List<int> habitColors = <int>[
  0xFF3B8074,
  0xFFB06A2D,
  0xFF5B6ABF,
  0xFF9B4F6E,
  0xFF4D7B33,
  0xFF8A5A2B,
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: HabitEditorSheet(store: store, habit: habit),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorValue;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? habitEmojis.first;
    _colorValue = widget.habit?.colorValue ?? habitColors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canSave => _nameController.text.trim().isNotEmpty;

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    } else {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _isEditing
                ? 'Update the name, icon, or color.'
                : 'Pick one small action you can repeat each day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _canSave ? _save() : null,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for five minutes',
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          Text('Icon', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in habitEmojis)
                ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 22)),
                  selected: _emoji == emoji,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _emoji = emoji);
                  },
                  tooltip: 'Choose icon',
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Color', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final colorValue in habitColors)
                _ColorChoice(
                  colorValue: colorValue,
                  selected: _colorValue == colorValue,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _colorValue = colorValue);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _canSave ? _save : null,
            child: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      selected: selected,
      button: true,
      label: 'Habit color',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? Icon(Icons.check_rounded, color: checkColor, size: 24)
              : null,
        ),
      ),
    );
  }
}
