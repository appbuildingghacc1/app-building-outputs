import 'package:flutter/material.dart';

import 'screens/notes_list_screen.dart';
import 'state/notes_scope.dart';
import 'state/notes_store.dart';

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  final NotesStore _store = NotesStore();
  static const Color _seedColor = Color(0xFF4F6D7A);

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      store: _store,
      child: MaterialApp(
        title: 'Bound b200_111',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: _seedColor,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: _seedColor,
          brightness: Brightness.dark,
        ),
        home: const NotesListScreen(),
      ),
    );
  }
}
