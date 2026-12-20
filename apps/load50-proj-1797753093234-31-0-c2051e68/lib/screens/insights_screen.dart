import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.onGoToToday,
  });

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(
            title: Text('Progress'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (store.isEmpty)
                  EmptyStateCard(
                    icon: Icons.insights_rounded,
                    title: 'Progress starts with a habit',
                    message:
                        'Add a daily habit and your streaks, check-ins and weekly rhythm will appear here.',
                    action: FilledButton.icon(
                      onPressed: onGoToToday,
                      icon: const Icon(Icons.today_rounded),
                      label: const Text('Go to today'),
                    ),
                  )
                else ...<Widget>[
                  _WeekSummaryCard(store: store),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Best streak',
                            value: '${store.bestCurrentStreak} days',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.task_alt_rounded,
                            label: 'All check-ins',
                            value: '${store.totalCheckIns}',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _WeekBreakdownCard(store: store),
                  const SizedBox(height: 26),
                  Text(
                    'Habit streaks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _StreakListCard(store: store),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onGoToToday,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Check in for today'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A clean week is built one honest check-in at a time.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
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

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'THIS WEEK',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${store.weekCheckIns} of ${store.weekPossible}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'check-ins completed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    store.weekProgress >= 0.7
                        ? 'Your rhythm is holding steady.'
                        : store.weekProgress >= 0.35
                            ? 'A little consistency is showing.'
                            : 'Small steps still count this week.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ProgressRing(
              value: store.weekProgress,
              size: 96,
              caption: 'week',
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekBreakdownCard extends StatelessWidget {
  const _WeekBreakdownCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final DateTime today = store.today;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          children: store.lastSevenDays.map((DateTime day) {
            final int completed = store.completedOn(day);
            final int total = store.habits.length;
            final bool isToday = day == today;
            final double value = total == 0 ? 0 : completed / total;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 78,
                    child: Text(
                      isToday ? 'Today' : '${shortWeekday(day)} ${day.day}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color:
                            isToday ? colors.primary : colors.onSurfaceVariant,
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        backgroundColor: colors.surfaceContainerHighest,
                        color: isToday ? colors.primary : colors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$completed/$total',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _StreakListCard extends StatelessWidget {
  const _StreakListCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: <Widget>[
            for (int index = 0; index < habits.length; index += 1) ...<Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: habits[index].color.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          habits[index].emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        habits[index].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      habits[index].streakFor(store.today) > 0
                          ? '${habits[index].streakFor(store.today)} days'
                          : 'Fresh start',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: habits[index].streakFor(store.today) > 0
                            ? colors.tertiary
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (index != habits.length - 1) const Divider(),
            ],
          ],
        ),
      ),
    );
  }
}
