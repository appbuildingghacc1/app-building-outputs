import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_store.dart';

void main() {
  runApp(NotesApp(store: NotesStore()));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.store});

  final NotesStore store;

  static const Color _seedColor = Color(0xFF4F6B5D);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_121',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: NotesListScreen(store: store),
    );
  }
}
