import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.paletteIndex,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int iconIndex;
  final int paletteIndex;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    int? iconIndex,
    int? paletteIndex,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      paletteIndex: paletteIndex ?? this.paletteIndex,
      createdAt: createdAt,
    );
  }
}
