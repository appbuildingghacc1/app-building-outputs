import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:load_32_1/screens/habits_screen.dart';
import 'package:load_32_1/screens/progress_screen.dart';
import 'package:load_32_1/screens/today_screen.dart';
import 'package:load_32_1/state/habit_store.dart';
import 'package:load_32_1/widgets/add_habit_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Future<void> _openAddHabit() async {
    final store = HabitScope.of(context);
    await showAddHabitSheet(context, store);
  }

  void _selectDestination(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            TodayScreen(onAddHabit: _openAddHabit),
            HabitsScreen(onAddHabit: _openAddHabit),
            ProgressScreen(
              onGoToToday: () => _selectDestination(0),
              onAddHabit: _openAddHabit,
            ),
          ],
        ),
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
  }
}
