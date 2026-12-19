import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
    required this.deep,
  });

  final List<int> top;
  final List<int> bottom;
  final List<int> accent;
  final List<int> deep;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: <int>[52, 56, 184],
    bottom: <int>[122, 79, 232],
    accent: <int>[123, 240, 200],
    deep: <int>[27, 31, 122],
  ),
  _Palette(
    top: <int>[0, 93, 90],
    bottom: <int>[18, 160, 127],
    accent: <int>[255, 210, 122],
    deep: <int>[0, 58, 56],
  ),
  _Palette(
    top: <int>[107, 45, 156],
    bottom: <int>[194, 71, 143],
    accent: <int>[255, 224, 122],
    deep: <int>[70, 26, 106],
  ),
  _Palette(
    top: <int>[11, 79, 156],
    bottom: <int>[43, 143, 224],
    accent: <int>[255, 221, 122],
    deep: <int>[8, 50, 102],
  ),
];

int _stableHash(String input) {
  int hash = 0x811c9dc5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);

/// Source-over blend of [rgb] at [alpha] (0..1) onto [image] at ([x], [y]).
void _blend(img.Image image, int x, int y, List<int> rgb, double alpha) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
    return;
  }
  final double sa = _clamp01(alpha);
  if (sa <= 0) {
    return;
  }
  final img.Pixel dst = image.getPixel(x, y);
  final double da = dst.a / 255.0;
  final double oa = sa + da * (1 - sa);
  if (oa <= 0) {
    return;
  }
  final double inv = da * (1 - sa);
  final int r = ((rgb[0] * sa + dst.r * inv) / oa).round().clamp(0, 255);
  final int g = ((rgb[1] * sa + dst.g * inv) / oa).round().clamp(0, 255);
  final int b = ((rgb[2] * sa + dst.b * inv) / oa).round().clamp(0, 255);
  image.setPixelRgba(x, y, r, g, b, (oa * 255).round().clamp(0, 255));
}

/// Draws a thick, round-capped capsule between two points with anti-aliasing.
void _drawCapsule(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  List<int> rgb,
  double alpha,
) {
  final int minX = math.max(0, (math.min(x1, x2) - radius - 2).floor());
  final int maxX =
      math.min(image.width - 1, (math.max(x1, x2) + radius + 2).ceil());
  final int minY = math.max(0, (math.min(y1, y2) - radius - 2).floor());
  final int maxY =
      math.min(image.height - 1, (math.max(y1, y2) + radius + 2).ceil());
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double lengthSquared = dx * dx + dy * dy;

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      double t = 0;
      if (lengthSquared > 0) {
        t = (((px - x1) * dx + (py - y1) * dy) / lengthSquared).clamp(0.0, 1.0);
      }
      final double cx = x1 + dx * t;
      final double cy = y1 + dy * t;
      final double distance = math.sqrt(
        (px - cx) * (px - cx) + (py - cy) * (py - cy),
      );
      final double coverage = _clamp01(radius + 0.5 - distance);
      if (coverage > 0) {
        _blend(image, x, y, rgb, alpha * coverage);
      }
    }
  }
}

/// Draws a circular arc (degrees, clockwise from +x) with round caps.
void _drawArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double stroke,
  required double startDeg,
  required double sweepDeg,
  required List<int> rgb,
  required double alpha,
}) {
  final double halfStroke = stroke / 2;
  final int minX = math.max(0, (cx - radius - halfStroke - 2).floor());
  final int maxX =
      math.min(image.width - 1, (cx + radius + halfStroke + 2).ceil());
  final int minY = math.max(0, (cy - radius - halfStroke - 2).floor());
  final int maxY =
      math.min(image.height - 1, (cy + radius + halfStroke + 2).ceil());

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x + 0.5 - cx;
      final double py = y + 0.5 - cy;
      final double distance = math.sqrt(px * px + py * py);
      final double radial =
          _clamp01(halfStroke + 0.5 - (distance - radius).abs());
      if (radial <= 0) {
        continue;
      }
      final double angleDeg =
          (math.atan2(py, px) * 180 / math.pi - startDeg) % 360;
      final double delta = angleDeg < 0 ? angleDeg + 360 : angleDeg;
      if (delta <= sweepDeg) {
        _blend(image, x, y, rgb, alpha * radial);
      }
    }
  }

  final double startRad = startDeg * math.pi / 180;
  final double endRad = (startDeg + sweepDeg) * math.pi / 180;
  final double capX1 = cx + radius * math.cos(startRad);
  final double capY1 = cy + radius * math.sin(startRad);
  final double capX2 = cx + radius * math.cos(endRad);
  final double capY2 = cy + radius * math.sin(endRad);
  _drawCapsule(image, capX1, capY1, capX1, capY1, halfStroke, rgb, alpha);
  _drawCapsule(image, capX2, capY2, capX2, capY2, halfStroke, rgb, alpha);
}

/// Draws the habit ring and check mark. Coordinates stay inside the central
/// 66% safe zone of the 1024 canvas.
void _drawSymbol(
  img.Image image, {
  required bool gapOnRight,
  required OffsetLike offset,
  required double alpha,
  required List<int> ringColor,
  required List<int> accentColor,
  required bool withShadow,
}) {
  final double cx = 512 + offset.dx;
  final double cy = 512 + offset.dy;
  const double radius = 286;
  const double stroke = 74;
  const double gap = 58;
  final double gapCenter = gapOnRight ? -45 : -135;
  final double startDeg = gapCenter + gap / 2;
  final double sweepDeg = 360 - gap;
  final double accentSweep = 104;

  if (withShadow) {
    const List<int> shadow = <int>[18, 20, 74];
    _drawArc(
      image,
      cx: cx,
      cy: cy + 14,
      radius: radius,
      stroke: stroke,
      startDeg: startDeg,
      sweepDeg: sweepDeg,
      rgb: shadow,
      alpha: 0.30,
    );
    _drawCheck(image, cx, cy + 14, 40, shadow, 0.30);
  }

  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    stroke: stroke,
    startDeg: startDeg,
    sweepDeg: sweepDeg,
    rgb: ringColor,
    alpha: alpha,
  );
  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    stroke: stroke,
    startDeg: startDeg + sweepDeg - accentSweep,
    sweepDeg: accentSweep,
    rgb: accentColor,
    alpha: alpha,
  );
  _drawCheck(image, cx, cy, 40, accentColor, alpha);
}

class OffsetLike {
  const OffsetLike(this.dx, this.dy);
  final double dx;
  final double dy;
}

void _drawCheck(
  img.Image image,
  double cx,
  double cy,
  double thickness,
  List<int> rgb,
  double alpha,
) {
  final double ax = cx - 124;
  final double ay = cy + 8;
  final double bx = cx - 44;
  final double by = cy + 90;
  final double ex = cx + 126;
  final double ey = cy - 86;
  _drawCapsule(image, ax, ay, bx, by, thickness, rgb, alpha);
  _drawCapsule(image, bx, by, ex, ey, thickness, rgb, alpha);
}

img.Image _buildBackground(_Palette palette, int hash) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  final double flip = (hash & 0x10) == 0 ? 0 : 1;
  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      double t = ((x / _size) * 0.55 + (y / _size) * 0.45);
      if (flip == 1) {
        t = (x / _size) * 0.35 + (y / _size) * 0.65;
      }
      final int r =
          (palette.top[0] + (palette.bottom[0] - palette.top[0]) * t).round();
      final int g =
          (palette.top[1] + (palette.bottom[1] - palette.top[1]) * t).round();
      final int b =
          (palette.top[2] + (palette.bottom[2] - palette.top[2]) * t).round();
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  // Soft tonal shapes add depth without competing with the symbol.
  _drawDisc(image, 858, 168, 420, const <int>[255, 255, 255], 0.10);
  _drawDisc(image, 138, 902, 346, palette.deep, 0.34);
  _drawDisc(image, 902, 812, 34, palette.accent, 0.85);
  _drawDisc(image, 128, 214, 18, const <int>[255, 255, 255], 0.55);
  _drawDisc(image, 176, 258, 9, const <int>[255, 255, 255], 0.40);
  return image;
}

void _drawDisc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  List<int> rgb,
  double alpha,
) {
  final int minX = math.max(0, (cx - radius - 2).floor());
  final int maxX = math.min(image.width - 1, (cx + radius + 2).ceil());
  final int minY = math.max(0, (cy - radius - 2).floor());
  final int maxY = math.min(image.height - 1, (cy + radius + 2).ceil());
  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - cx;
      final double dy = y + 0.5 - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);
      final double coverage = _clamp01(radius + 0.5 - distance);
      if (coverage > 0) {
        _blend(image, x, y, rgb, alpha * coverage);
      }
    }
  }
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final int hash = _stableHash('$name|$style');
  final _Palette palette = _palettes[hash % _palettes.length];
  final bool gapOnRight = (hash & 0x20) == 0;
  const List<int> white = <int>[255, 255, 255];

  final img.Image icon = _buildBackground(palette, hash);
  _drawSymbol(
    icon,
    gapOnRight: gapOnRight,
    offset: const OffsetLike(0, 0),
    alpha: 1,
    ringColor: white,
    accentColor: palette.accent,
    withShadow: true,
  );

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _drawSymbol(
    foreground,
    gapOnRight: gapOnRight,
    offset: const OffsetLike(0, 0),
    alpha: 1,
    ringColor: white,
    accentColor: palette.accent,
    withShadow: false,
  );

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln(
    'Generated launcher icons for "$name" (style: $style) in ${outDir.path}',
  );
}
