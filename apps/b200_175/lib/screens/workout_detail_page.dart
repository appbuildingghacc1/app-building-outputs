import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';
import '../workout_log.dart';

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    super.key,
    required this.log,
    required this.workout,
  });

  final WorkoutLog log;
  final Workout workout;

  Future<void> _addExercise(BuildContext context) async {
    String name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add exercise'),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => name = value,
          onSubmitted: (value) => Navigator.of(ctx).pop(value.trim()),
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Deadlift',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(name.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) {
      return;
    }
    log.addExercise(workout, result);
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    String repsText = '';
    String weightText = '';
    final result = await showDialog<(int, double)>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Add set · ${exercise.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                onChanged: (value) => repsText = value,
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  hintText: 'e.g. 10',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) => weightText = value,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  hintText: 'optional',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final reps = int.tryParse(repsText.trim());
                if (reps == null || reps <= 0) {
                  return;
                }
                final weight = double.tryParse(weightText.trim()) ?? 0;
                Navigator.of(ctx).pop((reps, weight));
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
    if (result == null) {
      return;
    }
    log.addSet(workout, exercise, reps: result.$1, weight: result.$2);
  }

  Future<void> _confirmRemoveExercise(
    BuildContext context,
    Exercise exercise,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${exercise.name}?'),
        content: const Text('All sets for this exercise will be deleted.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      log.removeExercise(workout, exercise);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(workout.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExercise(context),
        icon: const Icon(Icons.playlist_add),
        label: const Text('Exercise'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          if (workout.exercises.isEmpty) {
            return _EmptyDetail(onAdd: () => _addExercise(context));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              _DetailSummary(workout: workout),
              const SizedBox(height: 12),
              for (final exercise in workout.exercises)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ExerciseCard(
                    exercise: exercise,
                    onAddSet: () => _addSet(context, exercise),
                    onRemove: () => _confirmRemoveExercise(context, exercise),
                    onRemoveSet: (set) =>
                        log.removeSet(workout, exercise, set),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailSummary extends StatelessWidget {
  const _DetailSummary({required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final volume = formatWeight(workout.totalVolume);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            formatDate(workout.date),
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _MiniStat(
                label: 'Exercises',
                value: '${workout.exercises.length}',
              ),
              _MiniStat(label: 'Sets', value: '${workout.totalSets}'),
              _MiniStat(label: 'Reps', value: '${workout.totalReps}'),
              _MiniStat(
                label: 'Volume',
                value: volume.isEmpty ? '—' : '$volume kg',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onRemove,
    required this.onRemoveSet,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final VoidCallback onRemove;
  final ValueChanged<WorkoutSet> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${exercise.sets.length} sets · '
                        '${exercise.totalReps} reps',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
          if (exercise.sets.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'No sets logged yet. Add your first set below.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                index: i + 1,
                set: exercise.sets[i],
                onRemove: () => onRemoveSet(exercise.sets[i]),
              ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: TextButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weight = formatWeight(set.weight);
    final detail =
        weight.isEmpty ? '${set.reps} reps' : '${set.reps} reps × $weight kg';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 14,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              '$index',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(detail, style: theme.textTheme.bodyLarge)),
          IconButton(
            tooltip: 'Remove set',
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _EmptyDetail extends StatelessWidget {
  const _EmptyDetail({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('📋', style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add an exercise, then log each set with its reps and weight.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
