import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar.large(
                pinned: true,
                title: Text('Progress'),
              ),
              if (store.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Your progress will grow here',
                    message:
                        'Add a habit and check it off for a day or two. Your minutes, weekly rhythm, and streak will appear here.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitSheet(context, store),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList.list(
                    children: [
                      _StreakCard(streak: store.currentStreak),
                      const SizedBox(height: 20),
                      _StatsRow(
                        checkIns: store.checkInsThisWeek,
                        minutes: store.minutesThisWeek,
                      ),
                      const SizedBox(height: 20),
                      _WeekCard(days: store.lastSevenDays),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onOpenToday,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text("Open today's checklist"),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final String message;
    if (streak == 0) {
      message = 'Check off one habit to begin a streak.';
    } else if (streak == 1) {
      message = 'You showed up today. One gentle step at a time.';
    } else {
      message = '$streak days in a row. Keep going at your own pace.';
    }

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.spa_rounded,
                color: scheme.onPrimary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT STREAK',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$streak ${streak == 1 ? 'day' : 'days'}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      height: 1.4,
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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.checkIns, required this.minutes});

  final int checkIns;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 340;
        final cardWidth = twoColumns
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                value: '$checkIns',
                label: 'Check-ins in the last 7 days',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.timer_outlined,
                value: '$minutes min',
                label: 'Completed in the last 7 days',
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 21,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxMinutes = days.fold<int>(
      0,
      (highest, day) => math.max(highest, day.minutes),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Minutes you completed each day',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < days.length; index++)
                  Expanded(
                    child: _DayBar(
                      day: days[index],
                      maxMinutes: maxMinutes,
                      isToday: index == days.length - 1,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.maxMinutes,
    required this.isToday,
  });

  final DayProgress day;
  final int maxMinutes;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = maxMinutes == 0 ? 0.0 : day.minutes / maxMinutes;
    final barColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.35);
    final labelColor =
        isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label:
          '${weekdayName(day.date)}: ${day.minutes} minutes, ${day.completedHabits} of ${day.totalHabits} habits',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${day.minutes}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 72,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  width: 22,
                  height: 10 + 58 * fraction,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayLabel(day.date),
              style: theme.textTheme.labelMedium?.copyWith(
                color: labelColor,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
