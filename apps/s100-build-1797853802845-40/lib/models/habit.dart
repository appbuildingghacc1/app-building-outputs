import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> completions;

  bool isDoneOn(DateTime date) => completions.contains(dayKey(date));

  void setDone(DateTime date, bool done) {
    final key = dayKey(date);
    if (done) {
      completions.add(key);
    } else {
      completions.remove(key);
    }
  }

  int get totalCheckIns => completions.length;
}
