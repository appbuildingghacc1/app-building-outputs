import 'package:flutter/material.dart';

import 'dialogs.dart';
import 'models.dart';
import 'workout_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final WorkoutLog _log = WorkoutLog();

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const AddExerciseDialog(),
    );
    if (name != null) _log.addExercise(name);
  }

  Future<void> _addSet(Exercise exercise) async {
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    final result = await showDialog<SetInput>(
      context: context,
      builder: (context) => AddSetDialog(
        exerciseName: exercise.name,
        prefillWeight: last?.weight,
        prefillReps: last?.reps,
      ),
    );
    if (result != null) {
      _log.addSet(exercise, result.weight, result.reps);
    }
  }

  Future<void> _confirmRemoveExercise(Exercise exercise) async {
    final count = exercise.sets.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: Text(
          'This deletes ${exercise.name} and its $count logged set(s).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) _log.removeExercise(exercise);
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout log?'),
        content: const Text('Every exercise and set will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) _log.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        actions: [
          AnimatedBuilder(
            animation: _log,
            builder: (context, _) => IconButton(
              tooltip: 'Clear log',
              onPressed: _log.isEmpty ? null : _confirmClear,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: AnimatedBuilder(
        animation: _log,
        builder: (context, _) {
          if (_log.isEmpty) return _EmptyState(onAdd: _addExercise);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _SummaryCard(log: _log),
              const SizedBox(height: 8),
              for (final exercise in _log.exercises)
                ExerciseCard(
                  exercise: exercise,
                  onAddSet: () => _addSet(exercise),
                  onRemove: () => _confirmRemoveExercise(exercise),
                  onRemoveSet: (index) => _log.removeSet(exercise, index),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.onAddSet,
    required this.onRemove,
    required this.onRemoveSet,
  });

  final Exercise exercise;
  final VoidCallback onAddSet;
  final VoidCallback onRemove;
  final ValueChanged<int> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exercise.sets.isEmpty
                            ? 'No sets yet'
                            : '${exercise.sets.length} sets • '
                                '${exercise.totalReps} reps • '
                                '${formatWeight(exercise.totalVolume)} kg volume',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (exercise.sets.isNotEmpty)
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                index: i,
                set: exercise.sets[i],
                onRemove: () => onRemoveSet(i),
              ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add),
                  label: const Text('Add set'),
                ),
                if (exercise.sets.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      'Top ${formatWeight(exercise.topWeight)} kg',
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
              ],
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
  final ExerciseSet set;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Text(
              '${index + 1}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${formatWeight(set.weight)} kg × ${set.reps} reps',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          IconButton(
            tooltip: 'Remove set',
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: _Stat(
                icon: Icons.layers_outlined,
                label: 'Sets',
                value: '${log.totalSets}',
              ),
            ),
            Expanded(
              child: _Stat(
                icon: Icons.repeat,
                label: 'Reps',
                value: '${log.totalReps}',
              ),
            ),
            Expanded(
              child: _Stat(
                icon: Icons.fitness_center,
                label: 'Volume',
                value: '${formatWeight(log.totalVolume)} kg',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add an exercise, then log each set with its weight and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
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

String formatWeight(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(1);
}
