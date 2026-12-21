import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _addHabit(BuildContext context) {
    showHabitEditor(context, store);
  }

  void _toggle(BuildContext context, Habit habit) {
    HapticFeedback.selectionClick();
    store.toggleToday(habit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final done = store.doneToday;
        final total = habits.length;

        final content = <Widget>[
          Text(
            formatLongDate(today),
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _TodaySummary(
            done: done,
            total: total,
            progress: store.todayProgress,
          ),
          const SizedBox(height: 24),
        ];

        if (habits.isEmpty) {
          content.add(
            EmptyState(
              icon: Icons.checklist_rounded,
              title: 'A calm start',
              message:
                  'Add one small habit and it will show up here as a daily check.',
              actionLabel: 'Create your first habit',
              onAction: () => _addHabit(context),
            ),
          );
        } else {
          content.add(
            Text(
              'Daily checklist',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          );
          content.add(const SizedBox(height: 12));
          for (var i = 0; i < habits.length; i++) {
            if (i > 0) {
              content.add(const SizedBox(height: 12));
            }
            final habit = habits[i];
            content.add(
              HabitTile(
                habit: habit,
                done: habit.isDoneOn(today),
                streak: store.currentStreak(habit),
                onToggle: () => _toggle(context, habit),
              ),
            );
          }
          content.add(const SizedBox(height: 24));
          content.add(
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _addHabit(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          );
        }

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Today'),
              actions: <Widget>[
                IconButton(
                  onPressed: () => _addHabit(context),
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(content),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;

    final String message;
    if (total == 0) {
      message = 'Add a habit to begin.';
    } else if (done == total) {
      message = 'All done. Nicely paced.';
    } else if (done == 0) {
      message = 'One small step at a time.';
    } else {
      message = '${total - done} to go. Keep it gentle.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        total == 0 ? 'No habits yet' : '$done of $total done',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProgressRing(value: progress, size: 72),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: palette.success,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
