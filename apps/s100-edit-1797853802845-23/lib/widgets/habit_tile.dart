import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import 'add_habit_sheet.dart';
import 'habit_avatar.dart';

/// A checklist row for the Today screen.
class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.date});

  final Habit habit;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDoneOn(date);
    final int streak = habit.currentStreak(DateTime.now());

    void toggle() {
      HapticFeedback.selectionClick();
      HabitScope.read(context).toggle(habit, date);
    }

    final Color foreground = done ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color secondary = done
        ? scheme.onPrimaryContainer.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      button: true,
      toggled: done,
      label: '${habit.name}, ${done ? 'done' : 'not done'} for today',
      onTap: toggle,
      child: ExcludeSemantics(
        child: Material(
          color: done ? scheme.primaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
              child: Row(
                children: <Widget>[
                  HabitAvatar(habit: habit),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: foreground,
                            decoration: done ? TextDecoration.lineThrough : null,
                            decorationColor: foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Icon(
                              streak > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.local_fire_department_outlined,
                              size: 16,
                              color: streak > 0
                                  ? (done
                                      ? scheme.onPrimaryContainer
                                      : scheme.primary)
                                  : secondary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streak > 0
                                    ? '$streak day streak'
                                    : 'Start a streak today',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: secondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  _CheckCircle(done: done, onTap: toggle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done, required this.onTap});

  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? scheme.primary : Colors.transparent,
                border: Border.all(
                  color: done ? scheme.primary : scheme.outline,
                  width: 2,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 20, color: scheme.onPrimary)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// A management row for the Habits screen.
class HabitManageTile extends StatelessWidget {
  const HabitManageTile({super.key, required this.habit});

  final Habit habit;

  Future<void> _confirmDelete(BuildContext context, HabitStore store) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete this habit?'),
          content: Text(
            '${habit.name} and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.remove(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(DateTime.now());

    return Card(
      child: InkWell(
        onTap: () => showHabitSheet(context, habit: habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: <Widget>[
              HabitAvatar(habit: habit, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${habit.totalCompletions} check-ins'
                      '${streak > 0 ? '  ·  $streak day streak' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (String value) {
                  if (value == 'edit') {
                    showHabitSheet(context, habit: habit);
                  } else if (value == 'delete') {
                    _confirmDelete(context, store);
                  }
                },
                itemBuilder: (BuildContext context) =>
                    const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded, size: 20),
                        SizedBox(width: 12),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
