import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore() {
    _notes.addAll(const [
      Note(
        id: 1,
        title: 'Welcome to Notes',
        body:
            'This is a simple notes app. Tap the + button to add a note and '
            'swipe or use the trash icon to delete one.',
      ),
      Note(
        id: 2,
        title: 'Shopping list',
        body: 'Milk, eggs, coffee beans, fresh bread and a bag of oranges.',
      ),
    ]);
  }

  final List<Note> _notes = <Note>[];
  int _nextId = 3;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(id: _nextId++, title: title.trim(), body: body.trim()),
    );
    notifyListeners();
  }

  void deleteNote(Note note) {
    _notes.removeWhere((Note item) => item.id == note.id);
    notifyListeners();
  }
}
