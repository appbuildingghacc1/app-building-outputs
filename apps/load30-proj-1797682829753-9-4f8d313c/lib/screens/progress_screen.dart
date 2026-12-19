import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime today = DateTime.now();
        final List<Habit> habits = store.habits;
        final List<DateTime> days = lastNDays(today, 7);
        final int totalChecks = habits.fold<int>(
          0,
          (int sum, Habit habit) =>
              sum + habit.completionsInLast7(today),
        );
        final int possible = habits.length * 7;

        return Scaffold(
          appBar: AppBar(title: const Text('Progress')),
          body: habits.isEmpty
              ? _EmptyProgress(onAddHabit: onAddHabit)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    _WeekCard(
                      habits: habits,
                      days: days,
                      totalChecks: totalChecks,
                      possible: possible,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Habit by habit',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitProgressCard(
                          habit: habit,
                          today: today,
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add),
                      label: const Text('New habit'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.habits,
    required this.days,
    required this.totalChecks,
    required this.possible,
  });

  final List<Habit> habits;
  final List<DateTime> days;
  final int totalChecks;
  final int possible;

  double _fractionFor(DateTime day) {
    if (habits.isEmpty) {
      return 0;
    }
    final int done =
        habits.where((Habit habit) => habit.isDoneOn(day)).length;
    return done / habits.length;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double rate = possible == 0 ? 0 : totalChecks / possible;
    final int percent = (rate * 100).round();

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$percent% complete',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (int index = 0; index < days.length; index += 1)
                  Expanded(
                    child: _DayBar(
                      day: days[index],
                      fraction: _fractionFor(days[index]),
                      isToday: index == days.length - 1,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$totalChecks of $possible check-ins',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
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
    required this.fraction,
    required this.isToday,
  });

  final DateTime day;
  final double fraction;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double heightFactor = fraction <= 0 ? 0.06 : fraction;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 96,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: heightFactor,
                widthFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: isToday ? scheme.primary : scheme.secondary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatShortWeekday(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          Text(
            '${day.day}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.today,
  });

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int weekCount = habit.completionsInLast7(today);
    final int streak = habit.streakFor(today);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.secondaryContainer,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$weekCount/7',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: weekCount / 7,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Icon(
                  streak > 0
                      ? Icons.local_fire_department
                      : Icons.eco_outlined,
                  size: 16,
                  color: streak > 0 ? scheme.primary : scheme.outline,
                ),
                Text(
                  streak == 0
                      ? 'No streak yet'
                      : streak == 1
                          ? '1 day streak'
                          : '$streak day streak',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.insights_outlined,
                size: 48,
                color: scheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Nothing to chart yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit and your weekly rhythm will show up here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add),
              label: const Text('Add a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
