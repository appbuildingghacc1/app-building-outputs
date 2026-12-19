import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '📚',
  '🏃',
  '🧘',
  '🌿',
  '✍️',
  '🎯',
  '🌙',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: _AddHabitSheet(store: store),
        ),
      );
    },
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = habitEmojis.first;
  bool _canSubmit = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.lightImpact();
    widget.store.addHabit(name: name, emoji: _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('New habit', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Give it a name and a symbol, then check it off each day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (String value) {
            setState(() {
              _canSubmit = value.trim().isNotEmpty;
            });
          },
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for 5 minutes',
          ),
        ),
        const SizedBox(height: 8),
        Text('Symbol', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final String emoji in habitEmojis)
              ChoiceChip(
                label: Text(
                  emoji,
                  style: const TextStyle(fontSize: 20),
                ),
                selected: _emoji == emoji,
                onSelected: (_) {
                  setState(() {
                    _emoji = emoji;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _canSubmit ? _submit : null,
          icon: const Icon(Icons.check),
          label: const Text('Add habit'),
        ),
      ],
    );
  }
}
