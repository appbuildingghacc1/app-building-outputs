import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = store.today;
    final habits = store.habits;
    final total = habits.length;
    final done = store.completedTodayCount;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Stress 70')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(_greeting(DateTime.now().hour),
                        style: textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      formatLongDate(today),
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (total == 0)
                      const EmptyStateCard(
                        icon: Icons.spa_outlined,
                        title: 'A clear page',
                        message:
                            'Add one small habit and it will wait for you here each day.',
                      )
                    else ...[
                      _DailyProgressCard(
                        done: done,
                        total: total,
                        progress: store.todayProgress,
                        allDone: store.allDoneToday,
                      ),
                      const SizedBox(height: 24),
                      SectionHeader(
                        title: 'Daily checklist',
                        trailing: '$done of $total',
                      ),
                      const SizedBox(height: 16),
                      if (store.allDoneToday) ...[
                        const _AllDoneBanner(),
                        const SizedBox(height: 16),
                      ],
                      for (var index = 0; index < habits.length; index++) ...[
                        _TodayHabitTile(
                          habit: habits[index],
                          done: habits[index].isDoneOn(today),
                          allDone: store.allDoneToday,
                          onTap: () => _toggle(habits[index]),
                        ),
                        if (index != habits.length - 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
        PrimaryActionBar(
          child: FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ),
      ],
    );
  }

  void _toggle(Habit habit) {
    final wasDone = habit.isDoneOn(store.today);
    store.toggleHabit(habit.id);
    if (!wasDone && store.allDoneToday) {
      unawaited(HapticFeedback.mediumImpact());
    } else {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  String _greeting(int hour) {
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    final status = allDone
        ? 'Every box is checked. Enjoy the pause.'
        : done == 0
            ? 'Pick one small thing to begin.'
            : 'Small steps are adding up. Keep it gentle.';

    return Semantics(
      container: true,
      label: 'Daily progress',
      value: '$done of $total habits done, $percent percent',
      child: ExcludeSemantics(
        child: SurfaceCard(
          color: scheme.surfaceContainerHigh,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY\'S RHYTHM',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('$done of $total done',
                        style: textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      status,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(value: progress, size: 88, strokeWidth: 9),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      color: palette.successContainer,
      borderColor: palette.success.withValues(alpha: 0.3),
      radius: 16,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: palette.onSuccessContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All done for today. Let the rest of the day feel lighter.',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSuccessContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    required this.habit,
    required this.done,
    required this.allDone,
    required this.onTap,
  });

  final Habit habit;
  final bool done;
  final bool allDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final background = done
        ? Color.lerp(scheme.surfaceContainerLow, scheme.primaryContainer, 0.5)!
        : scheme.surfaceContainerLow;
    final border = done
        ? scheme.primary.withValues(alpha: 0.35)
        : scheme.outlineVariant.withValues(alpha: 0.5);
    final checkBackground =
        done ? (allDone ? palette.success : scheme.primary) : Colors.transparent;
    final checkIconColor =
        done ? (allDone ? palette.onSuccess : scheme.onPrimary) : Colors.transparent;
    final checkBorderColor =
        done ? (allDone ? palette.success : scheme.primary) : scheme.outline;

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${habit.detail}. ${done ? 'Done' : 'Not done'}',
      hint: done
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    HabitBadge(icon: habit.icon, color: habit.color),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            style: textTheme.titleMedium!.copyWith(
                              color: scheme.onSurface,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: scheme.onSurfaceVariant,
                              decorationThickness: 1.5,
                            ),
                            child: Text(
                              habit.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            habit.detail,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: checkBackground,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: checkBorderColor,
                          width: 2,
                        ),
                      ),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              size: 22,
                              color: checkIconColor,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
