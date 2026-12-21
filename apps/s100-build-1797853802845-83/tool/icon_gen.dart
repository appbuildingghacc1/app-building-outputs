// Generates the launcher icon for Stress 83.
//
// Usage: dart run tool/icon_gen.dart <display name> <design style>
//
// The symbol is a circular progress ring with a check mark, matching a daily
// habit checklist. The same name and style always produce the same icon.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = 512;
const double _ringRadius = 286;
const double _ringThickness = 62;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 83';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(name, style);

  final background = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(background, color: palette.background);

  img.fillCircle(
    background,
    x: 812,
    y: 168,
    radius: 420,
    color: palette.glow,
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 168,
    y: 872,
    radius: 360,
    color: palette.shade,
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 700,
    y: 930,
    radius: 190,
    color: palette.glow,
    antialias: true,
  );

  _drawSymbol(
    background,
    ringBase: palette.ringBase,
    accent: palette.accent,
    check: palette.check,
    dot: palette.dot,
  );

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));

  _drawSymbol(
    foreground,
    ringBase: palette.ringBase,
    accent: palette.accent,
    check: palette.check,
    dot: palette.dot,
  );

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote assets/icon/app_icon.png');
  stdout.writeln('Wrote assets/icon/app_icon_foreground.png');
}

void _drawSymbol(
  img.Image image, {
  required img.Color ringBase,
  required img.Color accent,
  required img.Color check,
  required img.Color dot,
}) {
  _drawArc(
    image,
    start: 0,
    sweep: math.pi * 2,
    thickness: _ringThickness,
    color: ringBase,
  );

  const startAngle = -math.pi / 2;
  const sweepAngle = math.pi * 1.4;
  _drawArc(
    image,
    start: startAngle,
    sweep: sweepAngle,
    thickness: _ringThickness,
    color: accent,
  );

  final endX =
      (_center + _ringRadius * math.cos(startAngle + sweepAngle)).round();
  final endY =
      (_center + _ringRadius * math.sin(startAngle + sweepAngle)).round();
  img.fillCircle(
    image,
    x: endX,
    y: endY,
    radius: 34,
    color: dot,
    antialias: true,
  );

  const points = <List<int>>[
    <int>[388, 520],
    <int>[480, 612],
    <int>[664, 402],
  ];
  for (var i = 0; i < points.length - 1; i++) {
    _drawThickSegment(
      image,
      x1: points[i][0],
      y1: points[i][1],
      x2: points[i + 1][0],
      y2: points[i + 1][1],
      radius: 32,
      color: check,
    );
  }
}

void _drawThickSegment(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / 2).ceil());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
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

void _drawArc(
  img.Image image, {
  required double start,
  required double sweep,
  required double thickness,
  required img.Color color,
}) {
  const steps = 900;
  for (var i = 0; i <= steps; i++) {
    final angle = start + sweep * i / steps;
    final x = (_center + _ringRadius * math.cos(angle)).round();
    final y = (_center + _ringRadius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: (thickness / 2).round(),
      color: color,
      antialias: true,
    );
  }
}

class _Palette {
  _Palette({
    required this.background,
    required this.glow,
    required this.shade,
    required this.ringBase,
    required this.accent,
    required this.check,
    required this.dot,
  });

  final img.Color background;
  final img.Color glow;
  final img.Color shade;
  final img.Color ringBase;
  final img.Color accent;
  final img.Color check;
  final img.Color dot;
}

_Palette _paletteFor(String name, String style) {
  final palettes = <_Palette>[
    _Palette(
      background: img.ColorRgb8(10, 75, 66),
      glow: img.ColorRgba8(30, 135, 117, 110),
      shade: img.ColorRgba8(4, 48, 43, 150),
      ringBase: img.ColorRgb8(77, 124, 117),
      accent: img.ColorRgb8(140, 232, 200),
      check: img.ColorRgb8(255, 255, 255),
      dot: img.ColorRgb8(244, 184, 96),
    ),
    _Palette(
      background: img.ColorRgb8(27, 42, 94),
      glow: img.ColorRgba8(58, 84, 168, 120),
      shade: img.ColorRgba8(12, 20, 58, 150),
      ringBase: img.ColorRgb8(89, 105, 142),
      accent: img.ColorRgb8(168, 190, 255),
      check: img.ColorRgb8(255, 255, 255),
      dot: img.ColorRgb8(255, 205, 120),
    ),
    _Palette(
      background: img.ColorRgb8(74, 33, 64),
      glow: img.ColorRgba8(126, 56, 108, 120),
      shade: img.ColorRgba8(42, 16, 36, 150),
      ringBase: img.ColorRgb8(124, 94, 116),
      accent: img.ColorRgb8(255, 181, 155),
      check: img.ColorRgb8(255, 255, 255),
      dot: img.ColorRgb8(180, 232, 140),
    ),
    _Palette(
      background: img.ColorRgb8(47, 58, 22),
      glow: img.ColorRgba8(88, 106, 40, 120),
      shade: img.ColorRgba8(26, 33, 10, 150),
      ringBase: img.ColorRgb8(105, 112, 84),
      accent: img.ColorRgb8(212, 232, 122),
      check: img.ColorRgb8(255, 255, 255),
      dot: img.ColorRgb8(245, 190, 90),
    ),
  ];

  final normalizedStyle = style.toLowerCase();
  if (normalizedStyle.contains('modern') || normalizedStyle.contains('m3')) {
    return palettes.first;
  }
  final hash = _stableHash('$name|$style');
  return palettes[hash % palettes.length];
}

int _stableHash(String value) {
  var hash = 0;
  for (final code in value.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}
