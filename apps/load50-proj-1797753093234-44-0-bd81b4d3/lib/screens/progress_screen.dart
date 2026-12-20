import 'package:flutter/material.dart';

import '../habit_store.dart';
import '../models.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final today = store.today;
        final days = store.recentDays(7);
        final rate = store.completionRate(days);
        final topStreak = store.topStreak;
        final checkIns = store.checkInsIn(days);
        final streakText = topStreak == 1 ? '1 day' : '$topStreak days';

        return Scaffold(
          appBar: AppBar(title: const Text('Progress')),
          body: habits.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  children: <Widget>[
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Your progress will grow here',
                      message:
                          'Add a habit and start checking off days. Your weekly view will appear here.',
                      action: FilledButton.icon(
                        key: const ValueKey('empty-progress-create-button'),
                        onPressed: () => showHabitEditorSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create a habit'),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    Text(
                      'A week of small wins',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Every check mark adds up. Here's how your habits are going.",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _WeeklyChartCard(days: days, rate: rate, today: today),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: MetricCard(
                              icon: Icons.local_fire_department_rounded,
                              label: 'Top streak',
                              value: streakText,
                              iconBackground: scheme.primaryContainer,
                              iconColor: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MetricCard(
                              icon: Icons.task_alt_rounded,
                              label: 'Check-ins this week',
                              value: '$checkIns',
                              iconBackground: scheme.secondaryContainer,
                              iconColor: scheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'Consistency', trailing: 'Last 7 days'),
                    const SizedBox(height: 12),
                    _ConsistencyCard(
                      habits: habits,
                      days: days,
                      today: today,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({
    required this.days,
    required this.rate,
    required this.today,
  });

  final List<DayProgress> days;
  final double rate;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (rate * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.date_range_rounded, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Weekly completion',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: 'Weekly completion',
            value: '$percent percent',
            excludeSemantics: true,
            child: Text(
              '$percent%',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of check-ins done in the last 7 days',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    isToday: DateUtils.isSameDay(day.date, today),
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
    final ratio = day.ratio.clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final weekday = weekdayNames[day.date.weekday - 1];
    final valueText = day.total == 0
        ? 'No habits scheduled'
        : '$percent percent, ${day.completed} of ${day.total} habits';

    return Semantics(
      label: isToday ? '$weekday, today' : weekday,
      value: valueText,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 104,
              width: double.infinity,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                color: isToday
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: ratio,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayInitial(day.date),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? scheme.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.habits,
    required this.days,
    required this.today,
  });

  final List<Habit> habits;
  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: <Widget>[
          for (var index = 0; index < habits.length; index++) ...<Widget>[
            if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _ConsistencyRow(habit: habits[index], days: days, today: today),
          ],
        ],
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({
    required this.habit,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = days.map((day) => habit.isCompletedOn(day.date)).toList();
    final count = done.where((value) => value).length;

    return Semantics(
      label: '${habit.name}, completed $count of 7 days',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(habit.icon, size: 22, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      for (var index = 0; index < days.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == days.length - 1 ? 0 : 3,
                          ),
                          child: _DayDot(
                            done: done[index],
                            isToday: DateUtils.isSameDay(days[index].date, today),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$count/7',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.done, required this.isToday});

  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 14,
      height: 14,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isToday ? scheme.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? scheme.primary : Colors.transparent,
          border: Border.all(
            color: done ? scheme.primary : scheme.outline,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
