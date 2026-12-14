import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';
import '../workout_log.dart';
import 'workout_detail_page.dart';

class WorkoutListPage extends StatelessWidget {
  const WorkoutListPage({super.key, required this.log});

  final WorkoutLog log;

  Future<void> _createWorkout(BuildContext context) async {
    String name = '';
    final created = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New workout'),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => name = value,
          onSubmitted: (value) => Navigator.of(ctx).pop(value.trim()),
          decoration: const InputDecoration(
            labelText: 'Workout name',
            hintText: 'e.g. Upper Body',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(name.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (created == null) {
      return;
    }
    final title =
        created.isEmpty ? 'Workout ${log.workouts.length + 1}' : created;
    log.addWorkout(name: title);
  }

  Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${workout.name}"?'),
        content: const Text('This removes the workout and all of its sets.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      log.removeWorkout(workout);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lift Log'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('💪', style: theme.textTheme.headlineSmall),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createWorkout(context),
        icon: const Icon(Icons.add),
        label: const Text('Workout'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final workouts = log.workouts;
          if (workouts.isEmpty) {
            return const _EmptyLog();
          }
          final totalSets =
              workouts.fold<int>(0, (sum, w) => sum + w.totalSets);
          final totalReps =
              workouts.fold<int>(0, (sum, w) => sum + w.totalReps);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              _SummaryBanner(
                workouts: workouts.length,
                sets: totalSets,
                reps: totalReps,
              ),
              const SizedBox(height: 12),
              for (final workout in workouts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _WorkoutCard(
                    workout: workout,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            WorkoutDetailPage(log: log, workout: workout),
                      ),
                    ),
                    onDelete: () => _confirmDelete(context, workout),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({
    required this.workouts,
    required this.sets,
    required this.reps,
  });

  final int workouts;
  final int sets;
  final int reps;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          _SummaryStat(value: '$workouts', label: 'workouts'),
          _SummaryStat(value: '$sets', label: 'sets'),
          _SummaryStat(value: '$reps', label: 'reps'),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({
    required this.workout,
    required this.onOpen,
    required this.onDelete,
  });

  final Workout workout;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      workout.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete workout',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
              Text(
                formatDate(workout.date),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _StatChip(
                      icon: Icons.fitness_center,
                      label: '${workout.exercises.length} exercises',
                    ),
                    _StatChip(
                      icon: Icons.layers_outlined,
                      label: '${workout.totalSets} sets',
                    ),
                    _StatChip(
                      icon: Icons.repeat,
                      label: '${workout.totalReps} reps',
                    ),
                  ],
                ),
              ),
              if (workout.exercises.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    workout.exercises.map((e) => e.name).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _EmptyLog extends StatelessWidget {
  const _EmptyLog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('🏋️', style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            Text('No workouts yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to log your first session and start '
              'tracking sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
