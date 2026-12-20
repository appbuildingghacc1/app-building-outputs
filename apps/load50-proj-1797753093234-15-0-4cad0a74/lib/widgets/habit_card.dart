import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'emoji_badge.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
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
    final streakLabel = streak == 0 ? 'No streak yet' : '$streak-day streak';
    final visualStreak =
        streak == 0 ? streakLabel : '$streak\u2011day\u00A0streak';
    final status = done ? 'Done today' : 'Not done yet';

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $status. $streakLabel.',
      onTap: onToggle,
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                EmojiBadge(emoji: habit.emoji, colorValue: habit.colorValue),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.local_fire_department_rounded,
                              size: 16,
                              color: done
                                  ? scheme.success
                                  : streak > 0
                                      ? scheme.tertiary
                                      : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '$status ·\u00A0$visualStreak',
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
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: done ? scheme.success : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? scheme.success : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            color: scheme.onSuccess,
                            size: 26,
                          )
                        : const SizedBox(key: ValueKey('todo')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
