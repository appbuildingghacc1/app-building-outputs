import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_labels.dart';
import 'emoji_bubble.dart';

/// One row of today's checklist.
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(habit.colorValue);
    final Color cardColor =
        done ? scheme.primaryContainer : scheme.surfaceContainerHigh;
    final Color textColor = done ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color mutedColor = done
        ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    final BorderRadius radius = BorderRadius.circular(18);

    return Semantics(
      container: true,
      button: true,
      checked: done,
      label: habit.name,
      hint: done
          ? 'Completed today. Double tap to mark as not done.'
          : 'Not done yet. Double tap to mark as done.',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: radius,
          border: Border.all(
            color: done
                ? scheme.primary.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.55),
            width: done ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: ExcludeSemantics(
                child: Row(
                  children: <Widget>[
                    EmojiBubble(
                      emoji: habit.emoji,
                      color: accent,
                      size: 48,
                      background: done
                          ? scheme.surface.withValues(alpha: 0.85)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Icon(
                                streak > 0
                                    ? Icons.local_fire_department_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color: mutedColor,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  streak > 0
                                      ? '${dayStreakLabel(streak)} streak'
                                      : 'Start a streak today',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _CheckIndicator(done: done),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckIndicator extends StatelessWidget {
  const _CheckIndicator({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: done ? scheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        border: done
            ? null
            : Border.all(color: scheme.outline, width: 2),
      ),
      child: AnimatedScale(
        scale: done ? 1 : 0.4,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Icon(
          Icons.check_rounded,
          size: 22,
          color: done ? scheme.onPrimary : Colors.transparent,
        ),
      ),
    );
  }
}
