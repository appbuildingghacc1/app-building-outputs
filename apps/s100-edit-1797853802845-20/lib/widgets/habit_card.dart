import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.completed,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor = completed
        ? Color.alphaBlend(
            scheme.secondaryContainer.withValues(alpha: 0.55),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final foreground =
        completed ? scheme.onSecondaryContainer : scheme.onSurface;
    final supporting = completed
        ? scheme.onSecondaryContainer.withValues(alpha: 0.78)
        : scheme.onSurfaceVariant;
    final iconBackground =
        completed ? scheme.secondary.withValues(alpha: 0.18) : scheme.primaryContainer;
    final iconForeground =
        completed ? scheme.onSecondaryContainer : scheme.onPrimaryContainer;

    return Semantics(
      container: true,
      button: true,
      toggled: completed,
      label: '${habit.title}, ${habit.minutes} minutes',
      hint: completed ? 'Marks this habit as not done' : 'Marks this habit as done',
      child: ExcludeSemantics(
        child: Card(
          color: cardColor,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(habit.icon, color: iconForeground, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                            decorationColor: supporting,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: supporting,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${habit.minutes} min',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: supporting,
                                  ),
                                ),
                              ],
                            ),
                            if (completed)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: scheme.onPrimary,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Done',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                        color: scheme.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: completed ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: completed ? scheme.primary : scheme.outline,
                        width: 1.8,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey<bool>(true),
                              color: scheme.onPrimary,
                              size: 26,
                            )
                          : const SizedBox(key: ValueKey<bool>(false)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
