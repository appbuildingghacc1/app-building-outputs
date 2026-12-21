import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatefulWidget {
  const StressApp({super.key});

  @override
  State<StressApp> createState() => _StressAppState();
}

class _StressAppState extends State<StressApp> {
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
      child: MaterialApp(
        title: 'Stress 83',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const RootShell(),
      ),
    );
  }
}
