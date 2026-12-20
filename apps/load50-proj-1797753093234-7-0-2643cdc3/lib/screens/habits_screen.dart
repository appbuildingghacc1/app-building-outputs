import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Habits'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Your habits',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (habits.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 12),
                      Tooltip(
                        message: 'New habit',
                        child: FilledButton.icon(
                          onPressed: () => showHabitEditor(context, store),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Add'),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Shape a routine that fits your day.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'No habits yet',
                    message:
                        'Start with one small action you can repeat each day. You can add more anytime.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitEditor(context, store),
                  )
                else ...<Widget>[
                  Text(
                    habits.length == 1
                        ? '1 habit in your routine'
                        : '${habits.length} habits in your routine',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _HabitRow(
                        key: ValueKey<String>('manage-${habit.id}'),
                        habit: habit,
                        weekCount: _weekCount(store, habit),
                        doneToday: store.isDone(habit.id),
                        streak: store.habitStreak(habit.id),
                        onEdit: () => showHabitEditor(
                          context,
                          store,
                          habit: habit,
                        ),
                        onDelete: () => _deleteHabit(context, habit),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  int _weekCount(HabitStore store, Habit habit) {
    final DateTime today = store.today;
    int count = 0;
    for (int offset = 0; offset < 7; offset++) {
      if (store.isDone(habit.id, shiftCalendarDays(today, -offset))) {
        count += 1;
      }
    }
    return count;
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index =
        store.habits.indexWhere((Habit item) => item.id == habit.id);
    final Habit? removed = store.removeHabit(habit.id);
    if (index < 0 || removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.restoreHabit(removed, index);
          },
        ),
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    super.key,
    required this.habit,
    required this.weekCount,
    required this.doneToday,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int weekCount;
  final bool doneToday;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = habitAccent(habit.paletteIndex);
    final Color iconColor =
        habitIconColor(habit.paletteIndex, theme.brightness);

    final String subtitle;
    if (weekCount == 0) {
      subtitle = 'No check-ins yet this week';
    } else if (doneToday) {
      subtitle = 'Checked in today. $weekCount of 7 this week.';
    } else if (streak > 0) {
      subtitle = '$streak day streak. $weekCount of 7 this week.';
    } else {
      subtitle = '$weekCount of 7 this week.';
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    habitIcon(habit.iconIndex),
                    color: iconColor,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'Options for ${habit.name}',
                  icon: const Icon(Icons.more_vert_rounded),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onSelected: (_HabitAction action) {
                    switch (action) {
                      case _HabitAction.edit:
                        onEdit();
                        break;
                      case _HabitAction.delete:
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<_HabitAction>>[
                      const PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.delete,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: TextStyle(color: scheme.error),
                            ),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
