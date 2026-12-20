import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final now = DateTime.now();
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Progress starts with one check-in',
                      message:
                          'Add a habit, check it off each day, and watch your weekly rhythm take shape.',
                      actionLabel: 'Add your first habit',
                      actionIcon: Icons.add_rounded,
                      onAction: onAddHabit,
                    )
                  else ...[
                    _WeeklySummaryCard(store: store, now: now),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      title: 'Daily rhythm',
                      subtitle: 'How each of the last seven days went.',
                    ),
                    const SizedBox(height: 12),
                    _WeekChartCard(store: store, now: now),
                    const SizedBox(height: 24),
                    _SectionTitle(
                      title: 'Habit by habit',
                      subtitle: 'Check-ins completed in the last seven days.',
                    ),
                    const SizedBox(height: 12),
                    _HabitBreakdownCard(store: store, now: now),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onOpenToday,
                        style: AppButtonStyles.primary(context),
                        icon: const Icon(Icons.checklist_rounded),
                        label: const Text("Open today's checklist"),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({required this.store, required this.now});

  final HabitStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rate = store.weeklyCompletionRate(now);
    final completed = store.weeklyCheckIns(now);
    final possible = store.weeklyPossibleCheckIns();
    final percent = '${(rate * 100).round()}%';
    final completedToday = store.completedToday(now);
    final totalHabits = store.habits.length;
    final best = store.bestOverallStreak;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This week',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      percent,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completed of $possible check-ins complete',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                progress: rate,
                centerLabel: '$completed/$possible',
                size: 88,
                strokeWidth: 9,
                semanticsLabel: 'Weekly completion',
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Best streak',
                  value: '$best ${best == 1 ? 'day' : 'days'}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.today_rounded,
                  label: 'Today',
                  value: '$completedToday of $totalHabits',
                ),
              ),
            ],
          ),
        ],
      ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.store, required this.now});

  final HabitStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = store.lastSevenDays(now);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Check-ins by day',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Each bar shows the share of habits completed.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 164,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _DayBar(
                        day: days[i],
                        isToday: i == days.length - 1,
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
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = day.ratio.clamp(0.0, 1.0).toDouble();
    final hasProgress = day.completed > 0;
    final barColor = hasProgress
        ? (isToday || ratio >= 1
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.55))
        : scheme.surfaceContainerHighest;
    final label = '${day.completed} of ${day.total} completed';

    return Semantics(
      label: '${weekdayShort(day.date)}. $label',
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: 20,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.completed}/${day.total}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: hasProgress
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final available = constraints.maxHeight;
                  final height = hasProgress
                      ? (available * ratio).clamp(10.0, available).toDouble()
                      : 6.0;
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: 22,
                      height: height,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(12),
                        border: hasProgress
                            ? null
                            : Border.all(
                                color: scheme.outlineVariant
                                    .withValues(alpha: 0.7),
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(
              weekdayInitial(day.date),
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

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({required this.store, required this.now});

  final HabitStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final start = addDays(dateOnly(now), -6);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < store.habits.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _HabitWeekRow(
              habit: store.habits[i],
              completed: store.habits[i].completionsInRange(start, 7),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitWeekRow extends StatelessWidget {
  const _HabitWeekRow({required this.habit, required this.completed});

  final Habit habit;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.accentOn(habit.color, theme.brightness);
    final ratio = (completed / 7).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: HabitPalette.tint(habit.color, theme.brightness),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.icon, color: accent, size: 24),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed of 7',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: accent,
                    semanticsLabel: '${habit.name} weekly completion',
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
