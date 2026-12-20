import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_controller.dart';
import 'state/habit_scope.dart';
import 'theme.dart';

void main() {
  runApp(const Load60App());
}

class Load60App extends StatefulWidget {
  const Load60App({super.key, this.controller});

  final HabitController? controller;

  @override
  State<Load60App> createState() => _Load60AppState();
}

class _Load60AppState extends State<Load60App> {
  late final HabitController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HabitController();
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
    return HabitScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Load 6-0',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
