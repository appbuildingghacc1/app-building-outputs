import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/emoji_bubble.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitMenuAction { edit, delete }

/// Manage the habits that make up the daily checklist.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'Its check-in history will be removed too. This cannot be undone.',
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
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    store.deleteHabit(habit.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${habit.name} deleted')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (store.isEmpty) {
      return EmptyState(
        icon: Icons.track_changes_rounded,
        title: 'No habits yet',
        message:
            'Add a habit and it will appear on your daily checklist and in your progress.',
        actionLabel: 'Create a habit',
        onAction: () => showHabitEditorSheet(context, store),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Text('Your habits', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Tap a habit to edit it, or use its menu to remove it.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        for (final Habit habit in store.habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _HabitRow(
              key: ValueKey<String>('habit-row-${habit.id}'),
              habit: habit,
              streak: store.currentStreak(habit.id),
              weekCount: store.completionsInLastDays(habit.id),
              onEdit: () => showHabitEditorSheet(context, store, habit: habit),
              onDelete: () => _confirmDelete(context, habit),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showHabitEditorSheet(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      ],
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    super.key,
    required this.habit,
    required this.streak,
    required this.weekCount,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weekCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final BorderRadius radius = BorderRadius.circular(18);
    final String detail = streak > 0
        ? '${dayStreakLabel(streak)} streak, $weekCount of 7 days done'
        : '$weekCount of 7 days done';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: radius,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
            child: Row(
              children: <Widget>[
                EmojiBubble(
                  emoji: habit.emoji,
                  color: Color(habit.colorValue),
                  size: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_HabitMenuAction>(
                  tooltip: 'Options for ${habit.name}',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (_HabitMenuAction action) {
                    switch (action) {
                      case _HabitMenuAction.edit:
                        onEdit();
                        break;
                      case _HabitMenuAction.delete:
                        onDelete();
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<_HabitMenuAction>>[
                      const PopupMenuItem<_HabitMenuAction>(
                        value: _HabitMenuAction.edit,
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 12),
                            Flexible(child: Text('Edit habit')),
                          ],
                        ),
                      ),
                      const PopupMenuItem<_HabitMenuAction>(
                        value: _HabitMenuAction.delete,
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.delete_outline_rounded),
                            SizedBox(width: 12),
                            Flexible(child: Text('Delete habit')),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
