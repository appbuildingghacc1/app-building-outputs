import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final texts = context.texts;
          final habits = store.habits;

          if (habits.isEmpty) {
            return EmptyState(
              icon: Icons.insights_rounded,
              title: 'Nothing to track yet',
              message:
                  'Add a habit and your weekly progress and streaks will show '
                  'up here.',
              actionLabel: 'Add a habit',
              onAction: () => showHabitEditor(context, store),
            );
          }

          final week = store.lastDays(7);
          final weekDone = week.fold<int>(0, (sum, day) => sum + day.done);
          final weekTotal = week.fold<int>(0, (sum, day) => sum + day.total);
          final weekPercent =
              weekTotal == 0 ? 0 : ((weekDone / weekTotal) * 100).round();
          final ranked = [...habits]..sort(
              (a, b) =>
                  store.currentStreak(b).compareTo(store.currentStreak(a)),
            );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'This week',
                style: texts.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _WeeklySummaryCard(
                days: week,
                today: store.today,
                percent: weekPercent,
                done: weekDone,
                total: weekTotal,
              ),
              const SizedBox(height: 24),
              Text(
                'Streaks',
                style: texts.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (final habit in ranked)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _StreakRow(
                    habit: habit,
                    streak: store.currentStreak(habit),
                    best: store.bestStreak(habit),
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                'All time',
                style: texts.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StatTile(
                      value: '${store.totalCheckIns}',
                      label: 'Total check-ins',
                      icon: Icons.task_alt_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      value: '${store.bestStreakOverall}',
                      label: 'Best streak',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => showHabitEditor(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add another habit'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.days,
    required this.today,
    required this.percent,
    required this.done,
    required this.total,
  });

  final List<DayProgress> days;
  final DateTime today;
  final int percent;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last 7 days',
            style: texts.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$percent%',
            style: texts.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$done of $total check-ins',
            style: texts.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 168,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: Semantics(
                      label:
                          '${weekdayNames[day.date.weekday - 1]}: ${day.done} '
                          'of ${day.total} habits done',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _DayBar(day: day, today: today),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bar height shows the share of habits checked each day. '
                  'Today is outlined.',
                  style: texts.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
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
  const _DayBar({required this.day, required this.today});

  final DayProgress day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;
    final isToday = dateKey(day.date) == dateKey(today);
    final ratio = day.ratio;

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height =
                  constraints.maxHeight * (0.06 + 0.94 * ratio);
              return Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 18,
                  height: height,
                  decoration: BoxDecoration(
                    color: ratio == 0
                        ? scheme.surfaceContainerHighest
                        : isToday
                            ? scheme.primary
                            : scheme.primary.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: isToday
                        ? Border.all(color: scheme.onSurface, width: 2)
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          weekdayInitial(day.date),
          style: texts.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color:
                isToday ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.habit,
    required this.streak,
    required this.best,
  });

  final Habit habit;
  final int streak;
  final int best;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;
    final habitColor = Color(habit.colorValue);

    return Semantics(
      label: '${habit.name}. $streak-day streak. Best $best days.',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: habitColor.withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: texts.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Best $best days',
                    style: texts.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: streak > 0 ? scheme.tertiary : scheme.outline,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$streak',
                    style: texts.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: texts.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: texts.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
