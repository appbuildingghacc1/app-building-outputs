import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore({List<Note>? initialNotes}) : _notes = [...?initialNotes];

  final List<Note> _notes;
  int _nextId = 1;

  List<Note> get notes => List.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  int get count => _notes.length;

  Note add(String title, String body) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    final note = Note(
      id: 'note-${_nextId++}',
      title: trimmedTitle.isEmpty ? 'Untitled note' : trimmedTitle,
      body: trimmedBody,
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void remove(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
