import 'package:flutter/material.dart';
import 'package:load_32_1/date_labels.dart';
import 'package:load_32_1/models/habit.dart';
import 'package:load_32_1/state/habit_store.dart';
import 'package:load_32_1/theme.dart';
import 'package:load_32_1/widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.onGoToToday,
    required this.onAddHabit,
  });

  final VoidCallback onGoToToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'Nothing to chart yet',
              message:
                  'Add a habit and start checking in to see your streak and weekly rhythm here.',
              actionLabel: 'Add habit',
              onAction: onAddHabit,
            ),
          ),
        ],
      );
    }

    final days = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
    final currentBest = store.bestCurrentStreak(now);
    final longestBest = store.longestStreak();
    final totalCheckIns = store.totalCheckIns;
    final doneToday = store.completedToday(now);
    final allDoneToday = doneToday == habits.length;

    final streakHabits = [...habits]..sort(
        (a, b) => b.currentStreak(now).compareTo(a.currentStreak(now)),
      );

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _WeekCard(days: days, store: store, today: today),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Current streak',
                    value: '$currentBest',
                    unit: currentBest == 1 ? 'day' : 'days',
                    accent: scheme.tertiary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.emoji_events_outlined,
                    label: 'Best streak',
                    value: '$longestBest',
                    unit: longestBest == 1 ? 'day' : 'days',
                    accent: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.task_alt_rounded,
                    label: 'Total check-ins',
                    value: '$totalCheckIns',
                    unit: totalCheckIns == 1 ? 'time' : 'times',
                    accent: successColor(theme.brightness),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.checklist_rounded,
                    label: 'Habits tracked',
                    value: '${habits.length}',
                    unit: habits.length == 1 ? 'habit' : 'habits',
                    accent: scheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Habit streaks',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: streakHabits.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return _StreakRow(habit: streakHabits[index], now: now);
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          sliver: SliverToBoxAdapter(
            child: FilledButton.icon(
              onPressed: onGoToToday,
              icon: Icon(
                allDoneToday
                    ? Icons.fact_check_outlined
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(allDoneToday ? 'Review today' : 'Check in for today'),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.days,
    required this.store,
    required this.today,
  });

  final List<DateTime> days;
  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final average = days.isEmpty
        ? 0.0
        : days.fold<double>(0, (sum, d) => sum + store.completionFor(d)) /
            days.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(average * 100).round()}% average',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Share of habits completed each day',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        ratio: store.completionFor(day),
                        isToday: day == today,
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.ratio,
    required this.isToday,
  });

  final DateTime day;
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final clamped = ratio.clamp(0.0, 1.0);
    final Color fillColor;
    if (isToday) {
      fillColor = scheme.primary;
    } else if (clamped >= 0.999) {
      fillColor = successColor(theme.brightness);
    } else {
      fillColor = scheme.primary.withValues(alpha: 0.45);
    }
    final percent = (clamped * 100).round();

    return Semantics(
      label: '${formatShortDate(day)}: $percent percent completed',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: 22,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: clamped),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, animated, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: scheme.surfaceContainerHighest),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                widthFactor: 1,
                                heightFactor: animated,
                                child: ColoredBox(color: fillColor),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? scheme.secondaryContainer : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                weekdayInitial(day),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                  color: isToday
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color accent;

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
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 21, color: accent),
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 4,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    unit,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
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

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.now});

  final Habit habit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final streak = habit.currentStreak(now);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    streak > 0
                        ? (streak == 1 ? '1 day in a row' : '$streak days in a row')
                        : 'No streak yet',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              streak > 0
                  ? Icons.local_fire_department_rounded
                  : Icons.local_fire_department_outlined,
              color: streak > 0 ? scheme.tertiary : scheme.outline,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
