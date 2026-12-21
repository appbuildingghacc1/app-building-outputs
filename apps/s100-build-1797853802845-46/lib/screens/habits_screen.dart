import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Habits'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'Small steps, repeated daily. Add, review or remove habits here.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (store.isEmpty)
                EmptyState(
                  icon: Icons.playlist_add_check_rounded,
                  title: 'No habits yet',
                  message:
                      'Start with one small habit you can keep up with every day.',
                  actionLabel: 'Create a habit',
                  onAction: () => showAddHabitSheet(context),
                )
              else ...<Widget>[
                for (final habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitRow(habit: habit),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => showAddHabitSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New habit'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.streak;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: habit.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${streak == 1 ? '1 day' : '$streak days'} streak · '
                    '${habit.totalCompletions} check-ins',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _deleteHabit(context, store, habit),
              tooltip: 'Delete ${habit.name}',
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteHabit(BuildContext context, HabitStore store, Habit habit) {
    final index = store.habits.indexWhere((item) => item.id == habit.id);
    store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }
}
