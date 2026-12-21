import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
}
