import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_labels.dart';

class HabitAvatar extends StatelessWidget {
  const HabitAvatar({
    super.key,
    required this.emoji,
    this.highlighted = false,
    this.background,
    this.size = 44,
  });

  final String emoji;
  final bool highlighted;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.habitPalette;
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background ??
              (highlighted
                  ? palette.successContainer
                  : scheme.surfaceContainerHighest),
          shape: BoxShape.circle,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              emoji,
              style: TextStyle(fontSize: size * 0.46, height: 1),
            ),
          ),
        ),
      ),
    );
  }
}

class WeekDotRow extends StatelessWidget {
  const WeekDotRow({
    super.key,
    required this.history,
    required this.today,
  });

  final List<bool> history;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final days = <DateTime>[
      for (var offset = 6; offset >= 0; offset -= 1)
        DateTime(today.year, today.month, today.day - offset),
    ];

    return Row(
      children: [
        for (var index = 0; index < days.length; index += 1)
          Expanded(
            child: Semantics(
              label:
                  '${fullDate(days[index])}: ${index < history.length && history[index] ? 'completed' : 'not completed'}',
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: index < history.length && history[index]
                            ? palette.success
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: index < history.length && history[index]
                              ? palette.success
                              : scheme.outlineVariant,
                          width: 1.5,
                        ),
                      ),
                      child: index < history.length && history[index]
                          ? Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: palette.onSuccess,
                            )
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shortWeekday(days[index]),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
