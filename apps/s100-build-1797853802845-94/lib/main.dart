import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress94App());
}

class Stress94App extends StatelessWidget {
  const Stress94App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 94',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
