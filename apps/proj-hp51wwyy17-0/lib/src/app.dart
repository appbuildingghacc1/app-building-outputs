import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/notes_scope.dart';
import 'state/notes_store.dart';
import 'theme/app_theme.dart';

class SimpleNotesApp extends StatefulWidget {
  const SimpleNotesApp({super.key});

  @override
  State<SimpleNotesApp> createState() => _SimpleNotesAppState();
}

class _SimpleNotesAppState extends State<SimpleNotesApp> {
  late final NotesStore _store;

  @override
  void initState() {
    super.initState();
    _store = NotesStore();
    unawaited(_store.load());
  }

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
        title: 'Simple Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}
