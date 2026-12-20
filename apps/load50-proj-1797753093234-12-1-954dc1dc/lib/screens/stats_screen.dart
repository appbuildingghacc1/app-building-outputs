import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/emoji_bubble.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

/// Streaks, weekly rhythm and per-habit completion.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (store.isEmpty) {
      return EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to track yet',
        message:
            'Add your first habit and check it off today. Your streaks and weekly rhythm will show up here.',
        actionLabel: 'Create a habit',
        onAction: () => showHabitEditorSheet(context, store),
      );
    }

    final int weekTotal = store.totalCompletionsInLastDays(7);
    final int weekPossible = store.habits.length * 7;
    final int percent =
        weekPossible == 0 ? 0 : (weekTotal / weekPossible * 100).round();
    final List<DateTime> days = <DateTime>[
      for (int i = 6; i >= 0; i--) store.dayAt(i),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        _StatsGrid(
          bestStreak: store.bestStreakOverall(),
          doneToday: store.completedToday,
          totalToday: store.totalToday,
          weekTotal: weekTotal,
          percent: percent,
        ),
        const SizedBox(height: 24),
        Text('Last 7 days', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _WeekChartCard(
          store: store,
          days: days,
          weekTotal: weekTotal,
          weekPossible: weekPossible,
          percent: percent,
        ),
        const SizedBox(height: 24),
        Text('Habit breakdown', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final Habit habit in store.habits)
                _HabitWeekRow(
                  habit: habit,
                  weekCount: store.completionsInLastDays(habit.id),
                  streak: store.currentStreak(habit.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onOpenToday,
            icon: const Icon(Icons.checklist_rounded),
            label: const Text("Open today's checklist"),
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.bestStreak,
    required this.doneToday,
    required this.totalToday,
    required this.weekTotal,
    required this.percent,
  });

  final int bestStreak;
  final int doneToday;
  final int totalToday;
  final int weekTotal;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 12;
        final double tileWidth = (constraints.maxWidth - gap) / 2;
        final List<Widget> tiles = <Widget>[
          _StatTile(
            icon: Icons.local_fire_department_rounded,
            label: 'Best streak',
            value: dayStreakLabel(bestStreak),
          ),
          _StatTile(
            icon: Icons.check_circle_outline_rounded,
            label: 'Done today',
            value: '$doneToday of $totalToday',
          ),
          _StatTile(
            icon: Icons.date_range_rounded,
            label: 'This week',
            value: '$weekTotal',
          ),
          _StatTile(
            icon: Icons.insights_rounded,
            label: 'Weekly rate',
            value: '$percent%',
          ),
        ];
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final Widget tile in tiles)
              SizedBox(width: tileWidth, child: tile),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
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
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.store,
    required this.days,
    required this.weekTotal,
    required this.weekPossible,
    required this.percent,
  });

  final HabitStore store;
  final List<DateTime> days;
  final int weekTotal;
  final int weekPossible;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String todayKey = HabitStore.keyFor(store.today);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily check-ins',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'You completed $weekTotal of $weekPossible check-ins in the last 7 days.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 168,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final DateTime day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      ratio: store.completionRatioFor(day),
                      done: store.completionCountFor(day),
                      total: store.totalToday,
                      isToday: HabitStore.keyFor(day) == todayKey,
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
    required this.ratio,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final double ratio;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool fullDay = total > 0 && done == total;
    final Color barColor = isToday
        ? scheme.primary
        : fullDay
            ? scheme.primary.withValues(alpha: 0.72)
            : scheme.secondaryContainer;
    final String dayName = isToday ? 'Today' : weekdayLongLabel(day);

    return Semantics(
      label: '$dayName: $done of $total habits done',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            children: <Widget>[
              Expanded(
                child: LayoutBuilder(
                  builder:
                      (BuildContext context, BoxConstraints constraints) {
                    const double minBar = 8;
                    final double maxHeight = constraints.maxHeight;
                    final double height = ratio <= 0
                        ? 0
                        : minBar +
                            (maxHeight - minBar) * ratio.clamp(0.0, 1.0);
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: <Widget>[
                          Container(
                            height: 6,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: scheme.outlineVariant
                                  .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            width: double.infinity,
                            height: height,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                                bottom: Radius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekdayShortLabel(day),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                  color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                  decoration:
                      isToday ? TextDecoration.underline : TextDecoration.none,
                  decorationThickness: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({
    required this.habit,
    required this.weekCount,
    required this.streak,
  });

  final Habit habit;
  final int weekCount;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String detail = streak > 0
        ? '$weekCount of 7 days, ${dayStreakLabel(streak)} streak'
        : weekCount > 0
            ? '$weekCount of 7 days done'
            : 'No check-ins yet this week';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              EmojiBubble(
                emoji: habit.emoji,
                color: Color(habit.colorValue),
                size: 40,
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
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$weekCount/7',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: weekCount / 7,
              minHeight: 8,
              backgroundColor: scheme.outlineVariant.withValues(alpha: 0.35),
              semanticsLabel: '${habit.name} weekly progress',
            ),
          ),
        ],
      ),
    );
  }
}
