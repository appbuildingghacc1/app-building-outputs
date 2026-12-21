import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/emoji.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final checkColor = theme.brightness == Brightness.dark
        ? const Color(0xFF0B2B1D)
        : Colors.white;

    return Semantics(
      button: true,
      label: '${habit.name}, ${done ? 'done' : 'not done'}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: done
                        ? palette.successContainer
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: emojiTextStyle(),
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
                          color: done
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: streak > 0
                                ? palette.success
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? '$streak-day streak'
                                  : 'Ready for a fresh start',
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
                Checkbox(
                  value: done,
                  onChanged: (_) => onToggle(),
                  shape: const CircleBorder(),
                  side: BorderSide(color: scheme.outline, width: 2),
                  activeColor: palette.success,
                  checkColor: checkColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
