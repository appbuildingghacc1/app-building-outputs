import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 94';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$name|${style.toLowerCase()}');

  Directory('assets/icon').createSync(recursive: true);

  final img.Image icon = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _paintBackground(icon, seed);
  _drawSymbol(
    icon,
    cx: _canvas / 2,
    cy: _canvas / 2 + 6,
    scale: 1.08,
    shadow: true,
  );
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _clearTransparent(foreground);
  _drawSymbol(
    foreground,
    cx: _canvas / 2,
    cy: _canvas / 2,
    scale: 0.9,
    shadow: false,
  );
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

int _stableHash(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

void _clearTransparent(img.Image image) {
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      image.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

void _paintBackground(img.Image image, int seed) {
  const double topR = 11;
  const double topG = 44;
  const double topB = 41;
  const double bottomR = 28;
  const double bottomG = 106;
  const double bottomB = 89;
  const double glowR = 86;
  const double glowG = 214;
  const double glowB = 176;

  final double glowX = 410 + (seed % 7) * 24.0;
  final double glowY = 392 + ((seed ~/ 7) % 7) * 22.0;

  for (int y = 0; y < image.height; y++) {
    final double ty = y / (image.height - 1);
    for (int x = 0; x < image.width; x++) {
      final double tx = x / (image.width - 1);
      double t = (tx * 0.48 + ty * 0.52).clamp(0.0, 1.0);
      t = t * t * (3 - 2 * t);

      double r = _lerp(topR, bottomR, t);
      double g = _lerp(topG, bottomG, t);
      double b = _lerp(topB, bottomB, t);

      final double dx = x - glowX;
      final double dy = y - glowY;
      final double dist = math.sqrt(dx * dx + dy * dy) / 660.0;
      if (dist < 1) {
        final double glow = math.pow(1 - dist, 2.1).toDouble() * 0.42;
        r = _lerp(r, glowR, glow);
        g = _lerp(g, glowG, glow);
        b = _lerp(b, glowB, glow);
      }

      final double vx = (x - _canvas / 2) / (_canvas / 2);
      final double vy = (y - _canvas / 2) / (_canvas / 2);
      final double vignette = ((vx * vx + vy * vy) * 0.075).clamp(0.0, 0.22);
      r *= 1 - vignette;
      g *= 1 - vignette;
      b *= 1 - vignette;

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }

  _drawRing(
    image,
    cx: 152,
    cy: 148,
    radius: 172,
    thickness: 10,
    color: img.ColorRgba8(196, 255, 238, 26),
  );
  _drawRing(
    image,
    cx: 878,
    cy: 884,
    radius: 236,
    thickness: 14,
    color: img.ColorRgba8(196, 255, 238, 22),
  );
  _drawRing(
    image,
    cx: 878,
    cy: 884,
    radius: 152,
    thickness: 8,
    color: img.ColorRgba8(196, 255, 238, 18),
  );
}

void _drawSymbol(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required bool shadow,
}) {
  final double radius = 300 * scale;
  final double thickness = 24 * scale;

  if (shadow) {
    _drawRing(
      image,
      cx: cx,
      cy: cy + 12 * scale,
      radius: radius,
      thickness: thickness + 10 * scale,
      color: img.ColorRgba8(3, 18, 16, 55),
    );
  }

  _drawRing(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: thickness,
    color: img.ColorRgba8(202, 255, 240, 86),
  );

  _drawRing(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    thickness: thickness,
    color: img.ColorRgba8(165, 247, 216, 255),
    start: -math.pi / 2,
    sweep: math.pi * 1.5,
  );

  _drawCheck(image, cx: cx, cy: cy, scale: scale, shadow: shadow);
}

void _drawRing(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required img.Color color,
  double start = 0,
  double sweep = math.pi * 2,
}) {
  final double half = thickness / 2;
  final double outer = radius + half + 1;
  final int minX = math.max(0, (cx - outer).floor());
  final int maxX = math.min(image.width - 1, (cx + outer).ceil());
  final int minY = math.max(0, (cy - outer).floor());
  final int maxY = math.min(image.height - 1, (cy + outer).ceil());
  final bool full = sweep >= math.pi * 2 - 0.0001;
  final double baseAlpha = color.a / 255.0;
  final double end = start + sweep;
  final double startX = cx + math.cos(start) * radius;
  final double startY = cy + math.sin(start) * radius;
  final double endX = cx + math.cos(end) * radius;
  final double endY = cy + math.sin(end) * radius;

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      final double dx = px - cx;
      final double dy = py - cy;
      final double dist = math.sqrt(dx * dx + dy * dy);
      double distanceToRing;

      if (full) {
        distanceToRing = (dist - radius).abs();
      } else {
        final double angle = (math.atan2(dy, dx) - start) % (math.pi * 2);
        if (angle <= sweep) {
          distanceToRing = (dist - radius).abs();
        } else {
          final double dsx = px - startX;
          final double dsy = py - startY;
          final double dex = px - endX;
          final double dey = py - endY;
          distanceToRing = math.sqrt(
            math.min(
              dsx * dsx + dsy * dsy,
              dex * dex + dey * dey,
            ),
          );
        }
      }

      final double coverage = (half + 0.5 - distanceToRing).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      _blendPixel(
        image,
        x,
        y,
        color.r.toDouble(),
        color.g.toDouble(),
        color.b.toDouble(),
        baseAlpha * coverage,
      );
    }
  }
}

void _drawCheck(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required bool shadow,
}) {
  final double radius = 28 * scale;
  final List<math.Point<double>> points = <math.Point<double>>[
    math.Point<double>(-126 * scale, 10 * scale),
    math.Point<double>(-38 * scale, 100 * scale),
    math.Point<double>(146 * scale, -106 * scale),
  ];

  if (shadow) {
    final img.Color shadowColor = img.ColorRgba8(4, 22, 19, 52);
    final double offset = 14 * scale;
    for (int i = 0; i < points.length - 1; i++) {
      _drawCapsule(
        image,
        cx + points[i].x,
        cy + points[i].y + offset,
        cx + points[i + 1].x,
        cy + points[i + 1].y + offset,
        radius,
        shadowColor,
      );
    }
  }

  final img.Color checkColor = img.ColorRgba8(246, 255, 251, 255);
  for (int i = 0; i < points.length - 1; i++) {
    _drawCapsule(
      image,
      cx + points[i].x,
      cy + points[i].y,
      cx + points[i + 1].x,
      cy + points[i + 1].y,
      radius,
      checkColor,
    );
  }
}

void _drawCapsule(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  img.Color color,
) {
  final int minX = math.max(0, (math.min(x1, x2) - radius - 1).floor());
  final int maxX =
      math.min(image.width - 1, (math.max(x1, x2) + radius + 1).ceil());
  final int minY = math.max(0, (math.min(y1, y2) - radius - 1).floor());
  final int maxY =
      math.min(image.height - 1, (math.max(y1, y2) + radius + 1).ceil());
  final double dx = x2 - x1;
  final double dy = y2 - y1;
  final double lengthSquared = dx * dx + dy * dy;
  final double baseAlpha = color.a / 255.0;

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x + 0.5 - x1;
      final double py = y + 0.5 - y1;
      final double t = lengthSquared == 0
          ? 0.0
          : ((px * dx + py * dy) / lengthSquared).clamp(0.0, 1.0);
      final double ox = px - dx * t;
      final double oy = py - dy * t;
      final double dist = math.sqrt(ox * ox + oy * oy);
      final double coverage = (radius + 0.5 - dist).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      _blendPixel(
        image,
        x,
        y,
        color.r.toDouble(),
        color.g.toDouble(),
        color.b.toDouble(),
        baseAlpha * coverage,
      );
    }
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  double sr,
  double sg,
  double sb,
  double sa,
) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height || sa <= 0) {
    return;
  }
  final img.Pixel dst = image.getPixel(x, y);
  final double da = dst.a / 255.0;
  final double outA = sa + da * (1 - sa);
  if (outA <= 0) {
    return;
  }
  final double outR = (sr * sa + dst.r * da * (1 - sa)) / outA;
  final double outG = (sg * sa + dst.g * da * (1 - sa)) / outA;
  final double outB = (sb * sa + dst.b * da * (1 - sa)) / outA;
  image.setPixelRgba(
    x,
    y,
    outR.round().clamp(0, 255),
    outG.round().clamp(0, 255),
    outB.round().clamp(0, 255),
    (outA * 255).round().clamp(0, 255),
  );
}
