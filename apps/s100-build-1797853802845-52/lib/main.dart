import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress52App());
}

class Stress52App extends StatefulWidget {
  const Stress52App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress52App> createState() => _Stress52AppState();
}

class _Stress52AppState extends State<Stress52App> {
  late final HabitStore _store = widget.store ?? HabitStore();
  late final bool _ownsStore = widget.store == null;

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
      title: 'Stress 52',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
