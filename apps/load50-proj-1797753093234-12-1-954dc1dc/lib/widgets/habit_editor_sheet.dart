import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'emoji_bubble.dart';

/// Opens the add/edit sheet as a single modal bottom sheet with a drag handle.
Future<void> showHabitEditorSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final Habit? existing = habit;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return HabitEditorSheet(
        initialHabit: existing,
        onSubmit: (String name, String emoji, int colorValue) {
          final String trimmed = name.trim();
          if (existing != null) {
            store.updateHabit(
              existing.id,
              name: trimmed,
              emoji: emoji,
              colorValue: colorValue,
            );
          } else {
            store.addHabit(name: trimmed, emoji: emoji, colorValue: colorValue);
          }
          Navigator.of(sheetContext).pop();
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  existing != null
                      ? 'Habit updated'
                      : '$trimmed added to your checklist',
                ),
              ),
            );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    this.initialHabit,
    required this.onSubmit,
  });

  final Habit? initialHabit;
  final void Function(String name, String emoji, int colorValue) onSubmit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _controller;
  late String _emoji;
  late int _colorValue;
  String? _error;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    final Habit? initial = widget.initialHabit;
    _controller = TextEditingController(text: initial?.name ?? '');
    _emoji = initial?.emoji ?? habitEmojis.first.emoji;
    _colorValue = initial?.colorValue ?? habitAccents.first.color;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a short name');
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onSubmit(name, _emoji, _colorValue);
  }

  void _selectEmoji(String emoji) {
    if (emoji == _emoji) return;
    HapticFeedback.selectionClick();
    setState(() {
      _emoji = emoji;
      _error = null;
    });
  }

  void _selectColor(int value) {
    if (value == _colorValue) return;
    HapticFeedback.selectionClick();
    setState(() {
      _colorValue = value;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _isEditing
                  ? 'Update the name, icon or accent color.'
                  : 'Pick a small action you can repeat every day. It joins your daily checklist.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 32,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
                errorText: _error,
                counterText: '',
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitEmoji option in habitEmojis)
                  _EmojiChoice(
                    option: option,
                    selected: option.emoji == _emoji,
                    onSelected: () => _selectEmoji(option.emoji),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Accent color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitAccent accent in habitAccents)
                  _AccentChoice(
                    accent: accent,
                    selected: accent.color == _colorValue,
                    onSelected: () => _selectColor(accent.color),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(_isEditing ? 'Save' : 'Add habit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final HabitEmoji option;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: ChoiceChip(
          label: Text(
            option.emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 22),
          ),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onSelected(),
          selectedColor: scheme.primaryContainer,
          backgroundColor: scheme.surfaceContainerHighest,
          side: selected
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onSelected,
  });

  final HabitAccent accent;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final Color color = Color(accent.color);
    final Color onColor = onHabitAccent(color);
    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.label} accent color',
      child: Tooltip(
        message: accent.label,
        excludeFromSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onSelected,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? color.withValues(alpha: 0.22)
                    : Colors.transparent,
                border: Border.all(
                  color: selected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, size: 20, color: onColor)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
