import 'package:flutter/material.dart';

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    required this.colorValue,
    this.size = 48,
  });

  final String emoji;
  final int colorValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = Color(colorValue);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: isDark ? 0.30 : 0.15),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.noScaling,
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.5, height: 1.0),
        ),
      ),
    );
  }
}
