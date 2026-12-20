import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:load_32_1/date_labels.dart';
import 'package:load_32_1/state/habit_store.dart';
import 'package:load_32_1/widgets/empty_state.dart';
import 'package:load_32_1/widgets/habit_tile.dart';
import 'package:load_32_1/widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final total = store.habitCount;
    final done = store.completedToday(now);
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Today'),
          actions: [
            if (total > 0)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: FilledButton.icon(
                  onPressed: onAddHabit,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Text(
              formatLongDate(now),
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (total == 0)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Your checklist is empty',
              message:
                  'Add your first habit and it will show up here every day.',
              actionLabel: 'Add habit',
              onAction: onAddHabit,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverToBoxAdapter(
              child: _TodayProgressCard(done: done, total: total),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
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
                  const SizedBox(width: 8),
                  Text(
                    '$done of $total done',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.separated(
              itemCount: habits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final habit = habits[index];
                final habitDone = habit.isDone(now);
                return HabitTile(
                  habit: habit,
                  done: habitDone,
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    store.toggleHabit(habit.id, now: now);
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;

    final String message;
    if (total == 0) {
      message = 'Add a habit to start your daily checklist.';
    } else if (done == total) {
      message = 'Every habit is checked off. Enjoy the win.';
    } else if (done == 0) {
      message = 'A fresh start. Pick one habit to begin.';
    } else {
      final left = total - done;
      message = '$left to go. Keep the rhythm going.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ProgressRing(value: progress, label: 'today', size: 92),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    total == 0
                        ? 'No habits yet'
                        : '$done of $total habits done',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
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
