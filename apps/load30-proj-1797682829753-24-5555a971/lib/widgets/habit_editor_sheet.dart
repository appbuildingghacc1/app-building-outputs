import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

const List<String> _emojiChoices = <String>[
  '🚶',
  '📖',
  '💧',
  '🧘',
  '🏋️',
  '🥗',
  '😴',
  '✍️',
  '🎧',
  '🌿',
  '🧹',
  '🎯',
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
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (BuildContext context, ScrollController scrollController) {
          return HabitEditorSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorIndex;
  String? _errorText;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first;
    _colorIndex = widget.habit?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorText = 'Give your habit a short name.';
      });
      return;
    }

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorIndex: _colorIndex,
      );
    } else {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorIndex: _colorIndex,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + keyboardInset),
      children: <Widget>[
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          _isEditing
              ? 'Adjust the name or symbol for this routine.'
              : 'Choose something small enough to do every day.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          autofocus: false,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onSubmitted: (_) => _save(),
          onChanged: (_) {
            if (_errorText != null) {
              setState(() {
                _errorText = null;
              });
            }
          },
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Morning walk',
            errorText: _errorText,
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Pick a symbol',
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _emojiChoices.map((String emoji) {
            final bool selected = emoji == _emoji;
            return ChoiceChip(
              label: Text(emoji, style: const TextStyle(fontSize: 20)),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                setState(() {
                  _emoji = emoji;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text(
          'Accent',
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List<Widget>.generate(4, (int index) {
            final tone = habitTone(scheme, index);
            final bool selected = index == _colorIndex;
            return Semantics(
              label: 'Accent ${index + 1}',
              selected: selected,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _colorIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tone.container,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.onSurface : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          color: tone.onContainer,
                          size: 22,
                        )
                      : null,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                _isEditing ? Icons.check_rounded : Icons.add_rounded,
              ),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
          ],
        ),
      ],
    );
  }
}
