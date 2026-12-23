import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Progress starts with a check',
                  message:
                      'Add your first habit and mark it done today. Your weekly rhythm will show up here.',
                  action: FilledButton.icon(
                    key: const Key('empty-add-habit-from-progress'),
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                sliver: SliverList.list(
                  children: [
                    Text(
                      'Your week at a glance',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A clear view of the last seven days and the habits behind them.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _WeeklyOverviewCard(store: store),
                    const SizedBox(height: 20),
                    _WeeklyBarsCard(store: store),
                    const SizedBox(height: 26),
                    Text(
                      'By habit',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _HabitBreakdownCard(store: store),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('new-habit-from-progress'),
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final rate = store.weeklyCompletionRate;
    final percent = (rate * 100).round();
    final bestStreak = store.bestCurrentStreak;
    final supportive = rate == 0
        ? 'Complete a habit today to start your trend.'
        : rate >= 0.8
            ? 'A strong week. Keep noticing what works.'
            : 'Consistency is built one day at a time.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'This week',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.calendar_view_week_rounded, size: 20, color: foreground),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$percent%',
            style: theme.textTheme.displaySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'of daily habits completed in the last 7 days',
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
          const SizedBox(height: 10),
          Text(
            supportive,
            style: theme.textTheme.bodySmall?.copyWith(color: foreground),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _OverviewStat(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Best streak',
                  value: bestStreak == 0
                      ? 'None yet'
                      : '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                  color: foreground,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: foreground.withValues(alpha: 0.22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _OverviewStat(
                  icon: Icons.today_rounded,
                  label: 'Today',
                  value: '${store.todayCompleted}/${store.totalHabits}',
                  color: foreground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _WeeklyBarsCard extends StatelessWidget {
  const _WeeklyBarsCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Each bar shows the share of habits completed that day.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in store.lastSevenDays)
                    Expanded(
                      child: _DayBar(
                        day: day,
                        isToday: _isSameDay(day, store.today),
                        completed: store.completedOn(day),
                        total: store.totalHabits,
                        rate: store.completionRateOn(day),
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
    required this.isToday,
    required this.completed,
    required this.total,
    required this.rate,
  });

  final DateTime day;
  final bool isToday;
  final int completed;
  final int total;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasProgress = rate > 0;
    final label = _weekdayName(day);

    return Semantics(
      label:
          '$label${isToday ? ', today' : ''}: $completed of $total habits completed',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final height = hasProgress
                        ? (constraints.maxHeight * rate).clamp(8.0, constraints.maxHeight)
                        : 4.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        width: isToday ? 26 : 20,
                        height: height,
                        decoration: BoxDecoration(
                          color: hasProgress ? scheme.primary : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _weekdayLetter(day),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: isToday ? scheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final habits = store.habits;

    return Card(
      child: Column(
        children: [
          for (var index = 0; index < habits.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            _HabitBreakdownRow(
              habit: habits[index],
              completedDays: store.completedDaysInLastSeven(habits[index]),
              streak: store.currentStreak(habits[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitBreakdownRow extends StatelessWidget {
  const _HabitBreakdownRow({
    required this.habit,
    required this.completedDays,
    required this.streak,
  });

  final Habit habit;
  final int completedDays;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.semantic;
    final streakText = formatStreak(streak);
    final detail = '$completedDays of 7 days · $streakText';
    final allSeven = completedDays == 7;

    return Semantics(
      label: '${habit.name}: $detail.',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      habit.icon,
                      size: 20,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onSurface,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          detail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: completedDays / 7,
                  minHeight: 7,
                  color: allSeven ? semantic.success : scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _weekdayLetter(DateTime day) {
  const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return letters[day.weekday - 1];
}

String _weekdayName(DateTime day) {
  const names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[day.weekday - 1];
}
