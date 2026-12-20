import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final habits = store.habits;
    final total = habits.length;
    final done = store.completedOn(today);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            pinned: true,
            title: appBarTitle('Today'),
            actions: <Widget>[
              if (total > 0)
                IconButton(
                  tooltip: 'New habit',
                  onPressed: onAddHabit,
                  icon: const Icon(Icons.add_rounded),
                ),
              const SizedBox(width: 4),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                  child: Text(
                    formatFullDate(today),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (habits.isNotEmpty) ...<Widget>[
                  _ProgressCard(done: done, total: total),
                  const SizedBox(height: 24),
                ],
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'Your checklist is waiting',
                    message: 'Add the first habit you want to repeat each day. '
                        'Keep it small enough to finish on your busiest day.',
                    actionLabel: 'Create your first habit',
                    onAction: onAddHabit,
                  )
                else ...<Widget>[
                  SectionHeader(
                    title: 'Daily checklist',
                    trailing: '$done of $total done',
                  ),
                  const SizedBox(height: 12),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HabitCheckTile(
                        key: ValueKey<String>('habit-tile-${habit.id}'),
                        habit: habit,
                        done: store.isDone(habit.id, today),
                        streak: store.currentStreak(habit.id),
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggle(habit.id, today);
                        },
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final rate = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;
    final remaining = total - done;

    final String headline;
    final String support;
    if (total == 0) {
      headline = 'A fresh start';
      support = 'Add a habit and it will show up on your daily checklist.';
    } else if (complete) {
      headline = 'All done for today';
      support = 'Every habit is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      headline = 'A fresh start';
      support =
          '${pluralHabits(total)} on today\'s list. Check off the first one.';
    } else if (rate < 0.5) {
      headline = 'Nice start';
      support = '${pluralHabits(remaining)} left on today\'s list.';
    } else {
      headline = 'Almost there';
      support = '${pluralHabits(remaining)} left on today\'s list.';
    }

    final onCard = complete ? semantic.onSuccessContainer : scheme.onSurface;
    final supporting = complete
        ? semantic.onSuccessContainer.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$headline. '
          '${total == 0 ? 'No habits on today\'s checklist.' : '$done of $total habits complete.'} '
          '$support',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: complete
              ? semantic.successContainer
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: <Widget>[
            ProgressRing(
              value: rate,
              size: 104,
              strokeWidth: 11,
              color: complete ? semantic.success : scheme.primary,
              trackColor: complete
                  ? semantic.success.withValues(alpha: 0.20)
                  : scheme.surfaceContainerHighest,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$done',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: onCard,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'of $total',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: complete ? onCard : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (complete)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: semantic.success,
                        size: 24,
                      ),
                    ),
                  Text(
                    headline,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: onCard,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    support,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: supporting,
                      height: 1.35,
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
}
