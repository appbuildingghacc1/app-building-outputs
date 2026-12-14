import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_controller.dart';
import 'state/notes_scope.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  late final NotesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NotesController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color seed = Color(0xFF4F6D7A);

    return NotesScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Notes',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: seed),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
        ),
        home: const NotesListScreen(),
      ),
    );
  }
}
