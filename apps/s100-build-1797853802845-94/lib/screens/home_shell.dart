import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final HabitStore _store = HabitStore();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openHabitSheet({Habit? habit}) async {
    final HabitDraft? draft = await showHabitSheet(context, habit: habit);
    if (draft == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    if (habit == null) {
      _store.addHabit(
        name: draft.name,
        emoji: draft.emoji,
        color: draft.color,
      );
    } else {
      _store.updateHabit(
        habit,
        name: draft.name,
        emoji: draft.emoji,
        color: draft.color,
      );
    }
  }

  void _select(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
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
              TodayScreen(
                store: _store,
                onAddHabit: () => _openHabitSheet(),
              ),
              HabitsScreen(
                store: _store,
                onAddHabit: () => _openHabitSheet(),
                onEditHabit: (Habit habit) => _openHabitSheet(habit: habit),
              ),
              InsightsScreen(
                store: _store,
                onOpenToday: () => _select(0),
                onAddHabit: () => _openHabitSheet(),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_rounded),
                selectedIcon: Icon(Icons.fact_check_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Insights',
              ),
            ],
          ),
        );
      },
    );
  }
}
