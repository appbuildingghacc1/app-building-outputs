import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_visuals.dart';

enum _HabitAction { delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(
    BuildContext context,
    Habit habit,
  ) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${habit.name}"?'),
        content: const Text(
          'This habit and all of its check-ins will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${habit.name} deleted')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(
          pinned: true,
          title: Text('Habits'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                habits.isEmpty
                    ? 'Your routine, one check at a time.'
                    : '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your routine',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits yet',
                  message:
                      'Start with one small thing you want to do every day.',
                  action: FilledButton.icon(
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create your first habit'),
                  ),
                )
              else ...[
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitManageCard(
                      habit: habit,
                      store: store,
                      onDelete: () => _confirmDelete(context, habit),
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showAddHabitSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.store,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final done = habit.isDone(store.today);
    final streak = habit.streak(store.today);
    final weekCount = habit.completionsInLast(store.today, 7);

    final String streakLabel;
    if (streak == 0) {
      streakLabel = 'No active streak';
    } else if (streak == 1) {
      streakLabel = '1 day streak';
    } else {
      streakLabel = '$streak day streak';
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          children: [
            HabitAvatar(emoji: habit.emoji, highlighted: done),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$streakLabel, $weekCount of 7 this week',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (done) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.successContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Checked in today',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.onSuccessContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<_HabitAction>(
              tooltip: 'Habit options',
              icon:
                  Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
              onSelected: (action) {
                if (action == _HabitAction.delete) {
                  onDelete();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<_HabitAction>(
                  value: _HabitAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(
                        'Delete',
                        style: TextStyle(color: scheme.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
