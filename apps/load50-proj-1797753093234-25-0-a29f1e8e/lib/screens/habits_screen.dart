import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmRemove(
    BuildContext context,
    String id,
    String name,
  ) async {
    final bool? remove = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Remove habit?'),
        content: Text(
          '"$name" and its history will be removed from this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (remove ?? false) {
      HapticFeedback.mediumImpact();
      store.removeHabit(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final habits = store.habits;

    return Scaffold(
      appBar: AppBar(title: const Text('My habits')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          if (habits.isNotEmpty) ...<Widget>[
            Text(
              '${habits.length} habits in your routine',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ...habits.map(
              (habit) => HabitTile(
                habit: habit,
                done: habit.isDone(store.today),
                subtitle:
                    '${habit.completionsBetween(DateTime(store.today.year, store.today.month, store.today.day - 6), store.today)} of 7 days this week',
                trailing: PopupMenuButton<String>(
                  tooltip: 'Habit options',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (String value) {
                    if (value == 'remove') {
                      _confirmRemove(context, habit.id, habit.name);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'remove',
                      child: Text('Remove habit'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ),
          ] else
            EmptyState(
              icon: Icons.eco_outlined,
              title: 'No habits yet',
              message:
                  'Start with one small action. You can always add more later.',
              action: FilledButton.icon(
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a habit'),
              ),
            ),
        ],
      ),
    );
  }
}
