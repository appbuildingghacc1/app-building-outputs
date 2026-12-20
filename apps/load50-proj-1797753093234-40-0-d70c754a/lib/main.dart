import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_tracker.dart';
import 'theme/app_theme.dart';

void main() => runApp(const Load40App());

class Load40App extends StatefulWidget {
  const Load40App({super.key});

  @override
  State<Load40App> createState() => _Load40AppState();
}

class _Load40AppState extends State<Load40App> {
  late final HabitTracker _tracker;

  @override
  void initState() {
    super.initState();
    _tracker = HabitTracker();
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 40-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(tracker: _tracker),
    );
  }
}
