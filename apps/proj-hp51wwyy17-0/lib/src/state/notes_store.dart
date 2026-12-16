import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore();

  static const String storageKey = 'simple_notes_v1';

  final List<Note> _notes = <Note>[];
  bool _loading = true;
  bool _loadFailed = false;

  bool get isLoading => _loading;
  bool get loadFailed => _loadFailed;
  int get count => _notes.length;

  List<Note> get all {
    final sorted = [..._notes]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<Note>.unmodifiable(sorted);
  }

  Future<void> load() async {
    _loading = true;
    _loadFailed = false;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      _notes.clear();

      if (raw == null) {
        _notes.add(_welcomeNote());
      } else {
        _notes.addAll(Note.decodeList(raw));
      }
      _loading = false;
      _loadFailed = false;
      notifyListeners();

      if (raw == null) {
        await _persist();
      }
    } catch (_) {
      _loading = false;
      _loadFailed = true;
      notifyListeners();
    }
  }

  List<Note> search(String query) {
    final notes = all;
    final needle = _fold(query);
    if (needle.isEmpty) {
      return notes;
    }
    return notes
        .where((note) =>
            _fold(note.title).contains(needle) ||
            _fold(note.body).contains(needle))
        .toList(growable: false);
  }

  Future<bool> save(Note note) async {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index >= 0) {
      _notes[index] = note;
    } else {
      _notes.add(note);
    }
    notifyListeners();
    return _persist();
  }

  Future<bool> delete(String id) async {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
    return _persist();
  }

  Future<bool> restore(Note note) async {
    if (_notes.any((item) => item.id == note.id)) {
      return true;
    }
    _notes.add(note);
    notifyListeners();
    return _persist();
  }

  Future<bool> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(storageKey, Note.encodeList(_notes));
    } catch (_) {
      return false;
    }
  }

  Note _welcomeNote() {
    final now = DateTime.now();
    return Note(
      id: 'welcome-note',
      title: 'مرحبًا بك في ملاحظات بسيطة',
      body: 'هذه مساحتك الهادئة للأفكار والمهام.\n\n'
          'ابحث في ملاحظاتك من الأعلى، واضغط زر «ملاحظة جديدة» في الأسفل للبدء. '
          'ولحذف ملاحظة، افتح قائمتها ثم أكّد الحذف.\n\n'
          'كل شيء يُحفظ على جهازك.',
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _fold(String input) {
    var value = input.toLowerCase();
    value = value.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    value = value.replaceAll(RegExp('[\u0623\u0625\u0622\u0671]'), '\u0627');
    value = value.replaceAll('\u0649', '\u064A');
    value = value.replaceAll('\u0629', '\u0647');
    value = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return value;
  }
}
