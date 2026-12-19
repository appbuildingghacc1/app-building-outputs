import 'package:flutter/material.dart';

import '../controller.dart';
import '../dates.dart';
import '../models.dart';
import '../widgets/common.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = controller.habits;
        final DateTime today = controller.today;
        final List<DateTime> days = lastSevenDays(today);
        final double horizontal = pagePaddingFor(context);

        return CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Insights')),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'See your progress here',
                      message:
                          'Add a habit and check it off each day. Your weekly rhythm and streaks will appear here.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    Text(
                      'A gentle look at your last seven days.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _WeeklySummaryCard(controller: controller, days: days),
                    const SizedBox(height: 16),
                    _WeekBarsCard(
                      controller: controller,
                      days: days,
                      today: today,
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      header: true,
                      child: Text(
                        'Habit streaks',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Each row shows the last 7 days, ending today.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _HabitInsightCard(
                          habit: habit,
                          controller: controller,
                          days: days,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.controller, required this.days});

  final HabitTrackerController controller;
  final List<DateTime> days;

  String _message(int percent) {
    if (percent >= 85) {
      return 'Beautiful consistency. Keep riding the wave.';
    }
    if (percent >= 60) {
      return 'A steady week. Keep stacking small wins.';
    }
    if (percent >= 30) {
      return 'You are building momentum. Tomorrow is a fresh start.';
    }
    return 'Every check is a vote for the habit you want.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    var possible = 0;
    var done = 0;
    for (final DateTime day in days) {
      final List<Habit> due = controller.habitsFor(day);
      possible += due.length;
      for (final Habit habit in due) {
        if (controller.isCompleted(habit.id, day)) {
          done++;
        }
      }
    }
    final bool hasCheckIns = possible > 0;
    final double ratio = hasCheckIns ? done / possible : 0;
    final int percent = (ratio * 100).round();
    final String ringText = hasCheckIns ? '$percent%' : 'Free';
    final String ringCaption = hasCheckIns ? 'complete' : 'week';
    final String copyText = hasCheckIns
        ? '$done of $possible check-ins complete.'
        : 'No check-ins were scheduled in the last 7 days.';
    final String message = hasCheckIns
        ? _message(percent)
        : 'Add a day to a habit to see your rhythm here.';

    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'Weekly rhythm',
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          copyText,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
          ),
        ),
      ],
    );

    final Widget ring = ProgressRing(
      progress: ratio,
      size: 104,
      strokeWidth: 11,
      centerText: ringText,
      caption: ringCaption,
      color: scheme.onPrimaryContainer,
      trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
      textColor: scheme.onPrimaryContainer,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double textScale = MediaQuery.textScalerOf(context).scale(1);
          final bool compact = constraints.maxWidth < 244 ||
              (textScale > 1.25 && constraints.maxWidth < 300);
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                copy,
                const SizedBox(height: 16),
                Center(child: ring),
              ],
            );
          }
          return Row(
            children: <Widget>[
              Expanded(child: copy),
              const SizedBox(width: 16),
              ring,
            ],
          );
        },
      ),
    );
  }
}

class _WeekBarsCard extends StatelessWidget {
  const _WeekBarsCard({
    required this.controller,
    required this.days,
    required this.today,
  });

  final HabitTrackerController controller;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Day by day',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Completed out of scheduled, for each day.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (final DateTime day in days)
                Expanded(
                  child: _DayBar(
                    day: day,
                    controller: controller,
                    isToday: isSameDay(day, today),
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
  const _DayBar({
    required this.day,
    required this.controller,
    required this.isToday,
  });

  final DateTime day;
  final HabitTrackerController controller;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> due = controller.habitsFor(day);
    final int done = due
        .where((Habit habit) => controller.isCompleted(habit.id, day))
        .length;
    final bool hasDue = due.isNotEmpty;
    final double ratio = hasDue ? done / due.length : 0;
    final double barHeight = hasDue ? 8 + 64 * ratio : 4;
    final Color barColor = !hasDue
        ? scheme.outlineVariant
        : ratio >= 1
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.6);
    final String topLabel = hasDue ? '$done/${due.length}' : 'Free';
    final String semantics = hasDue
        ? '${weekdayShort(day)}: $done of ${due.length} complete'
        : '${weekdayShort(day)}: no habits scheduled';

    return Semantics(
      label: semantics,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 124,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      topLabel,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 20,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayShort(day),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DayStatus { done, missed, rest }

class _HabitInsightCard extends StatelessWidget {
  const _HabitInsightCard({
    required this.habit,
    required this.controller,
    required this.days,
  });

  final Habit habit;
  final HabitTrackerController controller;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final HabitTone tone = HabitTones.at(habit.toneIndex);
    final int streak = controller.streakFor(habit);
    final DateTime created = dateOnly(habit.createdAt);
    final List<_DayStatus> statuses = <_DayStatus>[
      for (final DateTime day in days)
        if (dateOnly(day).isBefore(created) || !habit.isScheduledOn(day))
          _DayStatus.rest
        else if (controller.isCompleted(habit.id, day))
          _DayStatus.done
        else
          _DayStatus.missed,
    ];
    final String subtitle = streak > 0
        ? '${streakLabel(streak)} · ${repeatLabel(habit.weekdays)}'
        : '${repeatLabel(habit.weekdays)} · No active streak yet';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitBadge(
                iconIndex: habit.iconIndex,
                toneIndex: habit.toneIndex,
                size: 40,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: _DayDot(
                    day: days[i],
                    status: statuses[i],
                    tone: tone,
                    brightness: brightness,
                  ),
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
    required this.day,
    required this.status,
    required this.tone,
    required this.brightness,
  });

  final DateTime day;
  final _DayStatus status;
  final HabitTone tone;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Widget dot;
    final String statusText;
    switch (status) {
      case _DayStatus.done:
        statusText = 'done';
        dot = Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tone.accent(brightness),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 15,
            color: tone.onAccent(brightness),
          ),
        );
      case _DayStatus.missed:
        statusText = 'not done';
        dot = Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: tone.accent(brightness).withValues(alpha: 0.55),
              width: 2,
            ),
          ),
        );
      case _DayStatus.rest:
        statusText = 'not scheduled';
        dot = Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.outlineVariant,
          ),
        );
    }

    return Semantics(
      label: '${weekdayShort(day)}: $statusText',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(height: 24, child: Center(child: dot)),
            const SizedBox(height: 4),
            Text(
              weekdayShort(day).substring(0, 1),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
