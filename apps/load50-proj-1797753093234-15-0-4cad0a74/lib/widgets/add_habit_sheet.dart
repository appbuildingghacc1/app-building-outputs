import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../models.dart';

const List<String> _emojiChoices = [
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🛏️',
  '🥗',
  '✍️',
  '🎧',
];

const List<String> _emojiLabels = [
  'Water drop',
  'Open book',
  'Walking person',
  'Meditating person',
  'Bed',
  'Salad bowl',
  'Writing hand',
  'Headphones',
];

const List<int> _colorChoices = [
  0xFF2F7D62,
  0xFF2563EB,
  0xFFB45309,
  0xFF7C3AED,
  0xFFBE185D,
];

const List<String> _colorLabels = [
  'Forest green',
  'Blue',
  'Amber',
  'Violet',
  'Rose',
];

Future<Habit?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<Habit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const AddHabitSheet(),
  );
}

Future<void> addHabitFlow(BuildContext context) async {
  final habit = await showAddHabitSheet(context);
  if (habit == null || !context.mounted) return;
  final store = HabitScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Added "${habit.name}" to your checklist.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.deleteHabit(habit.id),
        ),
      ),
    );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojiChoices.first;
  int _color = _colorChoices.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final store = HabitScope.read(context);
    final habit = store.addHabit(
      name: _controller.text,
      emoji: _emoji,
      colorValue: _color,
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(habit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('New habit', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'Choose a small action to repeat each day.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Stretch for 5 minutes',
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Give your habit a name.';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    Text('Pick an icon', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _emojiChoices.length; i++)
                          ChoiceChip(
                            label: Text(
                              _emojiChoices[i],
                              style: const TextStyle(fontSize: 22),
                            ),
                            tooltip: _emojiLabels[i],
                            selected: _emoji == _emojiChoices[i],
                            showCheckmark: true,
                            side: BorderSide(
                              color: _emoji == _emojiChoices[i]
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: _emoji == _emojiChoices[i] ? 1.5 : 1,
                            ),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _emoji = _emojiChoices[i]);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Pick a color', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (var i = 0; i < _colorChoices.length; i++)
                          _ColorDot(
                            colorValue: _colorChoices[i],
                            label: _colorLabels[i],
                            selected: _color == _colorChoices[i],
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _color = _colorChoices[i]);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.colorValue,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color(colorValue),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                : null,
          ),
        ),
      ),
    );
  }
}
