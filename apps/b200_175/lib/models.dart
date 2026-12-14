class WorkoutSet {
  WorkoutSet({required this.reps, this.weight = 0});

  final int reps;
  final double weight;
}

class Exercise {
  Exercise({required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String name;
  final List<WorkoutSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);
  double get totalVolume =>
      sets.fold(0.0, (sum, set) => sum + set.reps * set.weight);
}

class Workout {
  Workout({required this.name, required this.date, List<Exercise>? exercises})
      : exercises = exercises ?? <Exercise>[];

  final String name;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);
  double get totalVolume =>
      exercises.fold(0.0, (sum, e) => sum + e.totalVolume);
}
