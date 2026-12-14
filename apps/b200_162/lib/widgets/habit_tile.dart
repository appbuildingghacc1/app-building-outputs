import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

/// A single row in today's checklist: emoji, name, streak, last-7-days dots
/// and the completion checkbox.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
  });

  final Habit habit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final isDone = habit.isDoneOn(today);
    final streak = habit.currentStreak(today);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              _EmojiBadge(
                emoji: habit.emoji,
                color: habit.color,
                isDone: isDone,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          streak > 0
                              ? Icons.local_fire_department_rounded
                              : Icons.bolt_rounded,
                          size: 16,
                          color: streak > 0
                              ? const Color(0xFFF2994A)
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          streak > 0
                              ? '$streak day streak'
                              : 'No streak yet',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _WeekDots(habit: habit),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Checkbox(
                value: isDone,
                onChanged: (_) => onToggle(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiBadge extends StatelessWidget {
  const _EmojiBadge({
    required this.emoji,
    required this.color,
    required this.isDone,
  });

  final String emoji;
  final Color color;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDone ? 0.26 : 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: isDone ? 0.6 : 0.18),
        ),
      ),
      child: Text(emoji, style: const TextStyle(fontSize: 24)),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final days = <DateTime>[
      for (var offset = 6; offset >= 0; offset--) daysAgo(today, offset),
    ];

    return Row(
      children: [
        for (final day in days)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Tooltip(
              message: fullWeekday(day),
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: habit.isDoneOn(day)
                      ? habit.color
                      : scheme.surfaceContainerHighest,
                  border: isSameDay(day, today)
                      ? Border.all(color: habit.color, width: 2)
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
