import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'workout_log.dart';

void main() {
  runApp(WorkoutLogApp(log: WorkoutLog.seeded()));
}

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key, required this.log});

  final WorkoutLog log;

  static const Color _seed = Color(0xFF00695C);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_090',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: WorkoutScreen(log: log),
    );
  }
}
