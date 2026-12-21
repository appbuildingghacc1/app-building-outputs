import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final habits = store.habits;
    final days = store.recentDays();
    final weeklyRate = store.weeklyRate;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'A calm look at the last seven days. Steady beats perfect.',
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (habits.isEmpty)
                      const EmptyStateCard(
                        icon: Icons.insights_rounded,
                        title: 'Your progress will bloom here',
                        message:
                            'Add a habit to start charting small wins, one day at a time.',
                      )
                    else ...[
                      _WeeklySummaryCard(
                        weeklyRate: weeklyRate,
                        done: store.weekDone(),
                        possible: store.weekPossible(),
                      ),
                      const SizedBox(height: 24),
                      const SectionHeader(title: 'Day by day'),
                      const SizedBox(height: 8),
                      SurfaceCard(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          children: [
                            for (var index = 0; index < days.length; index++)
                              _DayProgressRow(
                                completion: days[index],
                                isToday: index == days.length - 1,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const SectionHeader(title: 'Streaks'),
                      const SizedBox(height: 8),
                      for (var index = 0; index < habits.length; index++) ...[
                        _StreakCard(
                          habit: habits[index],
                          streak: store.currentStreak(habits[index]),
                          days: days,
                          store: store,
                        ),
                        if (index != habits.length - 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
        PrimaryActionBar(
          child: FilledButton.icon(
            onPressed: habits.isEmpty ? onAddHabit : onOpenToday,
            icon: Icon(
              habits.isEmpty ? Icons.add_rounded : Icons.today_rounded,
            ),
            label: Text(habits.isEmpty ? 'Add a habit' : 'Open today'),
          ),
        ),
      ],
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.weeklyRate,
    required this.done,
    required this.possible,
  });

  final double weeklyRate;
  final int done;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final rate = weeklyRate.clamp(0.0, 1.0).toDouble();
    final percent = (rate * 100).round();

    return SurfaceCard(
      color: scheme.surfaceContainerHigh,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LAST 7 DAYS',
            style: textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$percent%',
                  style: textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: '  check-in rate',
                  style: textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            label: 'Last seven days check-in rate',
            value: '$percent percent',
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: rate,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: rate >= 1 ? palette.success : scheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$done of $possible check-ins landed.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayProgressRow extends StatelessWidget {
  const _DayProgressRow({required this.completion, required this.isToday});

  final DayCompletion completion;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final label = isToday
        ? 'Today'
        : '${weekdayShort(completion.date)} ${completion.date.day}';

    if (completion.total == 0) {
      return Semantics(
        label: '${formatLongDate(completion.date)}: no habits tracked yet',
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 7,
                  child: Text(
                    'No habits tracked',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final barColor = completion.isComplete ? palette.success : scheme.primary;
    final labelColor = isToday ? scheme.primary : scheme.onSurface;

    return Semantics(
      label:
          '${formatLongDate(completion.date)}: ${completion.done} of ${completion.total} habits done',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: labelColor,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: completion.rate,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: barColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${completion.done}/${completion.total}',
                    style: textTheme.labelLarge?.copyWith(
                      color: completion.isComplete
                          ? palette.success
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.habit,
    required this.streak,
    required this.days,
    required this.store,
  });

  final Habit habit;
  final int streak;
  final List<DayCompletion> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final checkIns = store.habitCheckIns(habit, days);
    final possibleDays = store.habitPossibleDays(habit, days);

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HabitBadge(icon: habit.icon, color: habit.color, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  streak > 0 ? '$streak-day streak' : 'Start a streak today',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  label: 'Last seven days for ${habit.name}',
                  value: '$checkIns of $possibleDays days done',
                  child: ExcludeSemantics(
                    child: _WeekDots(habit: habit, days: days),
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

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.habit, required this.days});

  final Habit habit;
  final List<DayCompletion> days;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < days.length; index++) ...[
          if (index > 0) const SizedBox(width: 2),
          _DayDot(habit: habit, date: days[index].date),
        ],
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.habit, required this.date});

  final Habit habit;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final active = habit.isActiveOn(date);
    final done = active && habit.isDoneOn(date);

    final Widget dot;
    if (!active) {
      dot = Center(
        child: Container(
          width: 6,
          height: 2,
          decoration: BoxDecoration(
            color: scheme.outlineVariant,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      );
    } else if (done) {
      dot = Container(
        decoration: BoxDecoration(
          color: palette.success,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, size: 13, color: palette.onSuccess),
      );
    } else {
      dot = Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outlineVariant, width: 1.5),
        ),
      );
    }

    return SizedBox(
      width: 22,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 20, height: 20, child: dot),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              weekdayCompact(date),
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
