import 'package:flutter/material.dart';

import '../models.dart';

class HabitGlyphBadge extends StatelessWidget {
  const HabitGlyphBadge({super.key, required this.habit, this.size = 48});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final accent = habit.accent.resolve(brightness);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(
            alpha: brightness == Brightness.dark ? 0.22 : 0.14,
          ),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(habit.glyph.icon, color: accent, size: size * 0.54),
      ),
    );
  }
}
