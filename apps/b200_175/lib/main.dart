import 'package:flutter/material.dart';

import 'screens/workout_list_page.dart';
import 'workout_log.dart';

void main() {
  runApp(const BoundApp());
}

class BoundApp extends StatefulWidget {
  const BoundApp({super.key});

  @override
  State<BoundApp> createState() => _BoundAppState();
}

class _BoundAppState extends State<BoundApp> {
  final WorkoutLog _log = WorkoutLog.seeded();

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lift Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: WorkoutListPage(log: _log),
    );
  }
}
