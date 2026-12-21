import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/emoji.dart';

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          snap: true,
          snapSizes: const <double>[0.68, 0.94],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );

  if (draft == null) {
    return;
  }

  if (habit == null) {
    store.addHabit(name: draft.name, emoji: draft.emoji);
  } else {
    store.updateHabit(habit, name: draft.name, emoji: draft.emoji);
  }
  HapticFeedback.lightImpact();
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.habit,
  });

  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '📖',
    '🚶',
    '🧘',
    '🏋️',
    '🥗',
    '😴',
    '✍️',
    '🎯',
    '🌱',
    '☀️',
    '🧹',
  ];

  late final TextEditingController _nameController;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _nameController.addListener(_handleTextChanged);
    _emoji = widget.habit?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _canSave => _nameController.text.trim().isNotEmpty;

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(HabitDraft(name: name, emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEditing = widget.habit != null;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      children: <Widget>[
        Text(
          isEditing ? 'Edit habit' : 'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pick a small action you can repeat every day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink a glass of water',
            counterText: '',
          ),
          onSubmitted: (_) {
            if (_canSave) {
              _save();
            }
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Choose an icon',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final emoji in _emojis)
              _EmojiChoice(
                emoji: emoji,
                selected: emoji == _emoji,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _emoji = emoji);
                },
              ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                child: Text(isEditing ? 'Save' : 'Add habit'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Icon $emoji',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              emoji,
              style: emojiTextStyle(),
            ),
          ),
        ),
      ),
    );
  }
}
