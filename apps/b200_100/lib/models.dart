class ExerciseSet {
  ExerciseSet({required this.weight, required this.reps});

  double weight;
  int reps;
}

class Exercise {
  Exercise({required this.name, List<ExerciseSet>? sets})
      : sets = sets ?? <ExerciseSet>[];

  final String name;
  final List<ExerciseSet> sets;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  double get totalVolume =>
      sets.fold(0.0, (sum, set) => sum + set.weight * set.reps);

  double get topWeight =>
      sets.isEmpty ? 0 : sets.map((set) => set.weight).reduce((a, b) => a > b ? a : b);
}
