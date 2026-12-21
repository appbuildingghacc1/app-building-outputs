import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.label,
    this.size = 76,
    this.strokeWidth = 8,
    this.color,
    this.trackColor,
    this.labelStyle,
  });

  final double value;
  final String label;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: value.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              color: color ?? scheme.primary,
              backgroundColor:
                  trackColor ?? scheme.surfaceContainerHighest,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size * 0.22),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: labelStyle ??
                    Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
