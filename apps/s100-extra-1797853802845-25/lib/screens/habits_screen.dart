import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final List<Habit> habits = store.habits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Text(
          'Your routines',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap a habit to check it off for today.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.playlist_add_check_rounded,
            title: 'Nothing to track yet',
            message: 'Create your first habit and it will appear on your daily checklist.',
            actionLabel: 'Add habit',
            onAction: () => showAddHabitSheet(context, store),
          )
        else ...<Widget>[
          for (final Habit habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _HabitRow(
                habit: habit,
                today: today,
                store: store,
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
        ],
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.today,
    required this.store,
  });

  final Habit habit;
  final DateTime today;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final DateTime weekStart = DateTime(today.year, today.month, today.day - 6);
    final int weekCount = habit.completionsInRange(weekStart, today);

    return HabitTile(
      habit: habit,
      done: habit.isDoneOn(today),
      subtitle: '$weekCount this week · ${habit.completions.length} total',
      onToggle: () {
        HapticFeedback.selectionClick();
        store.toggle(habit.id, today);
      },
      trailing: PopupMenuButton<String>(
        tooltip: 'Habit options',
        onSelected: (String value) {
          if (value == 'delete') {
            _delete(context);
          }
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          const PopupMenuItem<String>(
            value: 'delete',
            child: Text('Delete habit'),
          ),
        ],
      ),
    );
  }

  void _delete(BuildContext context) {
    final int index = store.habits.indexOf(habit);
    store.remove(habit);
    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.insert(index, habit),
        ),
      ),
    );
  }
}
