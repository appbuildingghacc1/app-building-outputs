import 'package:flutter/material.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

const List<String> _shortWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<DaySummary> week = store.recentWeek;
        final bool hasActivity = store.hasWeekActivity;
        final int streak = store.currentStreak;
        final int weekPercent = (store.weekCompletionRate * 100).round();
        final int perfectDays = store.perfectDays;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Insights'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                Text(
                  'A week in motion',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasActivity
                      ? 'See how your daily check-ins are stacking up.'
                      : 'Your progress will come to life as you check in.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                if (!hasActivity)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'A fresh week ahead',
                    message:
                        'Check off a habit today and your weekly view will start growing here.',
                    actionLabel: 'Go to today',
                    onAction: onGoToToday,
                    actionIcon: Icons.arrow_forward_rounded,
                  )
                else ...<Widget>[
                  _WeekChartCard(days: week),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '$streak',
                          label: 'day streak',
                          supporting: streak > 0
                              ? 'Keep showing up.'
                              : 'Complete a full day to begin.',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.trending_up_rounded,
                          value: '$weekPercent%',
                          label: 'weekly completion',
                          supporting:
                              '${store.weekCompleted} of ${store.weekPossible} check-ins.',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _PerfectDaysCard(
                    perfectDays: perfectDays,
                    weekCompleted: store.weekCompleted,
                    weekPossible: store.weekPossible,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onGoToToday,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Check in for today'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Last 7 days', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  'Completed habits per day',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (int index = 0; index < days.length; index++)
                  Expanded(
                    child: _DayBar(
                      summary: days[index],
                      isToday: index == days.length - 1,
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
  const _DayBar({required this.summary, required this.isToday});

  final DaySummary summary;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double factor = summary.ratio.clamp(0.0, 1.0).toDouble();
    final String weekday = _shortWeekdays[summary.day.weekday - 1];
    final Color labelColor = isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label:
          '$weekday, ${summary.completed} of ${summary.total} habits complete',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Text(
              '${summary.completed}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                width: 28,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: factor,
                  widthFactor: 1,
                  alignment: Alignment.bottomCenter,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: isToday
                            ? <Color>[scheme.primary, scheme.primary]
                            : <Color>[
                                scheme.primary.withValues(alpha: 0.72),
                                scheme.primary.withValues(alpha: 0.42),
                              ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekday,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: labelColor,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 5,
              height: 5,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.supporting,
  });

  final IconData icon;
  final String value;
  final String label;
  final String supporting;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            supporting,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _PerfectDaysCard extends StatelessWidget {
  const _PerfectDaysCard({
    required this.perfectDays,
    required this.weekCompleted,
    required this.weekPossible,
  });

  final int perfectDays;
  final int weekCompleted;
  final int weekPossible;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String perfectLabel =
        perfectDays == 1 ? 'perfect day' : 'perfect days';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: scheme.onPrimaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$perfectDays $perfectLabel this week',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$weekCompleted of $weekPossible check-ins completed.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                    height: 1.35,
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
