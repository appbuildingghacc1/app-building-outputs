import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../utils/emoji.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final days = lastNDays(7);
        final rates = days.map(store.completionRateForDay).toList();

        final content = <Widget>[];

        if (habits.isEmpty) {
          content.add(
            EmptyState(
              icon: Icons.insights_rounded,
              title: 'Progress starts small',
              message:
                  'Add a habit and your weekly rhythm will appear here.',
              actionLabel: 'Create your first habit',
              onAction: () => showHabitEditor(context, store),
            ),
          );
        } else {
          content.add(
            _OverviewGrid(
              stats: <_StatData>[
                _StatData(
                  icon: Icons.donut_large_rounded,
                  value: '${(store.weeklyAverage * 100).round()}%',
                  label: '7-day average',
                ),
                _StatData(
                  icon: Icons.local_fire_department_rounded,
                  value: '${store.bestStreak}',
                  label: 'Longest streak',
                ),
                _StatData(
                  icon: Icons.task_alt_rounded,
                  value: '${store.totalCheckIns}',
                  label: 'Total check-ins',
                ),
                _StatData(
                  icon: Icons.wb_sunny_outlined,
                  value: '${store.perfectDaysLast7}',
                  label: 'Perfect days',
                ),
              ],
            ),
          );
          content.add(const SizedBox(height: 24));
          content.add(
            Text(
              'Last 7 days',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          );
          content.add(const SizedBox(height: 12));
          content.add(_WeeklyChart(days: days, rates: rates));
          content.add(const SizedBox(height: 24));
          content.add(
            Text(
              'Habit streaks',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          );
          content.add(const SizedBox(height: 12));
          for (var i = 0; i < habits.length; i++) {
            if (i > 0) {
              content.add(const SizedBox(height: 12));
            }
            final habit = habits[i];
            content.add(
              _HabitStreakCard(
                habit: habit,
                days: days,
                streak: store.currentStreak(habit),
                longest: store.longestStreak(habit),
              ),
            );
          }
          content.add(const SizedBox(height: 24));
          content.add(
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showHabitEditor(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          );
        }

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(
              title: Text('Progress'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(content),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatData {
  const _StatData({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.stats});

  final List<_StatData> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            for (final stat in stats)
              SizedBox(
                width: cardWidth,
                child: _StatCard(data: stat),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.successContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                data.icon,
                size: 20,
                color: palette.onSuccessContainer,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              data.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              data.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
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

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.days, required this.rates});

  final List<DateTime> days;
  final List<double> rates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final today = dateOnly(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.bar_chart_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Completion by day',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (var i = 0; i < days.length; i++)
                    Expanded(
                      child: _DayBar(
                        day: days[i],
                        rate: rates[i],
                        isToday: days[i] == today,
                        barColor: days[i] == today
                            ? palette.success
                            : scheme.primary.withValues(alpha: 0.32),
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
    required this.rate,
    required this.isToday,
    required this.barColor,
  });

  final DateTime day;
  final double rate;
  final bool isToday;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${(rate * 100).round()}%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: rate),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Container(
                height: 10 + value * 88,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isToday ? 'Today' : shortWeekday(day),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({
    required this.habit,
    required this.days,
    required this.streak,
    required this.longest,
  });

  final Habit habit;
  final List<DateTime> days;
  final int streak;
  final int longest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final today = dateOnly(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  habit.emoji,
                  style: emojiTextStyle(fontSize: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.successContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: palette.onSuccessContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: palette.onSuccessContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                for (var i = 0; i < days.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      right: i == days.length - 1 ? 0 : 6,
                    ),
                    child: _DayDot(
                      day: days[i],
                      done: habit.isDoneOn(days[i]),
                      isToday: days[i] == today,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Longest streak: $longest ${longest == 1 ? 'day' : 'days'}',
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

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.done,
    required this.isToday,
  });

  final DateTime day;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.habitPalette;

    return Semantics(
      label: '${shortWeekday(day)}, ${done ? 'done' : 'not done'}',
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? palette.successContainer
              : scheme.surfaceContainerHighest,
          border: isToday
              ? Border.all(color: scheme.primary, width: 2)
              : null,
        ),
        alignment: Alignment.center,
        child: done
            ? Icon(
                Icons.check_rounded,
                size: 16,
                color: palette.onSuccessContainer,
              )
            : null,
      ),
    );
  }
}
