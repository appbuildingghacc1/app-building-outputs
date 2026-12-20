import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../models.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final total = store.totalToday;
    final done = store.completedToday;
    final progress = store.todayProgress;
    final hasHabits = total > 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Today')),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Text(
                formatFullDate(store.today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (hasHabits)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              sliver: SliverToBoxAdapter(
                child: _DailyProgressCard(
                  done: done,
                  total: total,
                  progress: progress,
                ),
              ),
            ),
          if (hasHabits)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
          if (hasHabits)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      total == 1 ? '1 habit' : '$total habits',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (habits.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              sliver: SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Your checklist is clear',
                  message:
                      'Add a habit and start building a small daily routine.',
                  actionLabel: 'Add your first habit',
                  onAction: () => addHabitFlow(context),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: habits.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  return HabitCard(
                    habit: habit,
                    done: store.isDone(habit, store.today),
                    streak: store.currentStreak(habit),
                    onToggle: () {
                      HapticFeedback.lightImpact();
                      store.toggleToday(habit);
                    },
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  String get _message {
    if (done >= total) {
      return 'All checked off. Come back tomorrow to keep it going.';
    }
    final left = total - done;
    if (done == 0) {
      return 'A fresh day. Check off one habit to get started.';
    }
    if (left == 1) {
      return 'One habit left to finish today.';
    }
    return '$left habits left to finish today.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final percent = (clamped * 100).round();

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily progress',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$done of $total done',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProgressRing(
                  value: progress,
                  semanticLabel: 'Daily progress, $done of $total habits done',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: clamped),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$percent% complete',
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
