import 'dart:convert';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle {
    final trimmed = title.trim();
    return trimmed.isEmpty ? 'بدون عنوان' : trimmed;
  }

  String get preview => body.trim();

  Note copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static Note? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final id = value['id'];
    final title = value['title'];
    final body = value['body'];
    final createdAt = value['createdAt'];
    final updatedAt = value['updatedAt'];
    if (id is! String || title is! String || body is! String) {
      return null;
    }
    final created = DateTime.tryParse(createdAt is String ? createdAt : '');
    final updated = DateTime.tryParse(updatedAt is String ? updatedAt : '');
    if (created == null || updated == null) {
      return null;
    }
    return Note(
      id: id,
      title: title,
      body: body,
      createdAt: created,
      updatedAt: updated,
    );
  }

  static String encodeList(List<Note> notes) {
    return jsonEncode(notes.map((note) => note.toJson()).toList());
  }

  static List<Note> decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }
    final notes = <Note>[];
    for (final item in decoded) {
      final note = Note.fromJson(item);
      if (note != null) {
        notes.add(note);
      }
    }
    return notes;
  }
}
