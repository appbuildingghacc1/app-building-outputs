import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;
    final done = store.doneToday;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Today')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  friendlyDate(today),
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                _ProgressCard(
                  done: done,
                  total: habits.length,
                  progress: store.todayProgress,
                ),
                const SizedBox(height: 24),
                if (habits.isNotEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '$done of ${habits.length}',
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                if (habits.isNotEmpty) const SizedBox(height: 12),
              ]),
            ),
          ),
          if (habits.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.checklist_rounded,
                title: 'Start your first habit',
                message:
                    'Pick one small action you can repeat each day. It will show up here as a checklist.',
                actionLabel: 'Add a habit',
                onAction: () => openHabitEditor(context, store),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HabitTile(
                      habit: habit,
                      today: today,
                      done: habit.isDone(today),
                      onToggle: () => store.toggleToday(habit.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: habits.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                onPressed: () => openHabitEditor(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress * 100).round();
    final message = total == 0
        ? 'Add your first habit to begin.'
        : done == 0
            ? 'A fresh day. Pick one small win.'
            : done == total
                ? 'Everything checked off. Lovely work.'
                : '$done of $total done. Keep the momentum.';

    return Semantics(
      label: 'Daily progress',
      value: '$done of $total habits complete',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    "Today's progress",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: scheme.primary,
                backgroundColor:
                    scheme.onPrimaryContainer.withValues(alpha: 0.14),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
