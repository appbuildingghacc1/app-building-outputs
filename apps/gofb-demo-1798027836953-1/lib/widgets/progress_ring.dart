import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.semanticsLabel,
    this.size = 80,
    this.strokeWidth = 8,
    this.color,
    this.trackColor,
    this.center,
  });

  final double value;
  final String semanticsLabel;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = value.clamp(0.0, 1.0);
    final activeColor = color ?? scheme.primary;
    final background = trackColor ?? scheme.surfaceContainerHighest;
    final percent = (progress * 100).round();

    return Semantics(
      label: semanticsLabel,
      value: '$percent%',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return CircularProgressIndicator(
                      value: animatedValue,
                      strokeWidth: strokeWidth,
                      strokeCap: StrokeCap.round,
                      color: activeColor,
                      backgroundColor: background,
                    );
                  },
                ),
              ),
              center ??
                  Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
