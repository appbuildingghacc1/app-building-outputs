import 'package:flutter/foundation.dart';

class SetEntry {
  SetEntry({required this.reps, required this.weight});

  final int reps;
  final double weight;

  double get volume => reps * weight;
}

class Exercise {
  Exercise({required this.name, List<SetEntry>? sets})
      : sets = sets ?? <SetEntry>[];

  final String name;
  final List<SetEntry> sets;

  int get totalReps => sets.fold(0, (sum, entry) => sum + entry.reps);

  double get volume => sets.fold(0.0, (sum, entry) => sum + entry.volume);
}

class WorkoutLog extends ChangeNotifier {
  WorkoutLog();

  factory WorkoutLog.seeded() {
    return WorkoutLog()
      .._exercises.addAll(<Exercise>[
        Exercise(name: 'Bench Press', sets: <SetEntry>[
          SetEntry(reps: 10, weight: 60),
          SetEntry(reps: 8, weight: 70),
          SetEntry(reps: 6, weight: 80),
        ]),
        Exercise(name: 'Squat', sets: <SetEntry>[
          SetEntry(reps: 12, weight: 100),
          SetEntry(reps: 10, weight: 110),
        ]),
        Exercise(name: 'Pull Ups', sets: <SetEntry>[
          SetEntry(reps: 12, weight: 0),
          SetEntry(reps: 10, weight: 0),
        ]),
      ]);
  }

  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, exercise) => sum + exercise.volume);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    if (_exercises.remove(exercise)) {
      notifyListeners();
    }
  }

  void addSet(Exercise exercise, SetEntry set) {
    exercise.sets.add(set);
    notifyListeners();
  }

  void removeSet(Exercise exercise, int index) {
    if (index >= 0 && index < exercise.sets.length) {
      exercise.sets.removeAt(index);
      notifyListeners();
    }
  }
}
