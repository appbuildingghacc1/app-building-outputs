import 'package:flutter/foundation.dart';

import '../utils/date_utils.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.completedOn,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> completedOn;

  bool isDone(DateTime day) => completedOn.contains(dateKey(day));

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
    Set<String>? completedOn,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      completedOn: completedOn ?? this.completedOn,
    );
  }
}

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

const List<String> habitEmojiChoices = [
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '🧹',
  '💊',
  '✍️',
  '☀️',
];

const List<int> habitColorValues = [
  0xFF2F6FED,
  0xFF0E8A6B,
  0xFFB3541E,
  0xFF7A4FD6,
  0xFFB3265C,
];

const List<String> habitColorNames = [
  'Blue',
  'Green',
  'Orange',
  'Purple',
  'Berry',
];
