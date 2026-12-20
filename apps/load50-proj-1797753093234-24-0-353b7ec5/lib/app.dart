import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme.dart';

class HabitApp extends StatefulWidget {
  const HabitApp({super.key});

  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: _store,
      child: ListenableBuilder(
        listenable: _store,
        builder: (BuildContext context, Widget? child) {
          return MaterialApp(
            title: 'Load 24-0',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(Brightness.light),
            darkTheme: buildAppTheme(Brightness.dark),
            themeMode: _store.themeMode,
            home: child,
          );
        },
        child: const HomeShell(),
      ),
    );
  }
}
