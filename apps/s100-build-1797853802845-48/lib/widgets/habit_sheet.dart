import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> habitEmojiOptions = <String>[
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🌙',
  '🥗',
  '✍️',
  '☀️',
  '🎯',
  '💤',
  '🚶',
  '🎨',
];

Future<void> showHabitSheet(BuildContext context, {Habit? habit}) async {
  HapticFeedback.selectionClick();
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext sheetContext) => HabitSheet(habit: habit),
  );
  if (draft == null || !context.mounted) {
    return;
  }

  final HabitStore store = HabitScope.read(context);
  if (habit == null) {
    store.addHabit(draft.title, draft.emoji);
  } else {
    store.updateHabit(habit.id, title: draft.title, emoji: draft.emoji);
  }
  HapticFeedback.mediumImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(habit == null ? 'Habit added' : 'Habit updated'),
      ),
    );
}

class HabitSheet extends StatefulWidget {
  const HabitSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<HabitSheet> {
  late final TextEditingController _titleController =
      TextEditingController(text: widget.habit?.title ?? '');
  late String _selectedEmoji =
      widget.habit?.emoji ?? habitEmojiOptions.first;

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave) {
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(
        title: _titleController.text.trim(),
        emoji: _selectedEmoji,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isEditing = widget.habit != null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Small, specific actions are the easiest to keep.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _titleController,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 42,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 5 minutes',
                  counterText: '',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Pick an icon',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String emoji in habitEmojiOptions)
                    _EmojiChoice(
                      emoji: emoji,
                      selected: emoji == _selectedEmoji,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedEmoji = emoji);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSave ? _save : null,
                  child: Text(isEditing ? 'Save changes' : 'Add habit'),
                ),
              ),
            ],
          ),
        ),
      ),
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Choose icon $emoji',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}
