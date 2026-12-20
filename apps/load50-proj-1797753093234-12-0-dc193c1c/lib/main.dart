import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const Load120App());
}

class Load120App extends StatelessWidget {
  const Load120App({super.key, this.store});

  final HabitStore? store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 12-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: store),
    );
  }
}
