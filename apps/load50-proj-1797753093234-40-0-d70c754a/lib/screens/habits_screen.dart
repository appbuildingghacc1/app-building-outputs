import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  Future<void> _openEditor(BuildContext context, {Habit? habit}) async {
    final bool? saved = await showHabitEditorSheet(
      context,
      tracker: tracker,
      habit: habit,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(habit == null ? 'Habit added.' : 'Habit updated.'),
          ),
        );
    }
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final RemovedHabit? removed = tracker.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              tracker.restoreHabit(removed);
              HapticFeedback.selectionClick();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = tracker.habits;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar(
          title: PageTitle('Habits'),
          titleSpacing: 0,
          pinned: true,
          toolbarHeight: 68,
        ),
        SliverToBoxAdapter(
          child: PageContent(
            children: <Widget>[
              Text(
                'Build your routine',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Small actions, repeated daily. Tap a habit to edit it, or open its menu to remove it.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (habits.isEmpty)
                EmptyStateCard(
                  icon: Icons.playlist_add_check_rounded,
                  title: 'No habits yet',
                  message:
                      'Add one small habit and it will appear on your daily checklist.',
                  actionLabel: 'Create a habit',
                  actionIcon: Icons.add_rounded,
                  onAction: () => _openEditor(context),
                )
              else ...<Widget>[
                PrimaryButton(
                  label: 'New habit',
                  icon: Icons.add_rounded,
                  onPressed: () => _openEditor(context),
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Your habits',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      habits.length == 1
                          ? '1 habit'
                          : '${habits.length} habits',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < habits.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 12),
                  _HabitManageCard(
                    habit: habits[i],
                    currentStreak: tracker.currentStreak(habits[i]),
                    onEdit: () => _openEditor(context, habit: habits[i]),
                    onDelete: () => _deleteHabit(context, habits[i]),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.currentStreak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int currentStreak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final Color accentContainer = habit.accent.container(brightness);
    final Color accentOn = habit.accent.onContainer(brightness);
    final String streakLabel = currentStreak == 0
        ? 'Start a streak today'
        : currentStreak == 1
            ? '1-day streak'
            : '$currentStreak-day streak';
    final Color flameColor = brightness == Brightness.light
        ? const Color(0xFF9A5B00)
        : const Color(0xFFFFD180);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accentContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(habit.icon, size: 26, color: accentOn),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (habit.cue.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          habit.cue,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 17,
                            color: currentStreak > 0
                                ? flameColor
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streakLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: currentStreak > 0
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert_rounded),
                padding: const EdgeInsets.all(12),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.edit_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<_HabitMenuAction>(
                      value: _HabitMenuAction.delete,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Delete',
                            style: TextStyle(color: scheme.error),
                          ),
                        ],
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
