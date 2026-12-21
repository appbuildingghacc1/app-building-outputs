import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

const List<String> _dayInitials = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final today = dayOnly(DateTime.now());
    final days = <DateTime>[
      for (var offset = 6; offset >= 0; offset--) addDays(today, -offset),
    ];
    final habits = store.sortedByMomentum();

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              _StatsCard(
                totalCheckIns: store.totalCheckIns,
                bestStreak: store.bestStreak,
                last7Days: store.completionsLast7Days(),
              ),
              const SizedBox(height: 16),
              _WeekCard(store: store, days: days, today: today),
              const SizedBox(height: 24),
              Text(
                'Habit breakdown',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to chart yet',
                  message:
                      'Add a habit and check it off to see your progress grow.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitEditor(context),
                )
              else
                for (final habit in habits)
                  _HabitBreakdownCard(habit: habit, days: days),
              const SizedBox(height: 8),
              Text(
                'A single check-in is enough to keep a streak alive.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.totalCheckIns,
    required this.bestStreak,
    required this.last7Days,
  });

  final int totalCheckIns;
  final int bestStreak;
  final int last7Days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 300 ? 2 : 3;
          final tileWidth =
              (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              _StatTile(
                width: tileWidth,
                value: '$totalCheckIns',
                label: 'Total check-ins',
              ),
              _StatTile(
                width: tileWidth,
                value: '$bestStreak',
                label: 'Best streak',
              ),
              _StatTile(
                width: tileWidth,
                value: '$last7Days',
                label: 'Last 7 days',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.width,
    required this.value,
    required this.label,
  });

  final double width;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.store,
    required this.days,
    required this.today,
  });

  final HabitStore store;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final habitColors = context.habitColors;
    final totalHabits = store.totalHabits;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Flexible(
                child: Text(
                  '${store.completionsLast7Days()} check-ins',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final day in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _DayBar(
                        day: day,
                        count: store.completionsOn(day),
                        totalHabits: totalHabits,
                        isToday: dateKey(day) == dateKey(today),
                        successColor: habitColors.success,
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.count,
    required this.totalHabits,
    required this.isToday,
    required this.successColor,
  });

  final DateTime day;
  final int count;
  final int totalHabits;
  final bool isToday;
  final Color successColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = totalHabits == 0 ? 0.0 : count / totalHabits;
    final factor = ratio <= 0 ? 0.05 : ratio.clamp(0.05, 1.0).toDouble();
    final color = totalHabits > 0 && ratio >= 1
        ? successColor
        : ratio > 0
            ? scheme.primary
            : scheme.surfaceContainerHighest;

    return Column(
      children: <Widget>[
        Text(
          '$count',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: FractionallySizedBox(
            alignment: Alignment.bottomCenter,
            heightFactor: factor,
            widthFactor: 0.68,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _dayInitials[day.weekday - 1],
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final habitColors = context.habitColors;
    final weekDone = days.where(habit.isCompletedOn).length;
    final streak = habit.streakAsOf(DateTime.now());
    final complete = weekDone == days.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$weekDone of ${days.length} days this week',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: streak > 0
                    ? habitColors.warning
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 2),
              Text(
                '$streak',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: days.isEmpty ? 0 : weekDone / days.length,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              color: complete ? habitColors.success : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
