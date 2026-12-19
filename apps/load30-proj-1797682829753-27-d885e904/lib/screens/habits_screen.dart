import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../dates.dart';
import '../models.dart';
import '../widgets/common.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  void _deleteHabit(BuildContext context, Habit habit) {
    final HabitDeletion? deletion = controller.removeHabit(habit.id);
    if (deletion == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.restoreHabit(deletion),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = controller.habits;
        final double horizontal = pagePaddingFor(context);

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.spa_rounded,
                      title: 'Start with one small thing',
                      message:
                          'Add a habit you can finish in a few minutes. You can always make it bigger later.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    Text(
                      'Small steps, repeated daily.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Your routines',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _HabitManageCard(
                          habit: habit,
                          streak: controller.streakFor(habit),
                          onEdit: () => onEditHabit(habit),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitTone tone = HabitTones.at(habit.toneIndex);
    final Color streakColor =
        streak > 0 ? tone.accent(theme.brightness) : scheme.onSurfaceVariant;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: <Widget>[
              HabitBadge(
                iconIndex: habit.iconIndex,
                toneIndex: habit.toneIndex,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      repeatLabel(habit.weekdays),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          streak > 0
                              ? Icons.local_fire_department_rounded
                              : Icons.local_fire_department_outlined,
                          size: 18,
                          color: streakColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            streakLabel(streak),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: streakColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'More options for ${habit.name}',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (_HabitMenuAction action) {
                  if (action == _HabitMenuAction.edit) {
                    onEdit();
                  } else {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) {
                  return <PopupMenuEntry<_HabitMenuAction>>[
                    const PopupMenuItem<_HabitMenuAction>(
                      value: _HabitMenuAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit habit',
                      ),
                    ),
                    PopupMenuItem<_HabitMenuAction>(
                      value: _HabitMenuAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete habit',
                        color: scheme.error,
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color foreground = color ?? Theme.of(context).colorScheme.onSurface;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 22, color: color ?? foreground),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: foreground)),
      ],
    );
  }
}
