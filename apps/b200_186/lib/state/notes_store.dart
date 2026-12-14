import 'package:flutter/widgets.dart';

import '../models/note.dart';

/// Holds all notes for the session. Everything is kept in memory.
class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty && trimmedBody.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: trimmedTitle.isEmpty ? 'Untitled note' : trimmedTitle,
        body: trimmedBody,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    final removed = _notes.any((note) => note.id == id);
    if (!removed) {
      return;
    }
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}

/// Makes the shared [NotesStore] available to every screen.
class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static NotesStore of(BuildContext context) {
    final NotesScope? scope =
        context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope.of() called without a NotesScope above.');
    return scope!.notifier!;
  }
}
