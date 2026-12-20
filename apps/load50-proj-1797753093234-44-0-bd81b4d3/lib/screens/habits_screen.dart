import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  HabitPeriod? _filter;

  void _openNewHabit() {
    final habits = widget.store.habits;
    if (_filter != null && !habits.any((habit) => habit.period == _filter)) {
      setState(() => _filter = null);
    }
    showHabitEditorSheet(context, widget.store);
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check-in history from your checklist.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final removal = widget.store.deleteHabit(habit.id);
    if (removal == null || !mounted) return;

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.store.restoreHabit(removal),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = widget.store.habits;
        final filtered = _filter == null
            ? habits
            : habits.where((habit) => habit.period == _filter).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Habits'),
            actions: <Widget>[
              if (habits.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: AppBarAddButton(
                    key: const ValueKey('habits-new-habit-button'),
                    onPressed: _openNewHabit,
                  ),
                ),
            ],
          ),
          body: habits.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  children: <Widget>[
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No habits yet',
                      message:
                          'Add a small routine you want to repeat. It will show up on your daily checklist.',
                      action: FilledButton.icon(
                        key: const ValueKey('empty-habits-create-button'),
                        onPressed: _openNewHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create a habit'),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 32),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'A routine that fits your day',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Tap a habit to edit it. Use the menu for more options.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: <Widget>[
                          for (final period in <HabitPeriod?>[
                            null,
                            ...HabitPeriod.values,
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _PeriodFilterChip(
                                period: period,
                                selected: _filter == period,
                                onSelected: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _filter = period);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: scheme.outlineVariant.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: <Widget>[
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 34,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No ${_filter!.label.toLowerCase()} habits yet',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Try another time of day or show all of your habits.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: () => setState(() => _filter = null),
                                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                                  label: const Text('Show all habits'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: <Widget>[
                            for (var index = 0; index < filtered.length; index++)
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == filtered.length - 1 ? 0 : 12,
                                ),
                                child: _HabitCard(
                                  habit: filtered[index],
                                  streak: widget.store.currentStreak(filtered[index]),
                                  onEdit: () => showHabitEditorSheet(
                                    context,
                                    widget.store,
                                    habit: filtered[index],
                                  ),
                                  onDelete: () => _confirmDelete(filtered[index]),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _PeriodFilterChip extends StatelessWidget {
  const _PeriodFilterChip({
    required this.period,
    required this.selected,
    required this.onSelected,
  });

  final HabitPeriod? period;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final icon = selected
        ? Icons.check_circle_rounded
        : (period?.icon ?? Icons.grid_view_rounded);
    final label = period?.label ?? 'All';

    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerLow,
      side: BorderSide(
        color: selected
            ? Colors.transparent
            : scheme.outlineVariant.withValues(alpha: 0.7),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (_) => onSelected(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(18);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(habit.icon, size: 24, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Icon(
                          habit.period.icon,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${habit.period.label} · ${streakLabel(streak)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Options for ${habit.name}',
                padding: EdgeInsets.zero,
                icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                onSelected: (action) {
                  switch (action) {
                    case _HabitAction.edit:
                      onEdit();
                      break;
                    case _HabitAction.delete:
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<_HabitAction>>[
                  const PopupMenuItem<_HabitAction>(
                    value: _HabitAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 20),
                        const SizedBox(width: 12),
                        const Flexible(child: Text('Edit habit')),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded, size: 20, color: scheme.error),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            'Delete habit',
                            style: TextStyle(color: scheme.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
