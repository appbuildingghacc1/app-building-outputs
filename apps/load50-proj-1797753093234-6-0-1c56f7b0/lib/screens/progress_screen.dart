import 'package:flutter/material.dart';

import '../state/habit_controller.dart';
import '../state/habit_scope.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final controller = HabitScope.of(context);

    if (controller.habits.isEmpty) {
      return CustomScrollView(
        key: const PageStorageKey<String>('progress-scroll'),
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                Text(
                  'A calm look at your last 7 days.',
                  style: texts.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 20),
                EmptyStateCard(
                  icon: Icons.insights_rounded,
                  title: 'Your progress shows up here',
                  message:
                      'Add a habit and start checking things off. Over time '
                      'you will see your weekly rhythm and best streaks.',
                  action: FilledButton.icon(
                    onPressed: () => showHabitEditor(context, controller),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add your first habit'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final last7 = controller.lastDays(7);
    final prior7 = controller.windowEnding(addDays(controller.today, -7), 7);
    final rate = controller.completionRate(last7);
    final priorScheduled = prior7.fold<int>(
      0,
      (sum, day) => sum + day.scheduled,
    );
    final priorRate = controller.completionRate(prior7);
    final deltaPoints = ((rate - priorRate) * 100).round();
    final completed = controller.totalCheckIns(last7);
    final scheduled = last7.fold<int>(0, (sum, day) => sum + day.scheduled);
    final perfectDays = controller.perfectDayCount(last7);
    final bestStreak = controller.bestStreakOverall();
    final habitProgress = controller.habitProgressLastDays(7);

    final String headline;
    if (rate >= 0.85) {
      headline = 'Strong rhythm';
    } else if (rate >= 0.6) {
      headline = 'Building momentum';
    } else if (rate > 0) {
      headline = 'Finding your pace';
    } else {
      headline = 'Ready when you are';
    }

    final String trendText;
    final IconData trendIcon;
    if (priorScheduled == 0) {
      trendText = 'Your first week of progress';
      trendIcon = Icons.auto_graph_rounded;
    } else if (deltaPoints > 0) {
      trendText = 'Up $deltaPoints points from the prior week';
      trendIcon = Icons.trending_up_rounded;
    } else if (deltaPoints < 0) {
      trendText = '${deltaPoints.abs()} points below the prior week';
      trendIcon = Icons.trending_down_rounded;
    } else {
      trendText = 'Same pace as the prior week';
      trendIcon = Icons.trending_flat_rounded;
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'A calm look at your last 7 days.',
                style: texts.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 20),
              _SevenDayHero(
                headline: headline,
                completed: completed,
                scheduled: scheduled,
                rate: rate,
                trendText: trendText,
                trendIcon: trendIcon,
              ),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Daily rhythm',
                trailing: 'Last 7 days',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                child: _WeekBarChart(snapshots: last7, today: controller.today),
              ),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Week in numbers',
                trailing: 'Last 7 days',
              ),
              const SizedBox(height: 12),
              _StatsGrid(
                stats: [
                  _StatData(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: context.semanticColors.streak,
                    iconBackground: context.semanticColors.streakContainer,
                    value: '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                    label: 'Best streak',
                  ),
                  _StatData(
                    icon: Icons.verified_rounded,
                    iconColor: context.semanticColors.success,
                    iconBackground: context.semanticColors.successContainer,
                    value: '$perfectDays',
                    label: 'Perfect days',
                  ),
                  _StatData(
                    icon: Icons.done_all_rounded,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    value: '$completed',
                    label: 'Check-ins',
                  ),
                  _StatData(
                    icon: Icons.loop_rounded,
                    iconColor: colors.tertiary,
                    iconBackground: colors.tertiaryContainer,
                    value: '${controller.habits.length}',
                    label: 'Active habits',
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const SectionHeader(
                title: 'Habit consistency',
                trailing: 'Last 7 days',
              ),
              const SizedBox(height: 12),
              for (final progress in habitProgress)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _HabitConsistencyCard(progress: progress),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitEditor(context, controller),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Only scheduled days are counted. Today is still in progress.',
                textAlign: TextAlign.center,
                style: texts.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SevenDayHero extends StatelessWidget {
  const _SevenDayHero({
    required this.headline,
    required this.completed,
    required this.scheduled,
    required this.rate,
    required this.trendText,
    required this.trendIcon,
  });

  final String headline;
  final int completed;
  final int scheduled;
  final double rate;
  final String trendText;
  final IconData trendIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final percentage = (rate * 100).round();
    final ring = DayProgressRing(
      value: rate,
      color: colors.primary,
      trackColor: colors.onPrimaryContainer.withValues(alpha: 0.14),
      textColor: colors.onPrimaryContainer,
      size: 104,
      semanticsLabel:
          '$completed of $scheduled check-ins completed, $percentage percent',
    );
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_view_week_rounded,
              size: 18,
              color: colors.onPrimaryContainer,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'SEVEN-DAY PACE',
                style: texts.labelMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          headline,
          style: texts.headlineSmall?.copyWith(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$completed of $scheduled check-ins completed',
          style: texts.bodyMedium?.copyWith(
            color: colors.onPrimaryContainer.withValues(alpha: 0.88),
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: colors.onPrimaryContainer.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(trendIcon, size: 18, color: colors.onPrimaryContainer),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  trendText,
                  style: texts.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useStacked =
              MediaQuery.textScalerOf(context).scale(1) > 1.25 ||
              constraints.maxWidth < 320;
          if (useStacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [ring, const SizedBox(height: 16), copy],
            );
          }
          return Row(
            children: [
              ring,
              const SizedBox(width: 18),
              Expanded(child: copy),
            ],
          );
        },
      ),
    );
  }
}

class _WeekBarChart extends StatelessWidget {
  const _WeekBarChart({required this.snapshots, required this.today});

  final List<DaySnapshot> snapshots;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final semantic = context.semanticColors;
    final trackColor = colors.surfaceContainerHighest.withValues(alpha: 0.8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 124,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final snapshot in snapshots)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _ChartBar(
                      snapshot: snapshot,
                      trackColor: trackColor,
                      barColor: snapshot.completed == 0
                          ? colors.outlineVariant
                          : (snapshot.isPerfect
                                ? semantic.success
                                : colors.primary),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final snapshot in snapshots)
              Expanded(
                child: Semantics(
                  label:
                      '${weekdayLong(snapshot.date.weekday)}, '
                      '${monthLong(snapshot.date.month)} ${snapshot.date.day}: '
                      '${snapshot.scheduled == 0 ? 'no habits scheduled' : '${snapshot.completed} of ${snapshot.scheduled} habits complete'}',
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        Text(
                          weekdayInitial(snapshot.date.weekday),
                          style: texts.labelMedium?.copyWith(
                            color: isSameDate(snapshot.date, today)
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            snapshot.scheduled == 0
                                ? '0/0'
                                : '${snapshot.completed}/${snapshot.scheduled}',
                            style: texts.labelSmall?.copyWith(
                              color: isSameDate(snapshot.date, today)
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _LegendDot(color: semantic.success, label: 'Perfect day'),
            _LegendDot(color: colors.primary, label: 'Some done'),
          ],
        ),
      ],
    );
  }
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.snapshot,
    required this.trackColor,
    required this.barColor,
  });

  final DaySnapshot snapshot;
  final Color trackColor;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ratio = snapshot.ratio.clamp(0.0, 1.0);
          final targetHeight =
              snapshot.completed == 0 || snapshot.scheduled == 0
              ? 4.0
              : (constraints.maxHeight * ratio).clamp(
                  8.0,
                  constraints.maxHeight,
                );
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 18,
                height: constraints.maxHeight,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                width: 18,
                height: targetHeight,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatData {
  const _StatData({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String value;
  final String label;
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final List<_StatData> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final singleColumn =
            MediaQuery.textScalerOf(context).scale(1) > 1.6 ||
            constraints.maxWidth < 280;
        final cardWidth = singleColumn
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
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
    final colors = context.colors;
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: data.iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(data.icon, size: 22, color: data.iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            data.value,
            style: texts.headlineSmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            data.label,
            style: texts.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitConsistencyCard extends StatelessWidget {
  const _HabitConsistencyCard({required this.progress});

  final HabitWindowProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final habit = progress.habit;
    final percentage = (progress.ratio * 100).round();
    final barColor = habitForeground(habit.color, Theme.of(context).brightness);
    final summary = progress.scheduled == 0
        ? 'No days scheduled in this window'
        : '${progress.completed} of ${progress.scheduled} check-ins';
    final semantics = progress.scheduled == 0
        ? '${habit.name}: no days scheduled in the last 7 days'
        : '${habit.name}: ${progress.completed} of ${progress.scheduled} check-ins complete, $percentage percent';

    return Semantics(
      label: semantics,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HabitIconBadge(
                    icon: habit.icon,
                    color: habit.color,
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: texts.titleMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary,
                          style: texts.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$percentage%',
                    style: texts.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress.ratio),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: colors.surfaceContainerHighest,
                    color: barColor,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
