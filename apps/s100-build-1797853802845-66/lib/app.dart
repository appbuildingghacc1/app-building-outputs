import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

class Stress66App extends StatelessWidget {
  Stress66App({super.key, HabitStore? store}) : store = store ?? HabitStore();

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Stress 66',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: store.themeMode,
          home: AppShell(store: store),
        );
      },
    );
  }
}
