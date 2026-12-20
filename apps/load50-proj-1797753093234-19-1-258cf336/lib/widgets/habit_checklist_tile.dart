import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.now,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime now;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final done = habit.isCompletedOn(now);
    final accent = HabitPalette.accentOn(habit.color, brightness);
    final onAccent = HabitPalette.onAccent(accent);
    final streak = habit.currentStreak(now);
    final status = done
        ? (streak > 1 ? 'Done today. $streak day streak.' : 'Done today.')
        : (streak > 0
            ? 'Not done yet. $streak day streak.'
            : 'Not done yet. Start a streak.');
    final tileColor = done
        ? Color.alphaBlend(
            accent.withValues(alpha: 0.09),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $status',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done ? accent.withValues(alpha: 0.38) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onToggle();
              },
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: done
                            ? accent
                            : HabitPalette.tint(habit.color, brightness),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        habit.icon,
                        size: 26,
                        color: done ? onAccent : accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (streak > 0) ...[
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 15,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              Expanded(
                                child: Text(
                                  status,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: done ? accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: done ? accent : scheme.outlineVariant,
                          width: 2,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                                opacity: animation, child: child),
                          );
                        },
                        child: done
                            ? Icon(
                                Icons.check_rounded,
                                key: ValueKey('done-${habit.id}'),
                                color: onAccent,
                                size: 28,
                              )
                            : SizedBox(
                                key: ValueKey('todo-${habit.id}'),
                                width: 0,
                                height: 0,
                              ),
                      ),
                    ),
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
