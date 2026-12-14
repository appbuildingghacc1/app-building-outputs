import 'package:flutter/material.dart';

import 'workout_log.dart';

String _formatWeight(double weight) {
  if (weight <= 0) return 'Bodyweight';
  final rounded = weight == weight.roundToDouble()
      ? weight.toStringAsFixed(0)
      : weight.toStringAsFixed(1);
  return '$rounded kg';
}

String _formatVolume(double volume) {
  return volume == volume.roundToDouble()
      ? volume.toStringAsFixed(0)
      : volume.toStringAsFixed(1);
}

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Add exercise',
            icon: const Icon(Icons.add),
            onPressed: () => _addExercise(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExercise(context),
        icon: const Icon(Icons.add),
        label: const Text('Exercise'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (BuildContext context, Widget? child) {
          if (log.isEmpty) {
            return _EmptyState(onAdd: () => _addExercise(context));
          }
          final exercises = log.exercises;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: <Widget>[
              _SummaryCard(log: log),
              const SizedBox(height: 8),
              for (int i = 0; i < exercises.length; i++)
                _ExerciseCard(
                  index: i,
                  exercise: exercises[i],
                  onAddSet: () => _addSet(context, exercises[i]),
                  onRemoveExercise: () =>
                      _confirmRemoveExercise(context, exercises[i]),
                  onRemoveSet: (int setIndex) =>
                      log.removeSet(exercises[i], setIndex),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addExercise(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('New exercise'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Bench Press',
          ),
          onSubmitted: (String value) => Navigator.pop(ctx, value.trim()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) {
      log.addExercise(name);
    }
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final entry = await showDialog<SetEntry>(
      context: context,
      builder: (BuildContext ctx) => _AddSetDialog(exerciseName: exercise.name),
    );
    if (entry != null) {
      log.addSet(exercise, entry);
    }
  }

  Future<void> _confirmRemoveExercise(
    BuildContext context,
    Exercise exercise,
  ) async {
    final sets = exercise.sets.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: Text(
          '"${exercise.name}" and its $sets '
          '${sets == 1 ? 'logged set' : 'logged sets'} will be removed.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      log.removeExercise(exercise);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
        child: Row(
          children: <Widget>[
            _Stat(value: '${log.totalSets}', label: 'Sets'),
            _Stat(value: '${log.totalReps}', label: 'Reps'),
            _Stat(value: _formatVolume(log.totalVolume), label: 'Volume kg'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.index,
    required this.exercise,
    required this.onAddSet,
    required this.onRemoveExercise,
    required this.onRemoveSet,
  });

  final int index;
  final Exercise exercise;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;
  final ValueChanged<int> onRemoveSet;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int sets = exercise.sets.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: <Widget>[
            ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: Text('${index + 1}'),
              ),
              title: Text(
                exercise.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '$sets ${sets == 1 ? 'set' : 'sets'} · '
                '${exercise.totalReps} reps',
              ),
              trailing: IconButton(
                tooltip: 'Remove exercise',
                icon: const Icon(Icons.delete_outline),
                onPressed: onRemoveExercise,
              ),
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Text(
                  'No sets logged yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (int i = 0; i < exercise.sets.length; i++)
                _SetRow(
                  index: i,
                  entry: exercise.sets[i],
                  onRemove: () => onRemoveSet(i),
                ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton.icon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add set'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.entry,
    required this.onRemove,
  });

  final int index;
  final SetEntry entry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        children: <Widget>[
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Set ${index + 1}',
              style: theme.textTheme.labelMedium,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${entry.reps} reps',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          Text(
            _formatWeight(entry.weight),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            tooltip: 'Remove set',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog({required this.exerciseName});

  final String exerciseName;

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _reps = TextEditingController();
  final TextEditingController _weight = TextEditingController();

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.pop(
      context,
      SetEntry(
        reps: int.parse(_reps.text.trim()),
        weight: double.tryParse(_weight.text.trim()) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add set — ${widget.exerciseName}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _reps,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                prefixIcon: Icon(Icons.repeat),
              ),
              validator: (String? value) {
                final int? reps = int.tryParse(value?.trim() ?? '');
                if (reps == null || reps <= 0) {
                  return 'Enter a rep count';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Weight kg (optional)',
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (String? value) {
                final String text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final double? weight = double.tryParse(text);
                if (weight == null || weight < 0) {
                  return 'Enter a valid weight';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add set'),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.fitness_center,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add an exercise to start logging sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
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
