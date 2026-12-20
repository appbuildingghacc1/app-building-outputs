import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 108,
    this.caption = 'done',
  });

  final double value;
  final double size;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final double clamped = value.clamp(0.0, 1.0);
    final int percent = (clamped * 100).round();

    return Semantics(
      label: 'Daily progress',
      value: '$percent percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double animated, Widget? child) {
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: animated,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: colors.onPrimaryContainer.withValues(
                      alpha: 0.16,
                    ),
                    color: colors.primary,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      caption,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color:
                            colors.onPrimaryContainer.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
