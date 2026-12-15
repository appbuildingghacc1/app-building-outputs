import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/parking_spot.dart';
import '../theme/carspot_theme.dart';
import '../utils/route_geometry.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.origin,
    required this.destination,
    required this.progress,
    this.height = 180,
    this.semanticLabel,
  });

  final GeoPoint origin;
  final GeoPoint destination;
  final double progress;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mapColors = CarSpotColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final target = progress.clamp(0.0, 1.0);

    return Semantics(
      container: true,
      image: true,
      label: semanticLabel ??
          'Map preview from your location to the saved parking spot.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final size = Size(constraints.maxWidth, height);
              final geometry = _RouteGeometry(
                origin: origin,
                destination: destination,
                size: size,
              );
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(end: target),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 720),
                curve: Curves.easeInOutCubic,
                builder: (BuildContext context, double animatedProgress, _) {
                  final walker = geometry.pointAt(animatedProgress);
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _RouteMapPainter(
                            geometry: geometry,
                            progress: animatedProgress,
                            mapColors: mapColors,
                            scheme: theme.colorScheme,
                          ),
                        ),
                      ),
                      Positioned(
                        left: geometry.end.dx - 29,
                        top: geometry.end.dy - 56,
                        child: _DestinationPin(
                          pinColor: theme.colorScheme.tertiary,
                          carBackground: theme.colorScheme.onTertiary,
                          carColor: theme.colorScheme.tertiary,
                        ),
                      ),
                      Positioned(
                        left: walker.dx - 19,
                        top: walker.dy - 19,
                        child: _WalkerMarker(
                          background: theme.colorScheme.primary,
                          foreground: theme.colorScheme.onPrimary,
                          border: theme.colorScheme.surface,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RouteGeometry {
  factory _RouteGeometry({
    required GeoPoint origin,
    required GeoPoint destination,
    required Size size,
  }) {
    final control = routeControlPoint(origin, destination);
    final rawStart = Offset(origin.longitude, -origin.latitude);
    final rawControl = Offset(control.longitude, -control.latitude);
    final rawEnd = Offset(destination.longitude, -destination.latitude);

    final rawPoints = <Offset>[rawStart, rawControl, rawEnd];
    var minX = rawPoints.first.dx;
    var maxX = rawPoints.first.dx;
    var minY = rawPoints.first.dy;
    var maxY = rawPoints.first.dy;
    for (final point in rawPoints.skip(1)) {
      minX = math.min(minX, point.dx);
      maxX = math.max(maxX, point.dx);
      minY = math.min(minY, point.dy);
      maxY = math.max(maxY, point.dy);
    }

    final spanX = math.max(maxX - minX, 1e-7);
    final spanY = math.max(maxY - minY, 1e-7);
    const padLeft = 34.0;
    const padRight = 34.0;
    const padTop = 68.0;
    const padBottom = 34.0;
    final innerWidth = math.max(size.width - padLeft - padRight, 1.0);
    final innerHeight = math.max(size.height - padTop - padBottom, 1.0);
    final scale = math.min(innerWidth / spanX, innerHeight / spanY);
    final drawnWidth = spanX * scale;
    final drawnHeight = spanY * scale;
    final offsetX = padLeft + (innerWidth - drawnWidth) / 2;
    final offsetY = padTop + (innerHeight - drawnHeight) / 2;

    Offset project(Offset raw) {
      return Offset(
        offsetX + (raw.dx - minX) * scale,
        offsetY + (maxY - raw.dy) * scale,
      );
    }

    return _RouteGeometry._(
      start: project(rawStart),
      control: project(rawControl),
      end: project(rawEnd),
    );
  }

  const _RouteGeometry._({
    required this.start,
    required this.control,
    required this.end,
  });

  final Offset start;
  final Offset control;
  final Offset end;

  Path get path {
    return Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
  }

  Offset pointAt(double t) {
    final clamped = t.clamp(0.0, 1.0);
    final u = 1 - clamped;
    return Offset(
      u * u * start.dx +
          2 * u * clamped * control.dx +
          clamped * clamped * end.dx,
      u * u * start.dy +
          2 * u * clamped * control.dy +
          clamped * clamped * end.dy,
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter({
    required this.geometry,
    required this.progress,
    required this.mapColors,
    required this.scheme,
  });

  final _RouteGeometry geometry;
  final double progress;
  final CarSpotColors mapColors;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = mapColors.mapSurface,
    );

    final water = Path()
      ..moveTo(w * 0.78, h)
      ..quadraticBezierTo(w * 0.84, h * 0.82, w, h * 0.76)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(water, Paint()..color = mapColors.mapWater);

    final blockPaint = Paint()..color = mapColors.mapBlock;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.06, w * 0.22, h * 0.26),
        const Radius.circular(12),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.74, h * 0.44, w * 0.19, h * 0.25),
        const Radius.circular(12),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.68, w * 0.23, h * 0.24),
        const Radius.circular(12),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.56, h * 0.76, w * 0.12, h * 0.18),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.08, w * 0.22, h * 0.30),
        const Radius.circular(22),
      ),
      Paint()..color = mapColors.mapPark,
    );

    final mainRoadA = Path()
      ..moveTo(w * 0.36, -12)
      ..cubicTo(w * 0.44, h * 0.30, w * 0.28, h * 0.62, w * 0.42, h + 12);
    _paintRoad(canvas, mainRoadA, edgeWidth: 24, roadWidth: 15);

    final mainRoadB = Path()
      ..moveTo(-12, h * 0.62)
      ..quadraticBezierTo(w * 0.48, h * 0.47, w + 12, h * 0.59);
    _paintRoad(canvas, mainRoadB, edgeWidth: 24, roadWidth: 15);

    final sideRoadA = Path()
      ..moveTo(w * 0.72, -12)
      ..quadraticBezierTo(w * 0.64, h * 0.42, w * 0.90, h + 12);
    _paintRoad(canvas, sideRoadA, edgeWidth: 16, roadWidth: 9);

    final sideRoadB = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..quadraticBezierTo(w * 0.64, h * 0.15, w + 12, h * 0.18);
    _paintRoad(canvas, sideRoadB, edgeWidth: 13, roadWidth: 7);

    final lanePaint = Paint()
      ..color = mapColors.mapRoadEdge.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_dashedPath(mainRoadA, dash: 7, gap: 9), lanePaint);
    canvas.drawPath(_dashedPath(mainRoadB, dash: 7, gap: 9), lanePaint);

    final routePath = geometry.path;
    canvas.drawCircle(
      geometry.end,
      24,
      Paint()..color = scheme.tertiary.withValues(alpha: 0.16),
    );
    final walkerHalo = geometry.pointAt(progress);
    canvas.drawCircle(
      walkerHalo,
      26,
      Paint()..color = scheme.primary.withValues(alpha: 0.14),
    );

    final haloPaint = Paint()
      ..color = scheme.surface.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(routePath, haloPaint);

    final upcomingPaint = Paint()
      ..color = scheme.primary.withValues(alpha: 0.60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      _dashedPath(routePath, dash: 8, gap: 7),
      upcomingPaint,
    );

    if (progress > 0.001) {
      final walkedPaint = Paint()
        ..color = scheme.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final metric in routePath.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
          walkedPaint,
        );
      }
    }
  }

  void _paintRoad(
    Canvas canvas,
    Path path, {
    required double edgeWidth,
    required double roadWidth,
  }) {
    final edgePaint = Paint()
      ..color = mapColors.mapRoadEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = edgeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roadPaint = Paint()
      ..color = mapColors.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, edgePaint);
    canvas.drawPath(path, roadPaint);
  }

  Path _dashedPath(Path source, {required double dash, required double gap}) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        result.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += dash + gap;
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.geometry.start != geometry.start ||
        oldDelegate.geometry.control != geometry.control ||
        oldDelegate.geometry.end != geometry.end ||
        oldDelegate.mapColors != mapColors ||
        oldDelegate.scheme != scheme;
  }
}

class _DestinationPin extends StatelessWidget {
  const _DestinationPin({
    required this.pinColor,
    required this.carBackground,
    required this.carColor,
  });

  final Color pinColor;
  final Color carBackground;
  final Color carColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        alignment: Alignment.topCenter,
        children: <Widget>[
          Icon(Icons.location_on_rounded, size: 58, color: pinColor),
          Positioned(
            top: 8,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: carBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.directions_car_filled_rounded,
                size: 18,
                color: carColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalkerMarker extends StatelessWidget {
  const _WalkerMarker({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Icon(Icons.directions_walk_rounded, size: 20, color: foreground),
    );
  }
}
