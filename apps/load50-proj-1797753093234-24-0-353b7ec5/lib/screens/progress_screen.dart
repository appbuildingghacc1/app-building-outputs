import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../util/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

Future<void> _addHabitFromProgress(BuildContext context, HabitStore store) async {
  HapticFeedback.selectionClick();
  final bool? added = await showAddHabitSheet(context, store);
  if (added == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Habit added')),
    );
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;
    final List<DateTime> week = store.lastSevenDays;
    final List<int> counts = store.lastSevenDayCounts;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  'The last seven days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _WeeklyChart(
                  days: week,
                  counts: counts,
                  maxCount: store.totalHabits,
                ),
                const SizedBox(height: 20),
                _StatsGrid(
                  dayStreak: store.activeDayStreak,
                  bestStreak: store.bestStreak,
                  thisWeek: store.completionsThisWeek,
                  allTime: store.totalCompletions,
                ),
                const SizedBox(height: 26),
                Text(
                  'Habit streaks',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.insights_outlined,
                    title: 'Nothing to measure yet',
                    message:
                        'Add a habit and check it off to see your streaks grow.',
                    action: FilledButton.icon(
                      onPressed: () => _addHabitFromProgress(context, store),
                      icon: const Icon(Icons.add),
                      label: const Text('Add a habit'),
                    ),
                  )
                else
                  for (final Habit habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitStreakCard(
                        habit: habit,
                        days: week,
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

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({
    required this.days,
    required this.counts,
    required this.maxCount,
  });

  final List<DateTime> days;
  final List<int> counts;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.bar_chart, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Weekly rhythm',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < days.length; i++)
                  Expanded(
                    child: Semantics(
                      label:
                          '${weekdayNames[days[i].weekday - 1]}: ${counts[i]} of $maxCount habits done',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          children: <Widget>[
                            Expanded(
                              child: LayoutBuilder(
                                builder: (
                                  BuildContext context,
                                  BoxConstraints constraints,
                                ) {
                                  final bool isToday = i == days.length - 1;
                                  final bool hasProgress = counts[i] > 0;
                                  final double ratio = maxCount == 0
                                      ? 0
                                      : counts[i] / maxCount;
                                  final double barHeight = hasProgress
                                      ? (constraints.maxHeight * ratio)
                                          .clamp(10.0, constraints.maxHeight)
                                      : 6;
                                  return Align(
                                    alignment: Alignment.bottomCenter,
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 400),
                                      curve: Curves.easeOutCubic,
                                      height: barHeight,
                                      decoration: BoxDecoration(
                                        color: !hasProgress
                                            ? scheme.surfaceContainerHighest
                                            : isToday
                                                ? scheme.primary
                                                : scheme.primary
                                                    .withValues(alpha: 0.35),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              shortWeekday(days[i]),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: i == days.length - 1
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight: i == days.length - 1
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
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

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.dayStreak,
    required this.bestStreak,
    required this.thisWeek,
    required this.allTime,
  });

  final int dayStreak;
  final int bestStreak;
  final int thisWeek;
  final int allTime;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double spacing = 12;
        final double itemWidth = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                icon: Icons.local_fire_department,
                value: '$dayStreak',
                label: 'Day streak',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                icon: Icons.emoji_events,
                value: '$bestStreak',
                label: 'Best habit streak',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                icon: Icons.calendar_today,
                value: '$thisWeek',
                label: 'Checks this week',
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _StatCard(
                icon: Icons.check_circle,
                value: '$allTime',
                label: 'All time checks',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({
    required this.habit,
    required this.days,
  });

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.streak();
    final Color success = successColor(context);
    final Color successContainer = successContainerColor(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  habit.icon,
                  size: 22,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak > 0 ? '$streak day streak' : 'No streak yet',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: streak > 0
                      ? successContainer
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${streak}d',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: streak > 0 ? success : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final DateTime day in days)
                _DayDot(
                  done: habit.isDoneOn(day),
                  isToday: day == days.last,
                  success: success,
                  successContainer: successContainer,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.done,
    required this.isToday,
    required this.success,
    required this.successContainer,
  });

  final bool done;
  final bool isToday;
  final Color success;
  final Color successContainer;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: done ? 'Done' : 'Not done',
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? successContainer : scheme.surfaceContainerHighest,
          border: isToday
              ? Border.all(color: scheme.primary, width: 2)
              : null,
        ),
        child: done
            ? Icon(Icons.check, size: 16, color: success)
            : Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    );
  }
}
