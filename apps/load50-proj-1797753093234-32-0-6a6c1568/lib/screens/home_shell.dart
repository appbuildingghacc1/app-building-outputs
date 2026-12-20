import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'stats_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  HabitStore get _store => widget.store;

  Future<void> _openEditor({Habit? habit}) async {
    final draft = await showHabitEditor(context, habit: habit);
    if (draft == null || !mounted) return;
    if (habit == null) {
      _store.addHabit(draft);
      _showMessage('Habit added to your checklist');
    } else {
      _store.updateHabit(habit.id, draft);
      _showMessage('Habit updated');
    }
  }

  void _deleteHabit(Habit habit) {
    final removal = _store.removeHabit(habit.id);
    if (removal == null) return;
    HapticFeedback.mediumImpact();
    _showMessage(
      'Habit removed',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => _store.restore(removal),
      ),
    );
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              TodayScreen(store: _store, onAddHabit: () => _openEditor()),
              HabitsScreen(
                store: _store,
                onAddHabit: () => _openEditor(),
                onEditHabit: (Habit habit) => _openEditor(habit: habit),
                onDeleteHabit: _deleteHabit,
              ),
              StatsScreen(store: _store, onAddHabit: () => _openEditor()),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int index) {
              HapticFeedback.selectionClick();
              setState(() => _index = index);
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
