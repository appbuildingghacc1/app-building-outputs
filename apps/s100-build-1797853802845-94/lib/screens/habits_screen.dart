import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Habit> habits = store.habits;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: const Text('Habits'),
            actions: <Widget>[
              if (!store.isLoading && habits.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: FilledButton.icon(
                    onPressed: onAddHabit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New'),
                  ),
                ),
            ],
          ),
          if (store.isLoading)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  const SkeletonTile(),
                  const SizedBox(height: 12),
                  const SkeletonTile(),
                  const SizedBox(height: 12),
                  const SkeletonTile(),
                  const SizedBox(height: 12),
                  const SkeletonTile(),
                ]),
              ),
            )
          else if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                emoji: '🗂️',
                title: 'No habits yet',
                message:
                    'Add a routine you want to practice and it will appear on your daily checklist.',
                actionLabel: 'Add a habit',
                onAction: onAddHabit,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Your routines',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Use the menu on a habit to edit or remove it.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...habits.map(
                    (Habit habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitAdminTile(
                        store: store,
                        habit: habit,
                        onEdit: () => onEditHabit(habit),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _HabitAdminTile extends StatelessWidget {
  const _HabitAdminTile({
    required this.store,
    required this.habit,
    required this.onEdit,
  });

  final HabitStore store;
  final Habit habit;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDone(habit);
    final int streak = store.currentStreak(habit);
    final Color success = AppTheme.success(context);

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: habit.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: done
                              ? success.withValues(alpha: 0.14)
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 14,
                              color: done ? success : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                done ? 'Done today' : 'Not done yet',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color:
                                      done ? success : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        streak > 0
                            ? '$streak day${streak == 1 ? '' : 's'} streak'
                            : 'No streak yet',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<_HabitAction>(
              tooltip: 'Habit options',
              onSelected: (_HabitAction action) {
                if (action == _HabitAction.edit) {
                  onEdit();
                } else {
                  _confirmDelete(context);
                }
              },
              itemBuilder: (BuildContext context) =>
                  const <PopupMenuEntry<_HabitAction>>[
                PopupMenuItem<_HabitAction>(
                  value: _HabitAction.edit,
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 12),
                      Flexible(child: Text('Edit habit')),
                    ],
                  ),
                ),
                PopupMenuItem<_HabitAction>(
                  value: _HabitAction.delete,
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.delete_outline_rounded),
                      SizedBox(width: 12),
                      Flexible(child: Text('Delete habit')),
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

  Future<void> _confirmDelete(BuildContext context) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'This removes the habit and its check-in history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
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
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.removeHabit(habit);
    }
  }
}
