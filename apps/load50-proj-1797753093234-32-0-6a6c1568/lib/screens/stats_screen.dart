import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_glyph_badge.dart';
import '../widgets/section_header.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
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
    final habits = store.habits;
    final week = store.weekProgress();
    final weekRate = store.weekRate;
    final hasActivity = store.totalCheckIns > 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            pinned: true,
            title: appBarTitle('Progress'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Nothing to measure yet',
                    message:
                        'Add a habit and start checking it off. Your weekly '
                        'rhythm and streaks will show up here.',
                    actionLabel: 'New habit',
                    onAction: onAddHabit,
                  )
                else ...<Widget>[
                  _SummaryCard(
                    weekRate: weekRate ?? 0,
                    bestStreak: store.bestStreak,
                    perfectDays: store.perfectDaysThisWeek,
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Last 7 days'),
                  const SizedBox(height: 12),
                  _WeekChart(days: week, today: store.today),
                  if (!hasActivity)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Check off a habit on Today and this chart starts '
                        'to fill in.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Habit by habit'),
                  const SizedBox(height: 12),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitWeekTile(
                        key: ValueKey<String>('habit-progress-${habit.id}'),
                        habit: habit,
                        completed: store.completedInLastWeek(habit.id),
                        streak: store.currentStreak(habit.id),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.weekRate,
    required this.bestStreak,
    required this.perfectDays,
  });

  final double weekRate;
  final int bestStreak;
  final int perfectDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'This week',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _Stat(
                  value: '${(weekRate * 100).round()}%',
                  label: 'Completion',
                ),
              ),
              Expanded(
                child: _Stat(
                  value: '$bestStreak',
                  label: bestStreak == 1
                      ? 'Best streak (day)'
                      : 'Best streak (days)',
                ),
              ),
              Expanded(
                child: _Stat(
                  value: '$perfectDays',
                  label: perfectDays == 1 ? 'Perfect day' : 'Perfect days',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onPrimaryContainer,
              height: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final todayKey = dayKey(today);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final day in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _DayBar(
                        day: day,
                        isToday: dayKey(day.date) == todayKey,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final day in days)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _DayLabel(
                      day: day.date,
                      isToday: dayKey(day.date) == todayKey,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final rate = (day.rate ?? 0).clamp(0.0, 1.0);

    final Color fill;
    if (isToday) {
      fill = scheme.primary;
    } else if (day.isComplete) {
      fill = semantic.success;
    } else {
      fill = scheme.primary.withValues(alpha: 0.7);
    }

    final description =
        day.total == 0 ? 'no habits yet' : '${day.done} of ${day.total} habits';

    return Semantics(
      label: '${weekdayName(day.date)} ${day.date.day}: $description',
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          if (rate > 0)
            Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: rate,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          if (day.total == 0)
            Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.outlineVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel({required this.day, required this.isToday});

  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          weekdayInitial(day),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${day.day}',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HabitWeekTile extends StatelessWidget {
  const _HabitWeekTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
  });

  final Habit habit;
  final int completed;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final accent = habit.accent.resolve(theme.brightness);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitGlyphBadge(habit: habit, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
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
                      '$completed of 7 days this week',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (streak > 0) ...<Widget>[
                const SizedBox(width: 10),
                Semantics(
                  label: streak == 1 ? '1 day streak' : '$streak day streak',
                  excludeSemantics: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: semantic.successContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: semantic.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$streak',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: semantic.onSuccessContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: completed / 7,
            minHeight: 8,
            borderRadius: BorderRadius.circular(999),
            color: accent,
            backgroundColor: scheme.surfaceContainerHighest,
            semanticsLabel: '${habit.name} weekly progress',
          ),
        ],
      ),
    );
  }
}
