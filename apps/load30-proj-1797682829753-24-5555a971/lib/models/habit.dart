class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;

  Habit copyWith({String? name, String? emoji, int? colorIndex}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}
