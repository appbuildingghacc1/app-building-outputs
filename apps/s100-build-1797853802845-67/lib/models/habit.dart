class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
    );
  }
}
