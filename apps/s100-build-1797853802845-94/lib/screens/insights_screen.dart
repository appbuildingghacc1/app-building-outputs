import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skeleton.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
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
    final ThemeData theme = Theme.of(context);
    final List<Habit> habits = store.habits;
    final List<DayProgress> days = store.recentDays(7);
    final int weekDone =
        days.fold<int>(0, (int sum, DayProgress day) => sum + day.done);
    final int weekTotal =
        days.fold<int>(0, (int sum, DayProgress day) => sum + day.total);
    final double weekRate = weekTotal == 0 ? 0 : weekDone / weekTotal;
    final int perfectDays =
        days.where((DayProgress day) => day.ratio >= 1).length;
    final int bestCurrent = habits.isEmpty
        ? 0
        : habits
            .map(store.currentStreak)
            .reduce((int a, int b) => math.max(a, b));

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Insights')),
          if (store.isLoading)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const SkeletonSummary(),
                  const SizedBox(height: 16),
                  const SkeletonTile(),
                  const SizedBox(height: 12),
                  const SkeletonTile(),
                  const SizedBox(height: 12),
                  const SkeletonTile(),
                ]),
              ),
            )
          else if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                emoji: '📊',
                title: 'Insights grow with habits',
                message:
                    'Add a habit and check in each day to watch your weekly rhythm and streaks build.',
                actionLabel: 'Add a habit',
                onAction: onAddHabit,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Last 7 days',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _WeekSummaryCard(
                    weekRate: weekRate,
                    weekDone: weekDone,
                    weekTotal: weekTotal,
                    perfectDays: perfectDays,
                    bestCurrent: bestCurrent,
                  ),
                  const SizedBox(height: 16),
                  _WeekChartCard(days: days),
                  const SizedBox(height: 24),
                  Text(
                    'Streaks',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Keep a chain going one day at a time.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...habits.map(
                    (Habit habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StreakTile(store: store, habit: habit),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onOpenToday,
                      icon: const Icon(Icons.checklist_rounded),
                      label: const Text("Open today's checklist"),
                    ),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.weekRate,
    required this.weekDone,
    required this.weekTotal,
    required this.perfectDays,
    required this.bestCurrent,
  });

  final double weekRate;
  final int weekDone;
  final int weekTotal;
  final int perfectDays;
  final int bestCurrent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(
            progress: weekRate,
            size: 92,
            strokeWidth: 10,
            child: Text(
              '${(weekRate * 100).round()}%',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Weekly average',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '$weekDone of $weekTotal check-ins',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _SummaryPill(
                      icon: Icons.local_fire_department_rounded,
                      label:
                          '$bestCurrent day${bestCurrent == 1 ? '' : 's'} best active streak',
                    ),
                    _SummaryPill(
                      icon: Icons.star_rounded,
                      label:
                          '$perfectDays perfect day${perfectDays == 1 ? '' : 's'}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Daily completion',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days
                  .map(
                    (DayProgress day) => Expanded(
                      child: _DayBar(day: day),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day});

  final DayProgress day;

  static const List<String> _weekdayLetters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isToday = DateUtils.isSameDay(day.date, DateTime.now());
    final double ratio = day.ratio.clamp(0.0, 1.0).toDouble();
    final String letter = _weekdayLetters[day.date.weekday - 1];
    final Color barColor = ratio >= 1
        ? AppTheme.success(context)
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.4);

    return Semantics(
      label: '$letter, ${day.done} of ${day.total} habits done',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          children: <Widget>[
            Text(
              '${(ratio * 100).round()}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double filled = math.max(
                    6,
                    constraints.maxHeight * ratio,
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      width: 20,
                      height: filled,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? scheme.primaryContainer : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                letter,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int current = store.currentStreak(habit);
    final int best = store.bestStreak(habit);
    final Color flameColor =
        current > 0 ? const Color(0xFFD9772B) : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: habit.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  best > 0
                      ? 'Personal best: $best day${best == 1 ? '' : 's'}'
                      : 'No check-ins yet',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 20,
                    color: flameColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$current',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Text(
                'day streak',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
