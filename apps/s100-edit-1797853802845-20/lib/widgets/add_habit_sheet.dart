import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.air_rounded, 'Breathing'),
  HabitIconOption(Icons.self_improvement_rounded, 'Stretch or meditate'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.cleaning_services_rounded, 'Tidy up'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.local_drink_rounded, 'Drink water'),
  HabitIconOption(Icons.bedtime_rounded, 'Wind down'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
];

const List<int> habitMinuteOptions = <int>[2, 5, 8, 10, 15, 20];

Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.6,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const <double>[0.86, 0.94],
        builder: (context, scrollController) {
          return HabitSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitSheet extends StatefulWidget {
  const HabitSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<HabitSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late IconData _selectedIcon;
  late int _selectedMinutes;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _selectedIcon = habit?.icon ?? habitIconOptions.first.icon;
    _selectedMinutes = habit?.minutes ?? 5;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final title = _titleController.text.trim();
    final habit = widget.habit;
    if (habit == null) {
      widget.store.addHabit(
        title: title,
        icon: _selectedIcon,
        minutes: _selectedMinutes,
      );
    } else {
      widget.store.updateHabit(
        habit.id,
        title: title,
        icon: _selectedIcon,
        minutes: _selectedMinutes,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            controller: widget.scrollController,
            padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _isEditing
                    ? 'Adjust the name, symbol, or time for this daily habit.'
                    : 'Choose one small action that helps you feel a little calmer.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'Step outside',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return 'Add a short name for this habit.';
                  }
                  if (text.length > 40) {
                    return 'Keep it to 40 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Choose a symbol',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final option in habitIconOptions)
                    IconButton(
                      tooltip: option.label,
                      isSelected: _selectedIcon == option.icon,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedIcon = option.icon);
                      },
                      icon: Icon(option.icon),
                      selectedIcon: Icon(option.icon),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                        iconSize: 24,
                        backgroundColor: _selectedIcon == option.icon
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                        foregroundColor: _selectedIcon == option.icon
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                        side: BorderSide(
                          color: _selectedIcon == option.icon
                              ? scheme.primary
                              : scheme.outlineVariant,
                          width: _selectedIcon == option.icon ? 2 : 1,
                        ),
                        shape: const CircleBorder(),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Time for this habit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in habitMinuteOptions)
                    ChoiceChip(
                      label: Text('$minutes min'),
                      selected: _selectedMinutes == minutes,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedMinutes = minutes);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(
                  _isEditing ? 'Save changes' : 'Add to my checklist',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
