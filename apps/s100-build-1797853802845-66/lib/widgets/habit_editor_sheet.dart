import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class HabitDraft {
  const HabitDraft({required this.title, required this.icon});

  final String title;
  final IconData icon;
}

Future<bool> showHabitEditorSheet(
  BuildContext context,
  HabitStore store,
) async {
  final draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (context) => const _HabitEditorSheet(),
  );

  if (draft == null) return false;
  store.addHabit(draft.title, draft.icon);
  return true;
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet();

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  final TextEditingController _controller = TextEditingController();
  IconData _selectedIcon = _iconChoices.first.icon;
  bool _canSubmit = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(
      HabitDraft(title: title, icon: _selectedIcon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + keyboardInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Small enough to repeat.',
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
              onChanged: (value) {
                setState(() => _canSubmit = value.trim().isNotEmpty);
              },
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'Evening stretch',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick an icon',
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final choice in _iconChoices)
                  _IconChoiceButton(
                    choice: choice,
                    selected: choice.icon == _selectedIcon,
                    onSelected: () {
                      setState(() => _selectedIcon = choice.icon);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _canSubmit ? _submit : null,
                child: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconChoiceButton extends StatelessWidget {
  const _IconChoiceButton({
    required this.choice,
    required this.selected,
    required this.onSelected,
  });

  final _IconChoice choice;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: choice.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: choice.label,
        excludeSemantics: true,
        child: Material(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onSelected,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                choice.icon,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconChoice {
  const _IconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<_IconChoice> _iconChoices = <_IconChoice>[
  _IconChoice(Icons.self_improvement_rounded, 'Breathe'),
  _IconChoice(Icons.directions_walk_rounded, 'Walk'),
  _IconChoice(Icons.water_drop_rounded, 'Water'),
  _IconChoice(Icons.auto_stories_rounded, 'Read'),
  _IconChoice(Icons.fitness_center_rounded, 'Move'),
  _IconChoice(Icons.bedtime_rounded, 'Sleep'),
  _IconChoice(Icons.spa_rounded, 'Rest'),
  _IconChoice(Icons.edit_note_rounded, 'Write'),
];
