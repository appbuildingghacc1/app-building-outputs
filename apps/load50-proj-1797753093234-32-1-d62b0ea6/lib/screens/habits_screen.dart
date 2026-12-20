import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:load_32_1/models/habit.dart';
import 'package:load_32_1/state/habit_store.dart';
import 'package:load_32_1/widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Text(
              'Shape your daily routine, one small habit at a time.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (habits.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.playlist_add_check_rounded,
              title: 'No habits yet',
              message:
                  'Add a habit you want to repeat each day. You can change your list anytime.',
              actionLabel: 'Add habit',
              onAction: onAddHabit,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: habits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final habit = habits[index];
                return _ManageHabitCard(
                  habit: habit,
                  onRemove: () => _confirmRemove(context, store, habit),
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            sliver: SliverToBoxAdapter(
              child: FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Remove habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit.id);
    }
  }
}

class _ManageHabitCard extends StatelessWidget {
  const _ManageHabitCard({required this.habit, required this.onRemove});

  final Habit habit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final streak = habit.currentStreak(DateTime.now());
    final checkIns = habit.totalCheckIns;
    final streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';
    final checkInLabel = checkIns == 1 ? '1 check-in' : '$checkIns check-ins';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$checkInLabel · $streakLabel',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Habit options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'remove',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Remove habit',
                          overflow: TextOverflow.ellipsis,
                        ),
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
