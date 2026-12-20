import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final scheme = context.colors;
          final texts = context.texts;
          final habits = store.habits;

          if (habits.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_rounded,
              title: 'No habits yet',
              message:
                  'Add your first habit and start building a daily routine.',
              actionLabel: 'New habit',
              onAction: () => showHabitEditor(context, store),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    Text(
                      'Build your routine',
                      style: texts.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${habits.length} daily habits. Use the menu to edit or '
                      'remove one.',
                      style: texts.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ManageHabitCard(
                          habit: habit,
                          streak: store.currentStreak(habit),
                          best: store.bestStreak(habit),
                          onEdit: () =>
                              showHabitEditor(context, store, habit: habit),
                          onDelete: () =>
                              _confirmDelete(context, store, habit),
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final scheme = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '“${habit.name}” and its check-in history will be removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit.id);
    }
  }
}

class _ManageHabitCard extends StatelessWidget {
  const _ManageHabitCard({
    required this.habit,
    required this.streak,
    required this.best,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int best;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final texts = context.texts;
    final habitColor = Color(habit.colorValue);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: habitColor.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: MediaQuery.withNoTextScaling(
              child: Text(
                habit.emoji,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  streak > 0
                      ? '$streak-day streak, best $best'
                      : 'No active streak, best $best',
                  style: texts.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PopupMenuButton<_HabitAction>(
            tooltip: 'Options for ${habit.name}',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) {
              switch (action) {
                case _HabitAction.edit:
                  onEdit();
                case _HabitAction.delete:
                  onDelete();
              }
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem<_HabitAction>(
                  value: _HabitAction.edit,
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined),
                      const SizedBox(width: 12),
                      const Text('Edit habit'),
                    ],
                  ),
                ),
                PopupMenuItem<_HabitAction>(
                  value: _HabitAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: scheme.error),
                      const SizedBox(width: 12),
                      Text('Delete habit', style: TextStyle(color: scheme.error)),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}
