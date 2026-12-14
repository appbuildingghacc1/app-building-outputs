import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesModel extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add({required String title, required String body}) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty && trimmedBody.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: trimmedTitle.isEmpty ? 'Untitled' : trimmedTitle,
        body: trimmedBody,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
