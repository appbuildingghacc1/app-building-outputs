import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.tracker,
    required this.onOpenToday,
  });

  final HabitTracker tracker;
  final VoidCallback onOpenToday;

  Future<void> _addHabit(BuildContext context) async {
    final bool? added = await showHabitEditorSheet(context, tracker: tracker);
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Habit added to your daily checklist.'),
            action: SnackBarAction(
              label: 'Open today',
              onPressed: onOpenToday,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool hasHabits = tracker.hasHabits;
    final int completionPercent = (tracker.weekCompletionRate * 100).round();
    final int bestStreak = tracker.bestCurrentStreak;
    final int perfectDays = tracker.perfectDaysThisWeek;
    final int checkIns = tracker.checksThisWeek;

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar(
          title: PageTitle('Progress'),
          titleSpacing: 0,
          pinned: true,
          toolbarHeight: 68,
        ),
        SliverToBoxAdapter(
          child: PageContent(
            children: <Widget>[
              Text(
                'A week in motion',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A clear look at how your daily checklist is going over the last seven days.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (!hasHabits)
                EmptyStateCard(
                  icon: Icons.insights_rounded,
                  title: 'Your progress starts here',
                  message:
                      'Add a habit and check in each day. You will see your week take shape.',
                  actionLabel: 'Add a habit',
                  actionIcon: Icons.add_rounded,
                  onAction: () => _addHabit(context),
                )
              else ...<Widget>[
                _StatsGrid(
                  completionPercent: completionPercent,
                  bestStreak: bestStreak,
                  perfectDays: perfectDays,
                  checkIns: checkIns,
                ),
                const SizedBox(height: 16),
                _WeeklyChartCard(tracker: tracker),
                const SizedBox(height: 16),
                _HabitConsistencyCard(tracker: tracker),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Open today\'s checklist',
                  icon: Icons.today_rounded,
                  onPressed: onOpenToday,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.completionPercent,
    required this.bestStreak,
    required this.perfectDays,
    required this.checkIns,
  });

  final int completionPercent;
  final int bestStreak;
  final int perfectDays;
  final int checkIns;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  icon: Icons.donut_large_rounded,
                  iconBackground: scheme.primaryContainer,
                  iconForeground: scheme.onPrimaryContainer,
                  value: '$completionPercent%',
                  label: 'Completion this week',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  iconBackground: scheme.secondaryContainer,
                  iconForeground: scheme.onSecondaryContainer,
                  value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                  label: 'Best active streak',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  icon: Icons.auto_awesome_rounded,
                  iconBackground: scheme.tertiaryContainer,
                  iconForeground: scheme.onTertiaryContainer,
                  value: '$perfectDays',
                  label: 'Perfect days',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.task_alt_rounded,
                  iconBackground: scheme.surfaceContainerHighest,
                  iconForeground: scheme.onSurface,
                  value: '$checkIns',
                  label: 'Check-ins logged',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: iconForeground),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Daily check-ins',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Habits completed each day',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final DateTime day in tracker.lastSevenDays)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _ChartBar(
                        day: day,
                        completed: tracker.completedOn(day),
                        total: tracker.totalOn(day),
                        isToday: isSameDay(day, tracker.today),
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

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.day,
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int completed;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : completed / total;
    final String status =
        total == 0 ? 'No habits scheduled' : '$completed of $total habits done';

    return Semantics(
      label: '${weekdayLong(day)}${isToday ? ' (today)' : ''}: $status.',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Text(
            '$completed',
            style: theme.textTheme.labelMedium?.copyWith(
              color: completed > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double targetHeight = ratio == 0
                    ? 6
                    : (constraints.maxHeight * ratio).clamp(
                        6,
                        constraints.maxHeight,
                      );
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: 0.58,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: targetHeight),
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        double height,
                        Widget? child,
                      ) {
                        return Container(
                          height: height,
                          decoration: BoxDecoration(
                            color: ratio == 0
                                ? scheme.surfaceContainerHighest
                                : isToday
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.68),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayLetter(day),
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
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

class _HabitConsistencyCard extends StatelessWidget {
  const _HabitConsistencyCard({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> sorted = List<Habit>.of(tracker.habits)
      ..sort((Habit a, Habit b) {
        final int byChecks =
            tracker.checksLastSeven(b).compareTo(tracker.checksLastSeven(a));
        if (byChecks != 0) {
          return byChecks;
        }
        return a.name.compareTo(b.name);
      });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Habit consistency',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Check-ins for each habit over the last seven days',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < sorted.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 18),
            _HabitConsistencyRow(
              habit: sorted[i],
              checks: tracker.checksLastSeven(sorted[i]),
              slots: tracker.scheduledSlotsLastSeven(sorted[i]),
              streak: tracker.currentStreak(sorted[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({
    required this.habit,
    required this.checks,
    required this.slots,
    required this.streak,
  });

  final Habit habit;
  final int checks;
  final int slots;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final Color accentContainer = habit.accent.container(brightness);
    final Color accentOn = habit.accent.onContainer(brightness);
    final double ratio = slots == 0 ? 0 : checks / slots;
    final String streakText = streak == 0
        ? ''
        : streak == 1
            ? ' · 1-day streak'
            : ' · $streak-day streak';
    final String statusText = checks == 0
        ? 'No check-ins this week$streakText'
        : '$checks of $slots days checked in$streakText';

    return Semantics(
      label: '${habit.name}. $statusText.',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.icon, size: 22, color: accentOn),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 460),
                    curve: Curves.easeOutCubic,
                    builder: (
                      BuildContext context,
                      double value,
                      Widget? child,
                    ) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 7,
                        color: accentOn,
                        backgroundColor: scheme.surfaceContainerHighest,
                      );
                    },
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
