import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const double _cx = 512;
const double _cy = 512;

class _Palette {
  const _Palette({
    required this.deep,
    required this.deepAlt,
    required this.deepDark,
    required this.shadow,
    required this.card,
    required this.ink,
    required this.accent,
    required this.accentSoft,
    required this.check,
    required this.badge,
    required this.pendingBar,
    required this.pendingRing,
  });

  final img.Color deep;
  final img.Color deepAlt;
  final img.Color deepDark;
  final img.Color shadow;
  final img.Color card;
  final img.Color ink;
  final img.Color accent;
  final img.Color accentSoft;
  final img.Color check;
  final img.Color badge;
  final img.Color pendingBar;
  final img.Color pendingRing;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    deep: img.ColorRgba8(12, 59, 49, 255),
    deepAlt: img.ColorRgba8(18, 80, 66, 255),
    deepDark: img.ColorRgba8(7, 39, 32, 255),
    shadow: img.ColorRgba8(6, 31, 26, 255),
    card: img.ColorRgba8(241, 255, 248, 255),
    ink: img.ColorRgba8(20, 82, 68, 255),
    accent: img.ColorRgba8(31, 169, 127, 255),
    accentSoft: img.ColorRgba8(74, 214, 168, 120),
    check: img.ColorRgba8(255, 255, 255, 255),
    badge: img.ColorRgba8(255, 210, 122, 255),
    pendingBar: img.ColorRgba8(183, 214, 203, 255),
    pendingRing: img.ColorRgba8(140, 191, 176, 255),
  ),
  _Palette(
    deep: img.ColorRgba8(10, 54, 64, 255),
    deepAlt: img.ColorRgba8(14, 75, 88, 255),
    deepDark: img.ColorRgba8(6, 36, 43, 255),
    shadow: img.ColorRgba8(4, 24, 29, 255),
    card: img.ColorRgba8(240, 252, 255, 255),
    ink: img.ColorRgba8(16, 86, 98, 255),
    accent: img.ColorRgba8(26, 154, 166, 255),
    accentSoft: img.ColorRgba8(94, 214, 224, 120),
    check: img.ColorRgba8(255, 255, 255, 255),
    badge: img.ColorRgba8(255, 200, 87, 255),
    pendingBar: img.ColorRgba8(178, 211, 220, 255),
    pendingRing: img.ColorRgba8(132, 183, 194, 255),
  ),
  _Palette(
    deep: img.ColorRgba8(20, 56, 42, 255),
    deepAlt: img.ColorRgba8(28, 77, 58, 255),
    deepDark: img.ColorRgba8(10, 37, 27, 255),
    shadow: img.ColorRgba8(8, 29, 21, 255),
    card: img.ColorRgba8(245, 255, 242, 255),
    ink: img.ColorRgba8(30, 92, 62, 255),
    accent: img.ColorRgba8(74, 157, 91, 255),
    accentSoft: img.ColorRgba8(137, 214, 151, 120),
    check: img.ColorRgba8(255, 255, 255, 255),
    badge: img.ColorRgba8(255, 203, 122, 255),
    pendingBar: img.ColorRgba8(190, 214, 196, 255),
    pendingRing: img.ColorRgba8(146, 184, 155, 255),
  ),
];

int _stableHash(String value) {
  int hash = 0x811c9dc5;
  for (final int code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

int _px(double x, double scale) => (_cx + (x - _cx) * scale).round();

int _py(double y, double scale) => (_cy + (y - _cy) * scale).round();

int _len(double value, double scale) => math.max(1, (value * scale).round());

void _dot(
  img.Image image,
  double scale,
  double x,
  double y,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: _px(x, scale),
    y: _py(y, scale),
    radius: _len(radius, scale),
    color: color,
    antialias: true,
  );
}

void _rounded(
  img.Image image,
  double scale,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _px(x1, scale),
    y1: _py(y1, scale),
    x2: _px(x2, scale),
    y2: _py(y2, scale),
    radius: _len(radius, scale),
    color: color,
  );
}

void _roundLine(
  img.Image image,
  double scale,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final int ax = _px(x1, scale);
  final int ay = _py(y1, scale);
  final int bx = _px(x2, scale);
  final int by = _py(y2, scale);
  final int nib = math.max(1, (_len(thickness, scale) / 2).round());
  final double distance = math.sqrt(
    math.pow(bx - ax, 2).toDouble() + math.pow(by - ay, 2).toDouble(),
  );
  final double step = math.max(1.0, nib * 0.35);
  final int steps = math.max(1, (distance / step).ceil());

  // Stamp a round brush along the segment for smooth, rounded strokes.
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    final int x = (ax + (bx - ax) * t).round();
    final int y = (ay + (by - ay) * t).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: nib,
      color: color,
      antialias: true,
    );
  }
}

void _ring(
  img.Image image,
  double scale,
  double cx,
  double cy,
  double radius,
  double thickness,
  double startAngle,
  double sweep,
  img.Color color,
) {
  final int centerX = _px(cx, scale);
  final int centerY = _py(cy, scale);
  final double pathRadius = radius * scale;
  final int nib = _len(thickness / 2, scale);
  final double step = math.max(1.5, nib * 0.5);
  final int steps = math.max(8, (sweep.abs() * pathRadius / step).ceil());

  for (int i = 0; i <= steps; i++) {
    final double angle = startAngle + sweep * (i / steps);
    final int x = (centerX + math.cos(angle) * pathRadius).round();
    final int y = (centerY + math.sin(angle) * pathRadius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: nib,
      color: color,
      antialias: true,
    );
  }
}

// Recreates a checklist symbol in a Material 3 Expressive mood: a rounded
// task card with checked rows and a warm add badge, drawn from primitives.
void _drawGlyph(
  img.Image image,
  double scale,
  _Palette p, {
  bool withShadow = true,
}) {
  if (withShadow) {
    _rounded(image, scale, 232, 204, 836, 876, 128, p.shadow);
  }

  _rounded(image, scale, 212, 178, 812, 846, 124, p.card);

  const List<double> rowY = <double>[326, 512, 698];
  const List<double> barEnd = <double>[706, 672, 610];
  const List<bool> done = <bool>[true, true, false];

  for (int i = 0; i < rowY.length; i++) {
    final double y = rowY[i];

    if (done[i]) {
      _dot(image, scale, 326, y, 46, p.accent);
      _roundLine(image, scale, 301, y + 4, 321, y + 23, 15, p.check);
      _roundLine(image, scale, 321, y + 23, 356, y - 19, 15, p.check);
      _rounded(image, scale, 414, y - 22, barEnd[i], y + 22, 22, p.ink);
    } else {
      _ring(
        image,
        scale,
        326,
        y,
        39,
        14,
        0,
        math.pi * 2,
        p.pendingRing,
      );
      _rounded(image, scale, 414, y - 22, barEnd[i], y + 22, 22, p.pendingBar);
    }
  }

  // Warm add badge tucked into the card corner.
  _dot(image, scale, 806, 214, 104, p.deep);
  _dot(image, scale, 806, 214, 86, p.badge);
  _roundLine(image, scale, 776, 214, 836, 214, 22, p.deep);
  _roundLine(image, scale, 806, 184, 806, 244, 22, p.deep);
}

void _drawBackground(img.Image image, _Palette p) {
  img.fill(image, color: p.deep);

  _dot(image, 1, 878, 132, 340, p.deepAlt);
  _dot(image, 1, 116, 956, 300, p.deepDark);
  _ring(image, 1, 152, 152, 82, 22, 0, math.pi * 2, p.accentSoft);
  _dot(image, 1, 136, 812, 22, p.accentSoft);
  _dot(image, 1, 924, 842, 16, p.badge);
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 24-0';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final int seed = _stableHash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final img.Image icon = img.Image(width: _canvas, height: _canvas, numChannels: 3);
  _drawBackground(icon, palette);
  _drawGlyph(icon, 1.0, palette);

  final img.Image foreground =
      img.Image(width: _canvas, height: _canvas, numChannels: 4);
  _drawGlyph(foreground, 0.78, palette);

  final Directory outDir = Directory('assets/icon')..createSync(recursive: true);
  final File iconFile = File('${outDir.path}/app_icon.png');
  final File foregroundFile =
      File('${outDir.path}/app_icon_foreground.png');
  iconFile.writeAsBytesSync(img.encodePng(icon));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  // Verify the adaptive foreground stayed inside the central 66% safe zone.
  int minX = _canvas;
  int minY = _canvas;
  int maxX = -1;
  int maxY = -1;
  for (final img.Pixel pixel in foreground) {
    if (pixel.a > 0) {
      minX = math.min(minX, pixel.x);
      minY = math.min(minY, pixel.y);
      maxX = math.max(maxX, pixel.x);
      maxY = math.max(maxY, pixel.y);
    }
  }
  final int safeMin = (_canvas * 0.17).floor();
  final int safeMax = (_canvas * 0.83).ceil();
  final bool insideSafeZone =
      minX >= safeMin && minY >= safeMin && maxX <= safeMax && maxY <= safeMax;

  stdout.writeln(
    'icon_gen: "$name" / "$style" -> palette ${seed % _palettes.length}, '
    'foreground bounds ($minX,$minY)-($maxX,$maxY), '
    'safe zone ${insideSafeZone ? "ok" : "OVERFLOW"}',
  );
}
