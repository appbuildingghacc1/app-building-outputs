import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime today = store.today;
        final List<Habit> habits = store.habits;
        final int total = habits.length;
        final int done = store.todayDone;
        final double progress = store.todayProgress;
        final int streak = store.currentStreak;
        final String dateLabel =
            '${_weekdayNames[today.weekday - 1]}, ${_monthNames[today.month - 1]} ${today.day}';

        final int remaining = total - done;
        final String progressMessage;
        if (total == 0) {
          progressMessage = 'Add a habit to begin.';
        } else if (done == total) {
          progressMessage = 'Every habit done. Lovely work.';
        } else if (done == 0) {
          progressMessage = 'Pick an easy win to start.';
        } else if (remaining == 1) {
          progressMessage = 'One habit left. Finish strong.';
        } else {
          progressMessage = '$remaining left. Keep going.';
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Load 7-0'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                Text(
                  dateLabel.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Make today count.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                _ProgressCard(
                  done: done,
                  total: total,
                  progress: progress,
                  streak: streak,
                  message: progressMessage,
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (total > 0) ...<Widget>[
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: () => showHabitEditor(context, store),
                        icon: const Icon(Icons.add_rounded, size: 19),
                        label: const Text('Add'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                if (total == 0)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Your checklist is empty',
                    message:
                        'Create one small habit and it will show up here every day.',
                    actionLabel: 'Add a habit',
                    onAction: () => showHabitEditor(context, store),
                  )
                else
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: HabitTile(
                        key: ValueKey<String>(habit.id),
                        habit: habit,
                        completed: store.isDone(habit.id),
                        streak: store.habitStreak(habit.id),
                        onToggle: () {
                          final bool nowDone = store.toggleHabit(habit.id);
                          if (nowDone &&
                              store.totalHabits > 0 &&
                              store.todayDone == store.totalHabits) {
                            HapticFeedback.mediumImpact();
                          }
                        },
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.streak,
    required this.message,
  });

  final int done;
  final int total;
  final double progress;
  final int streak;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String streakLabel = total == 0
        ? 'No habits yet'
        : streak > 0
            ? '$streak day streak'
            : 'Start a streak';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(value: progress, size: 84, strokeWidth: 8),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  total == 0 ? 'No habits yet' : '$done of $total complete',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    streakLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
