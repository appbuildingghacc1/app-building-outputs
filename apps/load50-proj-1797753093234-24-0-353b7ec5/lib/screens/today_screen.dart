import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../util/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

Future<void> _openAddSheet(BuildContext context, HabitStore store) async {
  HapticFeedback.selectionClick();
  final bool? added = await showAddHabitSheet(context, store);
  if (added == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit added')),
    );
  }
}

Future<void> _confirmRemove(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool? remove = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Remove habit?'),
        content: Text(
          '"${habit.name}" and its history will be deleted. This cannot be undone.',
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
            child: const Text('Remove'),
          ),
        ],
      );
    },
  );

  if (remove == true) {
    store.removeHabit(habit.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${habit.name}')),
      );
    }
  }
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final List<Habit> habits = store.habits;
    final int done = store.completedOn(today);
    final int total = habits.length;
    final double rate = total == 0 ? 0 : done / total;
    final int percent = (rate * 100).round();

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: const Text('Today'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Add habit',
                onPressed: () => _openAddSheet(context, store),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  friendlyDate(today),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  label: total == 0
                      ? 'No habits yet'
                      : '$done of $total habits done today',
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: <Widget>[
                        ProgressRing(
                          value: rate,
                          size: 104,
                          progressColor: scheme.onPrimaryContainer,
                          trackColor: scheme.onPrimaryContainer
                              .withValues(alpha: 0.18),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  '$percent%',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'done',
                                  style:
                                      theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                total == 0
                                    ? 'A fresh start'
                                    : done == total
                                        ? 'All done for today'
                                        : 'Keep the momentum',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                total == 0
                                    ? 'Add a habit to begin your checklist.'
                                    : '$done of $total habits checked',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      total == 0 ? 'Nothing yet' : '$done of $total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.check_circle_outline,
                    title: 'No habits yet',
                    message:
                        'Add your first habit to start a calm daily routine.',
                    action: FilledButton.icon(
                      onPressed: () => _openAddSheet(context, store),
                      icon: const Icon(Icons.add),
                      label: const Text('Add your first habit'),
                    ),
                  )
                else ...<Widget>[
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitTile(
                        habit: habit,
                        store: store,
                        day: today,
                        onRemove: () => _confirmRemove(context, store, habit),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openAddSheet(context, store),
                      icon: const Icon(Icons.add),
                      label: const Text('Add a habit'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
