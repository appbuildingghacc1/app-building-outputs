import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.store,
    required this.day,
    this.onRemove,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime day;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDoneOn(day);
    final int streak = habit.streak();
    final Color success = successColor(context);
    final Color onSuccess = onSuccessColor(context);
    final Color successContainer = successContainerColor(context);

    void toggle() {
      HapticFeedback.selectionClick();
      store.toggleHabit(habit, day);
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: done ? successContainer : scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: done ? success : scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department
                                : Icons.circle_outlined,
                            size: 16,
                            color: streak > 0
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? '$streak day streak'
                                  : 'Start a streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  checked: done,
                  label: done
                      ? 'Mark ${habit.name} as not done'
                      : 'Mark ${habit.name} as done',
                  child: InkResponse(
                    onTap: toggle,
                    radius: 28,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? success : Colors.transparent,
                        border: Border.all(
                          color: done ? success : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        done ? Icons.check : Icons.add,
                        color: done ? onSuccess : scheme.onSurfaceVariant,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                if (onRemove != null)
                  PopupMenuButton<String>(
                    tooltip: 'More options',
                    icon: Icon(
                      Icons.more_vert,
                      color: scheme.onSurfaceVariant,
                    ),
                    onSelected: (String value) {
                      if (value == 'remove') {
                        onRemove!();
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'remove',
                        child: Text('Remove habit'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
