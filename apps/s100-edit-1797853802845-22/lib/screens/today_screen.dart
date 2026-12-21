import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final List<Habit> habits = store.habits;
    final int total = habits.length;
    final int done = store.doneCount(today);
    final int perfectStreak = store.perfectDayStreak(now: today);

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                formatLongDate(today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodayProgressCard(
                total: total,
                done: done,
                perfectStreak: perfectStreak,
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    total == 0 ? 'No habits' : '$done of $total done',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (total == 0)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A fresh start',
                  message:
                      'Add a small habit you can repeat each day. It will show up here as a daily check.',
                  actionLabel: 'Add your first habit',
                  onAction: () => showAddHabitSheet(context, store),
                )
              else ...<Widget>[
                for (final Habit habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(
                      habit: habit,
                      done: store.isDone(habit, today),
                      streak: store.currentStreak(habit, now: today),
                      onToggle: () {
                        HapticFeedback.selectionClick();
                        store.toggle(habit, today);
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap a habit to check it off.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.total,
    required this.done,
    required this.perfectStreak,
  });

  final int total;
  final int done;
  final int perfectStreak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double progress = total == 0 ? 0 : done / total;

    final String headline;
    if (total == 0) {
      headline = 'No habits yet';
    } else {
      headline = '$done of $total done';
    }

    String message;
    if (total == 0) {
      message = 'Add your first habit to begin.';
    } else if (done == total) {
      message = 'All done. Enjoy the rest of your day.';
    } else if (perfectStreak > 0) {
      final String days = perfectStreak == 1 ? 'day' : 'days';
      message = '🔥 $perfectStreak perfect $days in a row. Keep going.';
    } else {
      final int left = total - done;
      message = left == 1
          ? '1 habit left today.'
          : '$left habits left today. Take them one at a time.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Today's progress",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  headline,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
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
          Semantics(
            label: '${(progress * 100).round()} percent complete',
            child: SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (BuildContext context, double value, _) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        );
                      },
                    ),
                  ),
                  ExcludeSemantics(
                    child: Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
