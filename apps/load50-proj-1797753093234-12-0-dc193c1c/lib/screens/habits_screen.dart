import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/feedback.dart';
import '../widgets/habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddHabit(BuildContext context) async {
    HapticFeedback.selectionClick();
    final result = await HabitSheet.show(context, store: store);
    if (result != null && context.mounted) {
      showAppSnackBar(context, result.message);
    }
  }

  Future<void> _openEditHabit(BuildContext context, Habit habit) async {
    HapticFeedback.selectionClick();
    final result = await HabitSheet.show(context, store: store, habit: habit);
    if (result != null && context.mounted) {
      showAppSnackBar(context, result.message);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-ins will be removed from your history too. This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    HapticFeedback.mediumImpact();
    store.deleteHabit(habit.id);
    if (context.mounted) {
      showAppSnackBar(context, '${habit.name} deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              expandedHeight: largeAppBarHeight(context),
              title: const Text('Habits'),
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: EmptyState(
                    emoji: '🧩',
                    title: 'No habits yet',
                    message:
                        'Start with one small thing you can repeat tomorrow. You can add more any time.',
                    action: FilledButton.icon(
                      onPressed: () => _openAddHabit(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add your first habit'),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    Text(
                      '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your routine',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap a habit to edit it. New habits show up on Today right away.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openAddHabit(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    for (final part in DayPart.values)
                      ..._buildPartSection(context, part, habits),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Deleting a habit also clears its check-ins.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _buildPartSection(
    BuildContext context,
    DayPart part,
    List<Habit> habits,
  ) {
    final partHabits =
        habits.where((habit) => habit.part == part).toList(growable: false);
    if (partHabits.isEmpty) return const <Widget>[];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: Row(
          children: <Widget>[
            Icon(part.icon, size: 19, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(part.label, style: theme.textTheme.titleMedium),
              ),
            ),
            Text(
              '${partHabits.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      for (var i = 0; i < partHabits.length; i++) ...<Widget>[
        if (i > 0) const SizedBox(height: 8),
        _HabitManageTile(
          habit: partHabits[i],
          doneToday: store.isDone(partHabits[i].id),
          onEdit: () => _openEditHabit(context, partHabits[i]),
          onDelete: () => _confirmDelete(context, partHabits[i]),
        ),
      ],
    ];
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.doneToday,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final bool doneToday;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.of(habit.colorIndex);
    final accentBackground = accent.withValues(
      alpha: scheme.brightness == Brightness.light ? 0.14 : 0.26,
    );

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    habit.emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 24, height: 1.1),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${habit.part.label} · ${doneToday ? 'Done today' : 'Not done yet'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete ${habit.name}',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
