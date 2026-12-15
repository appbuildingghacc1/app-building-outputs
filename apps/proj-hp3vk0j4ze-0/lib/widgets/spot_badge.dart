import 'package:flutter/material.dart';

import '../models/parking_spot.dart';

String spotKindLabel(SpotKind kind) {
  return switch (kind) {
    SpotKind.garage => 'Garage',
    SpotKind.street => 'Street',
    SpotKind.lot => 'Parking lot',
    SpotKind.driveway => 'Driveway',
    SpotKind.campus => 'Campus',
  };
}

IconData spotKindIcon(SpotKind kind) {
  return switch (kind) {
    SpotKind.garage => Icons.garage_rounded,
    SpotKind.street => Icons.add_road_rounded,
    SpotKind.lot => Icons.local_parking_rounded,
    SpotKind.driveway => Icons.home_work_rounded,
    SpotKind.campus => Icons.apartment_rounded,
  };
}

({Color background, Color foreground}) spotKindColors(
  ColorScheme scheme,
  SpotKind kind,
) {
  return switch (kind) {
    SpotKind.garage => (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
      ),
    SpotKind.street => (
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
      ),
    SpotKind.lot => (
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
      ),
    SpotKind.driveway => (
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurface,
      ),
    SpotKind.campus => (
        background: scheme.primaryFixedDim,
        foreground: scheme.onPrimaryFixed,
      ),
  };
}

class SpotKindBadge extends StatelessWidget {
  const SpotKindBadge({
    super.key,
    required this.kind,
    this.size = 48,
  });

  final SpotKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = spotKindColors(scheme, kind);
    return Semantics(
      label: '${spotKindLabel(kind)} parking',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(
          spotKindIcon(kind),
          size: size * 0.52,
          color: colors.foreground,
        ),
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
