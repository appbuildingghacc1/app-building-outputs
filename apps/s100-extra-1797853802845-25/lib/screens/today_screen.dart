import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/format.dart';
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
    final int done = store.doneOn(today);
    final double progress = store.progressOn(today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Text(
          formatLongDate(today),
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your daily checklist',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 16),
        _ProgressCard(done: done, total: total, progress: progress),
        const SizedBox(height: 20),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.checklist_rounded,
            title: 'No habits yet',
            message: 'Add one small habit to start your daily checklist.',
            actionLabel: 'Add habit',
            onAction: () => showAddHabitSheet(context, store),
          )
        else ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "Today's habits",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$done of $total done',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final Habit habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: HabitTile(
                habit: habit,
                done: habit.isDoneOn(today),
                onToggle: () {
                  HapticFeedback.selectionClick();
                  store.toggle(habit.id, today);
                },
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitColors habitColors = theme.extension<HabitColors>()!;
    final bool complete = total > 0 && done == total;
    final Color accent = complete ? habitColors.success : scheme.primary;
    final String headline = total == 0
        ? 'A fresh start'
        : complete
            ? 'All done today'
            : '$done of $total complete';

    return Semantics(
      label: 'Today progress',
      value: total == 0 ? 'No habits yet' : '$done of $total habits complete',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 78,
              height: 78,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: accent,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (complete) ...<Widget>[
                        Icon(Icons.check_circle_rounded,
                            size: 18, color: accent),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          headline,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _message(complete),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _message(bool complete) {
    if (total == 0) {
      return 'Your checklist will show up here.';
    }
    if (complete) {
      return 'Every habit checked. Enjoy the streak.';
    }
    if (progress <= 0) {
      return 'Pick one small win to get moving.';
    }
    if (progress < 0.5) {
      return 'Good start. One check at a time.';
    }
    return 'Almost there. Keep the streak alive.';
  }
}
