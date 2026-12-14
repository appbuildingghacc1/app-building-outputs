import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog.seeded() {
    final now = DateTime.now();
    _workouts.add(
      Workout(
        name: 'Push Day',
        date: now,
        exercises: <Exercise>[
          Exercise(
            name: 'Bench Press',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 10, weight: 60),
              WorkoutSet(reps: 8, weight: 70),
            ],
          ),
          Exercise(
            name: 'Overhead Press',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 12, weight: 30),
            ],
          ),
        ],
      ),
    );
    _workouts.add(
      Workout(
        name: 'Leg Day',
        date: now.subtract(const Duration(days: 2)),
        exercises: <Exercise>[
          Exercise(
            name: 'Back Squat',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 8, weight: 80),
              WorkoutSet(reps: 8, weight: 85),
              WorkoutSet(reps: 6, weight: 90),
            ],
          ),
        ],
      ),
    );
  }

  final List<Workout> _workouts = <Workout>[];

  List<Workout> get workouts => List<Workout>.unmodifiable(_workouts);

  void addWorkout({
    required String name,
    DateTime? date,
    List<Exercise>? exercises,
  }) {
    _workouts.insert(
      0,
      Workout(
        name: name,
        date: date ?? DateTime.now(),
        exercises: exercises,
      ),
    );
    notifyListeners();
  }

  void removeWorkout(Workout workout) {
    _workouts.remove(workout);
    notifyListeners();
  }

  void addExercise(Workout workout, String name) {
    workout.exercises.add(Exercise(name: name));
    notifyListeners();
  }

  void removeExercise(Workout workout, Exercise exercise) {
    workout.exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(
    Workout workout,
    Exercise exercise, {
    required int reps,
    double weight = 0,
  }) {
    exercise.sets.add(WorkoutSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void removeSet(Workout workout, Exercise exercise, WorkoutSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }
}
