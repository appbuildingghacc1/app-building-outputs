import 'package:flutter/material.dart';
import 'package:load_32_1/screens/home_shell.dart';
import 'package:load_32_1/state/habit_store.dart';
import 'package:load_32_1/theme.dart';

void main() {
  runApp(const LoadApp());
}

class LoadApp extends StatefulWidget {
  const LoadApp({super.key});

  @override
  State<LoadApp> createState() => _LoadAppState();
}

class _LoadAppState extends State<LoadApp> {
  late final HabitStore _store = HabitStore();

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
        title: 'Load 32-1',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
