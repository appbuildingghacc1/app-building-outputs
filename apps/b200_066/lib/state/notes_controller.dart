import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesController extends ChangeNotifier {
  NotesController() {
    _seed();
  }

  final List<Note> _notes = <Note>[];
  int _nextId = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void _seed() {
    if (_notes.isNotEmpty) return;
    addNote(
      title: 'Welcome to Notes',
      body: 'Tap the + button to create your first note. '
          'Swipe a note left to delete it.',
    );
    addNote(
      title: 'Shopping ideas',
      body: 'Milk, eggs, coffee beans, and something green.',
    );
  }

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote({
    required String id,
    required String title,
    required String body,
  }) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) return;
    _notes[index]
      ..title = title.trim()
      ..body = body.trim()
      ..createdAt = DateTime.now();
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }

  void restoreNote(Note note, int index) {
    _notes.insert(index.clamp(0, _notes.length), note);
    notifyListeners();
  }
}
