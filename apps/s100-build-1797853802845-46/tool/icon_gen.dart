import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.symbol,
    required this.accent,
  });

  final List<int> top;
  final List<int> bottom;
  final List<int> symbol;
  final List<int> accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: <int>[11, 61, 54],
    bottom: <int>[15, 118, 110],
    symbol: <int>[240, 253, 249],
    accent: <int>[94, 234, 212],
  ),
  _Palette(
    top: <int>[30, 27, 75],
    bottom: <int>[67, 56, 202],
    symbol: <int>[245, 245, 255],
    accent: <int>[165, 180, 252],
  ),
  _Palette(
    top: <int>[20, 83, 45],
    bottom: <int>[21, 128, 61],
    symbol: <int>[240, 253, 244],
    accent: <int>[134, 239, 172],
  ),
  _Palette(
    top: <int>[76, 29, 92],
    bottom: <int>[147, 51, 234],
    symbol: <int>[253, 244, 255],
    accent: <int>[240, 171, 252],
  ),
];

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'App';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];
  final double sweep = 1.70 + (seed % 4) * 0.025;
  final double startAngle = -0.42 * math.pi;

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image opaque = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 3,
  );
  _paintBackground(opaque, palette);
  _paintSymbol(
    opaque,
    palette,
    startAngle: startAngle,
    sweep: sweep,
  );
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));

  final img.Image foreground = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  _paintSymbol(
    foreground,
    palette,
    startAngle: startAngle,
    sweep: sweep,
  );
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name ($style).');
}

int _hash(String value) {
  var hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _canvas; y++) {
    final double t = y / (_canvas - 1);
    final double baseR = _mix(palette.top[0], palette.bottom[0], t).toDouble();
    final double baseG = _mix(palette.top[1], palette.bottom[1], t).toDouble();
    final double baseB = _mix(palette.top[2], palette.bottom[2], t).toDouble();

    for (var x = 0; x < _canvas; x++) {
      final double glowDx = (x - 810) / 900;
      final double glowDy = (y - 170) / 900;
      final double glowT =
          (1 - math.sqrt(glowDx * glowDx + glowDy * glowDy)).clamp(0.0, 1.0);
      final double glow = glowT * glowT * 0.22;

      final double shadeDx = (x - 140) / 1050;
      final double shadeDy = (y - 910) / 1050;
      final double shadeT =
          (1 - math.sqrt(shadeDx * shadeDx + shadeDy * shadeDy))
              .clamp(0.0, 1.0);
      final double shade = shadeT * shadeT * 0.30;

      final int r =
          (((baseR + (palette.accent[0] - baseR) * glow) * (1 - shade)))
              .round()
              .clamp(0, 255);
      final int g =
          (((baseG + (palette.accent[1] - baseG) * glow) * (1 - shade)))
              .round()
              .clamp(0, 255);
      final int b =
          (((baseB + (palette.accent[2] - baseB) * glow) * (1 - shade)))
              .round()
              .clamp(0, 255);
      image.setPixelRgb(x, y, r, g, b);
    }
  }
}

void _paintSymbol(
  img.Image image,
  _Palette palette, {
  required double startAngle,
  required double sweep,
}) {
  const int cx = 512;
  const int cy = 512;
  const int ringRadius = 290;
  const int ringThickness = 64;

  final img.Color accent = img.ColorRgba8(
    palette.accent[0],
    palette.accent[1],
    palette.accent[2],
    255,
  );
  final img.Color symbol = img.ColorRgba8(
    palette.symbol[0],
    palette.symbol[1],
    palette.symbol[2],
    255,
  );

  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: ringRadius.toDouble(),
    startAngle: startAngle,
    endAngle: startAngle + sweep * math.pi,
    thickness: ringThickness,
    color: accent,
  );

  const int stroke = 58;
  const List<List<int>> points = <List<int>>[
    <int>[384, 520],
    <int>[470, 606],
    <int>[650, 404],
  ];
  for (var i = 0; i < points.length - 1; i++) {
    _drawThickLine(
      image,
      x1: points[i][0],
      y1: points[i][1],
      x2: points[i + 1][0],
      y2: points[i + 1][1],
      thickness: stroke,
      color: symbol,
    );
  }
}

void _drawThickLine(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, length.ceil());
  final int radius = thickness ~/ 2;

  for (var i = 0; i <= steps; i++) {
    final double t = i / steps;
    final int x = (x1 + dx * t).round();
    final int y = (y1 + dy * t).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _drawArc(
  img.Image image, {
  required int cx,
  required int cy,
  required double radius,
  required double startAngle,
  required double endAngle,
  required int thickness,
  required img.Color color,
}) {
  final int stampRadius = thickness ~/ 2;
  final double arcLength = (endAngle - startAngle).abs() * radius;
  final int steps = math.max(1, (arcLength / 1.1).ceil());

  for (var i = 0; i <= steps; i++) {
    final double angle = startAngle + (endAngle - startAngle) * (i / steps);
    final int x = (cx + radius * math.cos(angle)).round();
    final int y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: stampRadius,
      color: color,
      antialias: true,
    );
  }
}

int _mix(int a, int b, double t) => (a + (b - a) * t).round().clamp(0, 255);
