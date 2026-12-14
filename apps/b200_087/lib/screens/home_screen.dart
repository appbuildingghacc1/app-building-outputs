import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/habit_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HabitStore _store;
  final DateTime _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    _store = HabitStore.seeded();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddHabit() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => AddHabitSheet(
        onAdd: (name, icon) => _store.addHabit(name, icon),
      ),
    );
  }

  void _deleteHabit(Habit habit) {
    final index = _store.habits.indexOf(habit);
    _store.removeHabit(habit.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Habits'),
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            if (_store.isEmpty) {
              return _EmptyState(onAdd: _openAddHabit);
            }
            final habits = _store.habits;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                DailyProgressCard(
                  completed: _store.completedOn(_today),
                  total: _store.total,
                  date: _today,
                ),
                const SizedBox(height: 20),
                Text(
                  "Today's checklist",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 10),
                for (final habit in habits)
                  HabitTile(
                    key: ValueKey(habit.id),
                    habit: habit,
                    today: _today,
                    onToggle: () => _store.toggleHabit(habit.id, _today),
                    onDelete: () => _deleteHabit(habit),
                  ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Swipe a habit left to delete it.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rtl, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'No habits yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first habit and start a daily streak.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Create a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
