import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_helpers.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(Habit habit) {
    final wasCompleted = habit.isCompletedOn(store.today);
    store.toggleToday(habit.id);
    if (wasCompleted) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final now = DateTime.now();
        final habits = store.habits;
        final totalHabits = habits.length;
        final doneHabits = store.completedCountToday;
        final totalMinutes = store.totalMinutes;
        final doneMinutes = store.completedMinutesToday;
        final progress = store.todayProgress;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar.large(
                pinned: true,
                title: Text('Today'),
              ),
              if (habits.isEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _DateHeader(now: now),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.playlist_add_check_circle_outlined,
                    title: 'A fresh page',
                    message:
                        'Add one small habit and it will appear on your daily checklist. You can change it at any time.',
                    actionLabel: 'Create your first habit',
                    onAction: () => showHabitSheet(context, store),
                  ),
                ),
              ] else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList.list(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _DateHeader(now: now),
                      ),
                      const SizedBox(height: 16),
                      _ResetSummary(
                        doneMinutes: doneMinutes,
                        totalMinutes: totalMinutes,
                        doneHabits: doneHabits,
                        totalHabits: totalHabits,
                        progress: progress,
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Daily checklist',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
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
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$doneHabits of $totalHabits done',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitCard(
                            habit: habit,
                            completed: habit.isCompletedOn(store.today),
                            onToggle: () => _toggleHabit(habit),
                          ),
                        ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () => showHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting(now),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                longDate(now),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResetSummary extends StatelessWidget {
  const _ResetSummary({
    required this.doneMinutes,
    required this.totalMinutes,
    required this.doneHabits,
    required this.totalHabits,
    required this.progress,
  });

  final int doneMinutes;
  final int totalMinutes;
  final int doneHabits;
  final int totalHabits;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final isComplete = totalMinutes > 0 && doneMinutes >= totalMinutes;

    final background =
        isComplete ? semantic.successContainer : scheme.surfaceContainerLow;
    final foreground =
        isComplete ? semantic.onSuccessContainer : scheme.onSurface;
    final accent = isComplete ? semantic.success : scheme.primary;

    final String message;
    if (isComplete) {
      message = 'You made room for yourself today. Carry that calm with you.';
    } else if (doneMinutes == 0) {
      message = 'A few quiet minutes is a good place to start.';
    } else {
      message = 'Nice start. Keep the pause going at your own pace.';
    }

    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isComplete
                            ? Icons.eco_rounded
                            : Icons.spa_outlined,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          "TODAY'S RESET",
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isComplete
                        ? 'Reset complete'
                        : '$doneMinutes of $totalMinutes minutes',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground.withValues(alpha: 0.78),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: foreground.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 16,
                          color: foreground,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '$doneHabits of $totalHabits habits',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ProgressRing(
              progress: progress,
              color: accent,
              trackColor: foreground.withValues(alpha: 0.12),
              child: Text(
                '${(progress.clamp(0.0, 1.0) * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
