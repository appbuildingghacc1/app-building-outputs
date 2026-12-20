import 'package:flutter/material.dart';

/// Returns a foreground color that stays readable on top of [accent].
Color onHabitAccent(Color accent) =>
    accent.computeLuminance() > 0.42 ? const Color(0xFF1A1A1A) : Colors.white;

/// Rounded emoji badge tinted with the habit's accent color.
class EmojiBubble extends StatelessWidget {
  const EmojiBubble({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 48,
    this.background,
  });

  final String emoji;
  final Color color;
  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color tint = background ??
        color.withValues(alpha: isDark ? 0.30 : 0.16);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.5, height: 1.0),
        ),
      ),
    );
  }
}
