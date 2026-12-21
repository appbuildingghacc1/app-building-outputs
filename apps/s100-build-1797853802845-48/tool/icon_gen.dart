import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
  });

  final List<int> top;
  final List<int> bottom;
  final List<int> accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(top: <int>[15, 61, 50], bottom: <int>[31, 94, 77], accent: <int>[242, 166, 90]),
  _Palette(top: <int>[13, 55, 55], bottom: <int>[27, 88, 86], accent: <int>[242, 140, 107]),
  _Palette(top: <int>[18, 60, 47], bottom: <int>[38, 104, 84], accent: <int>[111, 194, 232]),
  _Palette(top: <int>[22, 58, 44], bottom: <int>[44, 100, 76], accent: <int>[233, 196, 106]),
];

int _stableHash(String value) {
  int hash = 0x811c9dc5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgba(List<int> channels, [int alpha = 255]) =>
    img.ColorRgba8(channels[0], channels[1], channels[2], alpha);

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, (length / 2).ceil());
  final int radius = (thickness / 2).round();
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _check(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double scale,
  required int thickness,
  required img.Color color,
}) {
  int px(double x) => centerX + (x * scale).round();
  int py(double y) => centerY + (y * scale).round();
  _thickLine(
    image,
    px(-20),
    py(0),
    px(-5),
    py(16),
    thickness,
    color,
  );
  _thickLine(
    image,
    px(-5),
    py(16),
    px(23),
    py(-16),
    thickness,
    color,
  );
}

void _drawSymbol(img.Image canvas, _Palette palette) {
  final img.Color white = img.ColorRgba8(246, 250, 247, 255);
  final img.Color brand = img.ColorRgba8(46, 107, 94, 255);
  final img.Color pending = img.ColorRgba8(213, 233, 224, 255);
  final img.Color pendingLine = img.ColorRgba8(176, 204, 192, 255);
  final img.Color accent = _rgba(palette.accent);
  final img.Color shadow = img.ColorRgba8(7, 36, 29, 72);

  img.fillRect(
    canvas,
    x1: 248,
    y1: 248,
    x2: 800,
    y2: 800,
    radius: 132,
    color: shadow,
  );

  img.fillRect(
    canvas,
    x1: 236,
    y1: 232,
    x2: 788,
    y2: 784,
    radius: 132,
    color: white,
  );

  const List<int> rowY = <int>[346, 468, 590];
  for (int i = 0; i < rowY.length; i++) {
    final int y = rowY[i];
    final bool completed = i < 2;
    img.fillCircle(
      canvas,
      x: 352,
      y: y,
      radius: 46,
      color: completed ? brand : pending,
      antialias: true,
    );
    if (completed) {
      _check(
        canvas,
        centerX: 352,
        centerY: y,
        scale: 1.0,
        thickness: 15,
        color: white,
      );
    }
    img.fillRect(
      canvas,
      x1: 432,
      y1: y - 15,
      x2: 676,
      y2: y + 15,
      radius: 15,
      color: completed ? brand : pendingLine,
    );
  }

  img.fillCircle(
    canvas,
    x: 748,
    y: 732,
    radius: 94,
    color: accent,
    antialias: true,
  );
  _check(
    canvas,
    centerX: 748,
    centerY: 732,
    scale: 1.3,
    thickness: 20,
    color: img.ColorRgba8(255, 255, 255, 255),
  );
}

img.Image _buildForeground(_Palette palette) {
  final img.Image canvas = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(canvas, palette);
  return canvas;
}

img.Image _buildOpaque(_Palette palette, int hash) {
  final img.Image canvas = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  final int shift = ((hash >> 5) % 61) - 30;
  final img.Color top = _rgba(palette.top);
  final img.Color bottom = _rgba(palette.bottom);
  for (int y = 0; y < 1024; y++) {
    final double t = y / 1023.0;
    final img.Color line = img.ColorRgba8(
      (top.r + (bottom.r - top.r) * t).round(),
      (top.g + (bottom.g - top.g) * t).round(),
      (top.b + (bottom.b - top.b) * t).round(),
      255,
    );
    img.fillRect(canvas, x1: 0, y1: y, x2: 1023, y2: y, color: line);
  }

  img.fillCircle(
    canvas,
    x: 862 + shift,
    y: 138,
    radius: 320,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 118,
    y: 918 - shift,
    radius: 292,
    color: img.ColorRgba8(4, 26, 20, 64),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 132 + shift,
    y: 132,
    radius: 24,
    color: _rgba(palette.accent, 120),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 898,
    y: 884,
    radius: 16,
    color: _rgba(palette.accent, 110),
    antialias: true,
  );

  _drawSymbol(canvas, palette);
  return canvas;
}

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 48';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final int hash = _stableHash('$displayName|$style');
  final _Palette palette = _palettes[hash % _palettes.length];

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final img.Image opaque = _buildOpaque(palette, hash);
  final img.Image foreground = _buildForeground(palette);

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated icon for "$displayName" ($style) with accent '
    '#${palette.accent.map((int c) => c.toRadixString(16).padLeft(2, '0')).join()}',
  );
}
