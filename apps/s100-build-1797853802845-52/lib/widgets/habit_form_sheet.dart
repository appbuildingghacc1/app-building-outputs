import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

typedef RemovedHabit = ({Habit habit, int index});

Future<Habit?> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<Habit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.48),
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.62,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const <double>[0.62, 0.92],
          builder: (BuildContext context, ScrollController scrollController) {
            return _SheetSurface(
              child: HabitFormSheet(
                  store: store, scrollController: scrollController),
            );
          },
        ),
      );
    },
  );
}

Future<RemovedHabit?> showEditHabitSheet(
  BuildContext context,
  HabitStore store,
  Habit habit,
) {
  return showModalBottomSheet<RemovedHabit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.48),
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.62,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const <double>[0.62, 0.92],
          builder: (BuildContext context, ScrollController scrollController) {
            return _SheetSurface(
              child: HabitFormSheet(
                store: store,
                existing: habit,
                scrollController: scrollController,
              ),
            );
          },
        ),
      );
    },
  );
}

Future<void> openAddHabitSheet(BuildContext context, HabitStore store) async {
  HapticFeedback.selectionClick();
  final Habit? habit = await showAddHabitSheet(context, store);
  if (habit == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('${habit.title} added to your daily checklist.')),
    );
}

Future<void> openEditHabitSheet(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  HapticFeedback.selectionClick();
  final RemovedHabit? removed = await showEditHabitSheet(context, store, habit);
  if (removed == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('${removed.habit.title} removed.'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removed.habit, removed.index),
        ),
      ),
    );
}

class _SheetSurface extends StatelessWidget {
  const _SheetSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: child,
    );
  }
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.existing,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? existing;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late int _iconIndex;
  late int _accentIndex;
  late HabitPeriod _period;
  bool _showTitleError = false;

  @override
  void initState() {
    super.initState();
    final Habit? existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');

    final int foundIcon = existing == null
        ? 0
        : habitIcons.indexWhere(
            (HabitIconOption option) => option.icon == existing.icon);
    _iconIndex = foundIcon < 0 ? 0 : foundIcon;

    final int foundAccent = existing == null
        ? 0
        : habitAccents.indexWhere(
            (HabitAccentOption option) =>
                option.color.toARGB32() == existing.accent.toARGB32(),
          );
    _accentIndex = foundAccent < 0 ? 0 : foundAccent;

    _period = existing?.period ?? _periodForHour(DateTime.now().hour);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  HabitPeriod _periodForHour(int hour) {
    if (hour < 12) return HabitPeriod.morning;
    if (hour < 17) return HabitPeriod.afternoon;
    return HabitPeriod.evening;
  }

  void _save() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      HapticFeedback.lightImpact();
      setState(() => _showTitleError = true);
      return;
    }

    HapticFeedback.lightImpact();
    final HabitIconOption icon = habitIcons[_iconIndex];
    final HabitAccentOption accent = habitAccents[_accentIndex];
    final Habit? existing = widget.existing;

    if (existing == null) {
      final Habit habit = widget.store.addHabit(
        title: title,
        note: _noteController.text,
        icon: icon.icon,
        accent: accent.color,
        period: _period,
      );
      Navigator.of(context).pop(habit);
    } else {
      widget.store.updateHabit(
        id: existing.id,
        title: title,
        note: _noteController.text,
        icon: icon.icon,
        accent: accent.color,
        period: _period,
      );
      Navigator.of(context).pop();
    }
  }

  void _delete() {
    final Habit? existing = widget.existing;
    if (existing == null) return;
    HapticFeedback.mediumImpact();
    final RemovedHabit? removed = widget.store.removeHabit(existing.id);
    Navigator.of(context).pop(removed);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isEditing = widget.existing != null;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  isEditing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(
            isEditing
                ? 'Adjust the details or remove it from your routine.'
                : 'Small and specific is easier to repeat.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for two minutes',
              errorText:
                  _showTitleError ? 'Give your habit a short name.' : null,
              counterText: '',
            ),
            onChanged: (String value) {
              if (_showTitleError && value.trim().isNotEmpty) {
                setState(() => _showTitleError = false);
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 90,
            minLines: 1,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Gentle reminder (optional)',
              hintText: 'Why it helps or when to do it',
              counterText: '',
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          _FieldLabel(
            label: 'Choose an icon',
            trailing: habitIcons[_iconIndex].label,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int index = 0; index < habitIcons.length; index++)
                _IconChoice(
                  option: habitIcons[index],
                  selected: _iconIndex == index,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _iconIndex = index);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          _FieldLabel(
            label: 'Pick a color',
            trailing: habitAccents[_accentIndex].name,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              for (int index = 0; index < habitAccents.length; index++)
                _AccentChoice(
                  option: habitAccents[index],
                  selected: _accentIndex == index,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _accentIndex = index);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          _FieldLabel(label: 'When will you do it?', trailing: _period.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final HabitPeriod period in HabitPeriod.values)
                ChoiceChip(
                  label: Text(period.label),
                  avatar: Icon(
                    period.icon,
                    size: 18,
                    color: _period == period
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  selected: _period == period,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _period = period);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: Icon(isEditing ? Icons.check_rounded : Icons.add_rounded),
              label: Text(isEditing ? 'Save changes' : 'Add habit'),
            ),
          ),
          if (isEditing) ...<Widget>[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.45)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.5),
                width: selected ? 2 : 1,
              ),
            ),
            child: Icon(
              option.icon,
              size: 22,
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitAccentOption option;
  final bool selected;
  final VoidCallback onTap;

  Color _checkColor(Color color) {
    return ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : const Color(0xFF1F1300);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.name} color',
      child: Tooltip(
        message: option.name,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: option.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: selected
                      ? <BoxShadow>[
                          BoxShadow(
                            color: option.color.withValues(alpha: 0.4),
                            spreadRadius: 3,
                          ),
                        ]
                      : null,
                ),
                child: selected
                    ? Icon(Icons.check_rounded,
                        size: 20, color: _checkColor(option.color))
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
