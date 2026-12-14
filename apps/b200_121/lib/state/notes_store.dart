import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  int get noteCount => _notes.length;

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    final DateTime now = DateTime.now();
    _notes.insert(
      0,
      Note(
        id: now.microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, {required String title, required String body}) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    _notes[index] = _notes[index].copyWith(
      title: title.trim(),
      body: body.trim(),
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    final int before = _notes.length;
    _notes.removeWhere((Note note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
