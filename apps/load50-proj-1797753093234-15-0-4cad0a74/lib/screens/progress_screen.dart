import 'package:flutter/material.dart';

import '../habit_scope.dart';
import '../habit_store.dart';
import '../models.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final hasHabits = store.habits.isNotEmpty;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          if (!hasHabits)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'No progress to show yet',
                    message:
                        'Add a habit and check it off to see your weekly rhythm here.',
                    actionLabel: 'Add a habit',
                    onAction: () => addHabitFlow(context),
                  ),
                ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(child: _SummaryGrid(store: store)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(child: _WeeklyCard(store: store)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Habit consistency',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: _ConsistencyCard(store: store),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              sliver: SliverToBoxAdapter(
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => addHabitFlow(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat({
    required this.label,
    required this.value,
    required this.supporting,
  });

  final String label;
  final String value;
  final String supporting;
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _Stat(
        label: 'Done today',
        value: '${store.completedToday}/${store.totalToday}',
        supporting: 'habits done',
      ),
      _Stat(
        label: 'This week',
        value: '${(store.weeklyProgress * 100).round()}%',
        supporting: '${store.weeklyDone}/${store.weeklyGoal} done',
      ),
      _Stat(
        label: 'Best streak',
        value: '${store.bestStreak}',
        supporting: store.bestStreak == 1 ? 'day in a row' : 'days in a row',
      ),
      _Stat(
        label: 'Habits',
        value: '${store.habits.length}',
        supporting: 'in your routine',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 280) {
          return Column(
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                _StatCard(stat: stats[i]),
              ],
            ],
          );
        }
        return Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _StatCard(stat: stats[0])),
                  const SizedBox(width: 16),
                  Expanded(child: _StatCard(stat: stats[1])),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _StatCard(stat: stats[2])),
                  const SizedBox(width: 16),
                  Expanded(child: _StatCard(stat: stats[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              stat.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              stat.value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              stat.supporting,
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

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = store.lastSevenDays();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${store.weeklyDone} of ${store.weeklyGoal}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in days) Expanded(child: _DayBar(day: day)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day});

  final DaySummary day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = day.ratio.clamp(0.0, 1.0).toDouble();
    final barColor = ratio >= 1.0
        ? scheme.primary
        : ratio > 0
            ? scheme.primary.withValues(alpha: 0.55)
            : scheme.outlineVariant;
    final barHeight = ratio == 0 ? 6.0 : 88.0 * ratio;
    final weekday = weekdayShort(day.date);

    return Semantics(
      label:
          '${day.isToday ? 'Today, ' : ''}$weekday: ${day.completed} of ${day.total} habits done',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${day.completed}/${day.total}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 88,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: 22,
                height: barHeight,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                    bottom: Radius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekday,
            maxLines: 1,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
              color: day.isToday ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final habits = store.habits;

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < habits.length; i++) ...[
            if (i > 0) const Divider(indent: 72, endIndent: 16),
            _ConsistencyRow(habit: habits[i], store: store),
          ],
        ],
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = store.doneInLastSeven(habit);
    final ratio = (done / 7).clamp(0.0, 1.0).toDouble();
    final percent = (ratio * 100).round();

    return Semantics(
      label: '${habit.name}: $done of 7 days done, $percent percent',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            EmojiBadge(
              emoji: habit.emoji,
              colorValue: habit.colorValue,
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$percent%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: ratio),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$done of 7 days done',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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
