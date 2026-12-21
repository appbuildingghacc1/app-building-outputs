import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.emoji,
  });

  final String id;
  final String title;
  final String emoji;

  Habit copyWith({String? title, String? emoji}) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
    );
  }
}

@immutable
class HabitDraft {
  const HabitDraft({required this.title, required this.emoji});

  final String title;
  final String emoji;
}
