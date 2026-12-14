import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);

  double get totalVolume =>
      _exercises.fold(0.0, (sum, exercise) => sum + exercise.totalVolume);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, double weight, int reps) {
    if (!_exercises.contains(exercise)) return;
    exercise.sets.add(ExerciseSet(weight: weight, reps: reps));
    notifyListeners();
  }

  void removeSet(Exercise exercise, int index) {
    if (index < 0 || index >= exercise.sets.length) return;
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _exercises.clear();
    notifyListeners();
  }
}
