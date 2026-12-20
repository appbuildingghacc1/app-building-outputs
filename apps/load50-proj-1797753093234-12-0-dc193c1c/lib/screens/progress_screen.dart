import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_helpers.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/habit_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddHabit(BuildContext context) async {
    HapticFeedback.selectionClick();
    final result = await HabitSheet.show(context, store: store);
    if (result != null && context.mounted) {
      showAppSnackBar(context, result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            key: const PageStorageKey<String>('progress-scroll'),
            slivers: <Widget>[
              SliverAppBar.large(
                expandedHeight: largeAppBarHeight(context),
                title: const Text('Progress'),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: EmptyState(
                    emoji: '📈',
                    title: 'Your progress will show up here',
                    message:
                        'Add a habit and start checking things off. Your streak and weekly rhythm will grow from there.',
                    action: FilledButton.icon(
                      onPressed: () => _openAddHabit(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add your first habit'),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final week = store.lastDays(7);
        final weeklyCompleted = week.fold<int>(
          0,
          (sum, day) => sum + day.completed,
        );
        final weeklyExpected = week.fold<int>(
          0,
          (sum, day) => sum + day.expected,
        );
        final streak = store.currentStreak;
        final best = store.bestStreak;

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              expandedHeight: largeAppBarHeight(context),
              title: const Text('Progress'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          label: 'Current streak',
                          value: streak,
                          icon: Icons.local_fire_department_rounded,
                          tint: scheme.tertiaryContainer,
                          onTint: scheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Best streak',
                          value: best,
                          icon: Icons.emoji_events_rounded,
                          tint: scheme.secondaryContainer,
                          onTint: scheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _WeekCard(
                    days: week,
                    completed: weeklyCompleted,
                    expected: weeklyExpected,
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      'Habit consistency',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your check-in rate for each habit, up to the last 30 days.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ConsistencyCard(store: store, habits: habits),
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
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.onTint,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color tint;
  final Color onTint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit = value == 1 ? 'day' : 'days';
    return Semantics(
      container: true,
      label: '$label: $value $unit',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration:
                        BoxDecoration(color: tint, shape: BoxShape.circle),
                    child: Icon(icon, size: 20, color: onTint),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: '$value',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.days,
    required this.completed,
    required this.expected,
  });

  final List<DaySummary> days;
  final int completed;
  final int expected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final range =
        '${shortDate(days.first.date)} to ${shortDate(days.last.date)}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('This week', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      range,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completed of $expected',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160 + (scale - 1) * 30,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _WeekBar(
                      day: days[i],
                      isToday: i == days.length - 1,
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

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.day, required this.isToday});

  final DaySummary day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label =
        '${weekdayName(day.date)}, ${shortDate(day.date)}: ${day.completed} of ${day.expected} habits';
    final barColor = day.completed == 0
        ? scheme.surfaceContainerHighest
        : day.isPerfect
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.45);
    final countLabel =
        day.expected == 0 ? '-' : '${day.completed}/${day.expected}';

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxHeight = constraints.maxHeight;
                  final double target;
                  if (maxHeight <= 6.0) {
                    target = maxHeight;
                  } else if (day.expected == 0) {
                    target = 6.0;
                  } else {
                    target = (maxHeight * day.ratio)
                        .clamp(6.0, maxHeight)
                        .toDouble();
                  }
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: target),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutCubic,
                      builder: (context, height, _) {
                        return Container(
                          width: 24,
                          height: height,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(8),
                            border: isToday
                                ? Border.all(color: scheme.primary, width: 2)
                                : day.completed == 0
                                    ? Border.all(color: scheme.outlineVariant)
                                    : null,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              shortWeekday(day.date),
              style: theme.textTheme.labelLarge?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                countLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.store, required this.habits});

  final HabitStore store;
  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < habits.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            _ConsistencyRow(
              habit: habits[i],
              stats: store.consistencyFor(habits[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({required this.habit, required this.stats});

  final Habit habit;
  final HabitConsistency stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.of(habit.colorIndex);
    final accentBackground = accent.withValues(
      alpha: scheme.brightness == Brightness.light ? 0.14 : 0.26,
    );
    final percent = (stats.ratio * 100).round();
    final dayWord = stats.expected == 1 ? 'day' : 'days';

    return Semantics(
      container: true,
      label:
          '${habit.name}: $percent percent, ${stats.completed} of ${stats.expected} $dayWord',
      child: ExcludeSemantics(
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                habit.emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 22, height: 1.1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: stats.ratio),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          color: scheme.primary,
                          backgroundColor: scheme.surfaceContainerHighest,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${stats.completed} of ${stats.expected} $dayWord',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
