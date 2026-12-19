import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controller.dart';
import 'models.dart';
import 'screens/habits_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/today_screen.dart';
import 'theme.dart';
import 'widgets/habit_editor_sheet.dart';

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key, this.controller});

  final HabitTrackerController? controller;

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final HabitTrackerController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HabitTrackerController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Test 27',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: _HomeShell(controller: _controller),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({required this.controller});

  final HabitTrackerController controller;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.controller.today;
  }

  void _openAddHabit() {
    openHabitEditor(context, widget.controller);
  }

  void _openEditHabit(Habit habit) {
    openHabitEditor(context, widget.controller, habit: habit);
  }

  void _selectTab(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  void _backToToday() {
    setState(() => _selectedDate = widget.controller.today);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(
            controller: widget.controller,
            selectedDate: _selectedDate,
            onSelectDate: (DateTime date) {
              setState(() => _selectedDate = date);
            },
            onAddHabit: _openAddHabit,
            onEditHabit: _openEditHabit,
            onBackToToday: _backToToday,
          ),
          HabitsScreen(
            controller: widget.controller,
            onAddHabit: _openAddHabit,
            onEditHabit: _openEditHabit,
          ),
          InsightsScreen(
            controller: widget.controller,
            onAddHabit: _openAddHabit,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline_rounded),
            selectedIcon: Icon(Icons.check_circle_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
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
  }
}
