import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final removal = store.removeHabit(habit.id);
    if (removal == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    showHabitDeletedFeedback(context, store, removal);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: [
            const SliverAppBar.large(title: Text('Habits')),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits yet',
                  message:
                      'Add a habit you want to practice every day. You can change or remove it anytime.',
                  action: FilledButton.icon(
                    key: const Key('empty-add-habit-from-habits'),
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create a habit'),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                sliver: SliverList.list(
                  children: [
                    Text(
                      'Your daily routine',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}, repeated every day. Tap one to edit its details.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('new-habit-from-habits'),
                        onPressed: () => showHabitEditor(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'All habits',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                sliver: SliverList.list(
                  children: [
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ManageHabitTile(
                          habit: habit,
                          streak: store.currentStreak(habit),
                          onEdit: () => showHabitEditor(context, store, habit: habit),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
