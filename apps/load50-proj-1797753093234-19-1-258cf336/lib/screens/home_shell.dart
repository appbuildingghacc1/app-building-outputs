import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _selectDestination(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _addHabit() async {
    final draft = await showHabitEditor(context);
    if (!mounted || draft == null) return;
    widget.store.addHabit(
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
    );
    HapticFeedback.mediumImpact();
    _showMessage('${draft.name} added to your daily checklist.');
  }

  Future<void> _editHabit(Habit habit) async {
    final draft = await showHabitEditor(context, habit: habit);
    if (!mounted || draft == null) return;
    widget.store.updateHabit(
      id: habit.id,
      name: draft.name,
      icon: draft.icon,
      color: draft.color,
    );
    HapticFeedback.lightImpact();
    _showMessage('${draft.name} updated.');
  }

  Future<void> _deleteHabit(Habit habit) async {
    final name = habit.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete $name?'),
          content: const Text(
            'Its check-in history will also be removed. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmed != true) return;
    widget.store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    _showMessage('$name deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayScreen(
            store: widget.store,
            onAddHabit: _addHabit,
          ),
          HabitsScreen(
            store: widget.store,
            onAddHabit: _addHabit,
            onEditHabit: _editHabit,
            onDeleteHabit: _deleteHabit,
          ),
          ProgressScreen(
            store: widget.store,
            onAddHabit: _addHabit,
            onOpenToday: () => _selectDestination(0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectDestination,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.repeat_outlined),
            selectedIcon: Icon(Icons.repeat_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
