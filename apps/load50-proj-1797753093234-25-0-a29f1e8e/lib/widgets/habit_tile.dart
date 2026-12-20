import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    this.onTap,
    this.trailing,
    this.subtitle,
  });

  final Habit habit;
  final bool done;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final detail = subtitle ?? _streakLabel();

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: habit.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(
          habit.name,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: scheme.onSurfaceVariant,
            color: done ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            detail,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: trailing ??
            Checkbox(
              value: done,
              onChanged: onTap == null ? null : (_) => onTap!(),
              activeColor: habit.color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
      ),
    );
  }

  String _streakLabel() {
    final streak = habit.currentStreak(DateTime.now());
    if (done) {
      return streak > 1 ? 'Done today · $streak day streak' : 'Done today';
    }
    if (streak == 0) return 'Not started yet';
    return '$streak day streak waiting';
  }
}
