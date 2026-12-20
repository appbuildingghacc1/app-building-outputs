import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/progress_ring.dart';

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
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final now = DateTime.now();
        final total = store.habits.length;
        final completed = store.completedToday(now);
        final progress = store.todayProgress(now);

        return CustomScrollView(
          slivers: [
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _BrandDateLine(now: now),
                  if (total > 0) ...[
                    const SizedBox(height: 16),
                    _TodayProgressCard(
                      progress: progress,
                      completed: completed,
                      total: total,
                    ),
                    const SizedBox(height: 24),
                  ] else
                    const SizedBox(height: 24),
                  _ChecklistHeading(completed: completed, total: total),
                  const SizedBox(height: 12),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_rounded,
                      title: 'Your day is a blank page',
                      message:
                          'Add one small habit to begin your daily checklist.',
                      actionLabel: 'Add your first habit',
                      actionIcon: Icons.add_rounded,
                      onAction: onAddHabit,
                    )
                  else ...[
                    for (final habit in store.habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HabitChecklistTile(
                          habit: habit,
                          now: now,
                          onToggle: () => store.toggleHabitOn(habit.id, now),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        style: AppButtonStyles.primary(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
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

class _BrandDateLine extends StatelessWidget {
  const _BrandDateLine({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Load 19-1',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          formatFullDate(now),
          style: theme.textTheme.titleMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.progress,
    required this.completed,
    required this.total,
  });

  final double progress;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final remaining = total - completed;
    final percent = '${(progress * 100).round()}%';

    final String headline;
    final String message;
    if (total == 0) {
      headline = 'Ready when you are';
      message = 'Add a habit and build a steady daily rhythm.';
    } else if (remaining == 0) {
      headline = 'All done for today';
      message = 'Every box is checked. Enjoy the win.';
    } else if (remaining == 1) {
      headline = 'One habit left';
      message = 'Small steps add up. Check one off when it is done.';
    } else {
      headline = '$remaining habits left';
      message = 'Small steps add up. Check one off when it is done.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            centerLabel: percent,
            size: 88,
            strokeWidth: 9,
            semanticsLabel: 'Today progress',
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    '$completed of $total complete',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistHeading extends StatelessWidget {
  const _ChecklistHeading({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final String subtitle;
    if (total == 0) {
      subtitle = 'Your list starts here.';
    } else if (completed == total) {
      subtitle = '$completed of $total complete. All done.';
    } else {
      subtitle = '$completed of $total complete. ${total - completed} left.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily checklist',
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
          ),
        ),
      ],
    );
  }
}
