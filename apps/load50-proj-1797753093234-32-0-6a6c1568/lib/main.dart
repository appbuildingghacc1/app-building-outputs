import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  runApp(const LoadApp());
}

class LoadApp extends StatefulWidget {
  const LoadApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<LoadApp> createState() => _LoadAppState();
}

class _LoadAppState extends State<LoadApp> {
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
      title: 'Load 32-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
