import 'package:flutter/foundation.dart';

import 'note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  Note add({required String title, required String body}) {
    final DateTime now = DateTime.now();
    final Note note = Note(
      id: 'note-${_nextId++}',
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
    );
    _notes.insert(0, note);
    notifyListeners();
    return note;
  }

  void update(String id, {required String title, required String body}) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(
      title: title,
      body: body,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void remove(String id) {
    final int before = _notes.length;
    _notes.removeWhere((Note note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }

  void restore(Note note) {
    if (_notes.any((Note existing) => existing.id == note.id)) {
      return;
    }
    _notes.add(note);
    notifyListeners();
  }
}
