import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/habit.dart';
import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/habit_editor_sheet.dart';

class Stress70App extends StatefulWidget {
  const Stress70App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress70App> createState() => _Stress70AppState();
}

class _Stress70AppState extends State<Stress70App> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore();
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 70',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: HabitHome(store: _store),
    );
  }
}

class HabitHome extends StatefulWidget {
  const HabitHome({super.key, required this.store});

  final HabitStore store;

  @override
  State<HabitHome> createState() => _HabitHomeState();
}

class _HabitHomeState extends State<HabitHome> with WidgetsBindingObserver {
  int _index = 0;

  HabitStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.refreshDay();
    }
  }

  void _selectDestination(int index) {
    if (index == _index) {
      return;
    }
    setState(() {
      _index = index;
    });
    unawaited(HapticFeedback.selectionClick());
  }

  void _openToday() {
    if (_index != 0) {
      setState(() {
        _index = 0;
      });
    }
    unawaited(HapticFeedback.selectionClick());
  }

  void _openAddHabit() {
    unawaited(addHabitFlow(context, _store));
  }

  void _openEditHabit(Habit habit) {
    unawaited(editHabitFlow(context, _store, habit));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, child) {
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(store: _store, onAddHabit: _openAddHabit),
              HabitsScreen(
                store: _store,
                onAddHabit: _openAddHabit,
                onEditHabit: _openEditHabit,
              ),
              ProgressScreen(
                store: _store,
                onOpenToday: _openToday,
                onAddHabit: _openAddHabit,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _selectDestination,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check_rounded),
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
                label: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
