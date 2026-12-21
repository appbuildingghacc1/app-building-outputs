import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const Stress48App());
}

class Stress48App extends StatefulWidget {
  const Stress48App({super.key});

  @override
  State<Stress48App> createState() => _Stress48AppState();
}

class _Stress48AppState extends State<Stress48App> {
  late final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      notifier: _store,
      child: MaterialApp(
        title: 'Stress 48',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
