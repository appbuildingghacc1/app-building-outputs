import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_helpers.dart';
import '../widgets/habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  String _message(double progress, bool hasHabits) {
    if (!hasHabits) {
      return 'Add a habit to start your daily checklist.';
    }
    if (progress <= 0) {
      return 'A fresh start. Tick one small win to begin.';
    }
    if (progress < 0.5) {
      return 'Good start. Keep the momentum gentle.';
    }
    if (progress < 1) {
      return 'You are past halfway. One step at a time.';
    }
    return 'All done for today. Take a moment to enjoy it.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final DateTime today = store.today;
    final List<Habit> habits = store.habits;
    final int done = store.doneCount(today);
    final int total = habits.length;
    final double progress = store.completionRate(today);
    final int remaining = total - done;
    final String progressLabel =
        total == 0 ? '0 / 0' : '$done / $total';

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              icon: const Icon(Icons.add_rounded),
              onPressed: () => showHabitSheet(context),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Daily check-in',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        friendlyDate(today),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          ProgressRing(
                            value: progress,
                            label: progressLabel,
                            size: 72,
                            strokeWidth: 8,
                            color: scheme.onPrimaryContainer,
                            trackColor: scheme.onPrimaryContainer
                                .withValues(alpha: 0.16),
                            labelStyle: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _message(progress, total > 0),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          color: scheme.onPrimaryContainer,
                          backgroundColor:
                              scheme.onPrimaryContainer.withValues(alpha: 0.16),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      total == 0
                          ? 'No habits yet'
                          : remaining == 0
                              ? 'All done'
                              : '$remaining left',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                _EmptyChecklist(onAdd: () => showHabitSheet(context))
              else ...<Widget>[
                for (int i = 0; i < habits.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 12),
                  HabitTile(
                    habit: habits[i],
                    done: store.isDone(habits[i].id, today),
                    streak: store.currentStreak(habits[i]),
                    onToggle: () => store.toggle(habits[i].id, today),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitSheet(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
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

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 36,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your checklist is empty',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add one small habit you can repeat each day.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
