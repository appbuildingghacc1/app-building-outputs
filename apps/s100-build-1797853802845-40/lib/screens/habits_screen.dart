import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/emoji.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    store.deleteHabit(habit);
    HapticFeedback.mediumImpact();
    messenger.showSnackBar(
      SnackBar(content: Text('Removed ${habit.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final content = <Widget>[
          Text(
            'Small actions, repeated.',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap a habit to edit it, or use the menu to remove it.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
        ];

        if (habits.isEmpty) {
          content.add(
            EmptyState(
              icon: Icons.playlist_add_check_circle_outlined,
              title: 'No habits yet',
              message:
                  'Create a habit and it will join your daily checklist.',
              actionLabel: 'Create your first habit',
              onAction: () => showHabitEditor(context, store),
            ),
          );
        } else {
          for (var i = 0; i < habits.length; i++) {
            if (i > 0) {
              content.add(const SizedBox(height: 12));
            }
            final habit = habits[i];
            content.add(
              _HabitManageCard(
                habit: habit,
                streak: store.currentStreak(habit),
                checkIns: habit.totalCheckIns,
                onEdit: () => showHabitEditor(context, store, habit: habit),
                onDelete: () => _confirmDelete(context, habit),
              ),
            );
          }
          content.add(const SizedBox(height: 24));
          content.add(
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showHabitEditor(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ),
          );
        }

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: <Widget>[
                IconButton(
                  onPressed: () => showHabitEditor(context, store),
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(content),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.streak,
    required this.checkIns,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int checkIns;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.successContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  habit.emoji,
                  style: emojiTextStyle(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streak-day streak  ·  $checkIns ${checkIns == 1 ? 'check-in' : 'check-ins'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) {
                  switch (action) {
                    case _HabitMenuAction.edit:
                      onEdit();
                      break;
                    case _HabitMenuAction.delete:
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => const <PopupMenuEntry<_HabitMenuAction>>[
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded),
                        SizedBox(width: 12),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
