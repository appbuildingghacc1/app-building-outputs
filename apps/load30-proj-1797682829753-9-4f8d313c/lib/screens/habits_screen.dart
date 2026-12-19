import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;

        return Scaffold(
          appBar: AppBar(title: const Text('My habits')),
          body: habits.isEmpty
              ? _EmptyHabits(onAddHabit: onAddHabit)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    Text(
                      habits.length == 1
                          ? '1 habit in your routine'
                          : '${habits.length} habits in your routine',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitCard(habit: habit, store: store),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add),
                      label: const Text('New habit'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  void _delete(BuildContext context) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final bool done = habit.isDoneOn(today);
    final int streak = habit.streakFor(today);
    final int weekCount = habit.completionsInLast7(today);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              backgroundColor: scheme.secondaryContainer,
              child: Text(
                habit.emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(habit.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '$weekCount of 7 days this week',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _StatusItem(
                        icon: done
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        label: done ? 'Done today' : 'Not done yet',
                        color: done ? scheme.tertiary : scheme.outline,
                      ),
                      if (streak > 0)
                        _StatusItem(
                          icon: Icons.local_fire_department,
                          label: streak == 1
                              ? '1 day streak'
                              : '$streak day streak',
                          color: scheme.primary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete ${habit.name}',
              onPressed: () => _delete(context),
              icon: Icon(Icons.delete_outline, color: scheme.error),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  const _StatusItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.spa_outlined,
                size: 48,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No habits yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Small steps add up. Add a habit to begin.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add),
              label: const Text('Create a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
