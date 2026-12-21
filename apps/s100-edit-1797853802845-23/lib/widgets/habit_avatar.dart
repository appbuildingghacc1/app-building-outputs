import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitAvatar extends StatelessWidget {
  const HabitAvatar({super.key, required this.habit, this.size = 46});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          habit.color.withValues(alpha: 0.16),
          scheme.surfaceContainerLow,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Text(
        habit.emoji,
        style: TextStyle(fontSize: size * 0.5),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}
