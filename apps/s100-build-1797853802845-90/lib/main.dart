import 'package:flutter/material.dart';

import 'screens/app_shell.dart';
import 'theme.dart';

void main() {
  runApp(const Stress90App());
}

class Stress90App extends StatelessWidget {
  const Stress90App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 90',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
