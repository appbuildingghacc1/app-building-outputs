import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDone(habit);
    final int streak = store.currentStreak(habit);
    final BorderRadius borderRadius = BorderRadius.circular(18);
    final Color onHabitColor =
        ThemeData.estimateBrightnessForColor(habit.color) == Brightness.dark
            ? Colors.white
            : const Color(0xFF10231F);
    final String status = streak > 0
        ? '$streak day${streak == 1 ? '' : 's'} streak'
        : done
            ? 'Done today'
            : 'Ready when you are';

    return Semantics(
      button: true,
      label: '${habit.name}, ${done ? 'done' : 'not done'} today',
      child: Material(
        color: done
            ? Color.alphaBlend(
                habit.color.withValues(alpha: 0.10),
                scheme.surfaceContainerHigh,
              )
            : scheme.surfaceContainerHigh,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: () {
            HapticFeedback.selectionClick();
            store.toggle(habit);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: habit.color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child:
                      Text(habit.emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? habit.color : Colors.transparent,
                    border: Border.all(
                      color: done ? habit.color : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 24, color: onHabitColor)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
