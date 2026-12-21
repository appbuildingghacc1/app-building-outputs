import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/format.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onToggle,
    this.subtitle,
    this.trailing,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String resolvedSubtitle =
        subtitle ?? streakLabel(habit.streakOn(DateTime.now()));
    final Color accent = habit.color;

    return Semantics(
      button: true,
      checked: done,
      label: habit.name,
      value: resolvedSubtitle,
      child: Material(
        color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: done ? 0.24 : 0.14),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 22),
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
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        resolvedSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _CheckBadge(
                  done: done,
                  color: scheme.primary,
                  onColor: scheme.onPrimary,
                  outline: scheme.outline,
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: 2),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge({
    required this.done,
    required this.color,
    required this.onColor,
    required this.outline,
  });

  final bool done;
  final Color color;
  final Color onColor;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : Colors.transparent,
        border: Border.all(
          color: done ? color : outline,
          width: 2,
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: done ? 1 : 0,
        child: Icon(Icons.check_rounded, size: 20, color: onColor),
      ),
    );
  }
}
