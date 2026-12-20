import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _scale = 2;
const int _size = _outputSize * _scale;

const List<List<int>> _palettes = [
  [0x0C342D, 0x1B5A4A, 0x47E0A4],
  [0x0C2C45, 0x1A536F, 0x6FD0FF],
  [0x1C3A16, 0x35652B, 0xA6E36A],
  [0x2B224F, 0x4A3A7C, 0xC3B4FF],
];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 32-1';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final icon = _render(name, style, withBackground: true);
  final foreground = _render(name, style, withBackground: false);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Wrote launcher icons for $name ($style).');
}

img.Image _render(String name, String style, {required bool withBackground}) {
  final hash = _fnv1a('$name|$style');
  final palette = _palettes[hash % _palettes.length];
  final top = _rgb(palette[0]);
  final bottom = _rgb(palette[1]);
  final accent = _rgb(palette[2]);

  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));

  if (withBackground) {
    _paintBackground(canvas, top, bottom, accent, hash);
  }
  _paintSymbol(canvas, top, accent, hash);

  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

void _paintBackground(
  img.Image canvas,
  img.ColorRgba8 top,
  img.ColorRgba8 bottom,
  img.ColorRgba8 accent,
  int hash,
) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (top.r + (bottom.r - top.r) * t).round();
    final g = (top.g + (bottom.g - top.g) * t).round();
    final b = (top.b + (bottom.b - top.b) * t).round();
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    canvas,
    x: 1780,
    y: 220,
    radius: 560,
    color: _alpha(accent, 24),
  );
  img.fillCircle(
    canvas,
    x: 120,
    y: 1940,
    radius: 420,
    color: _alpha(accent, 18),
  );

  final phase = (hash % 360) * math.pi / 180;
  _dotRing(canvas,
      cx: 1850,
      cy: 170,
      radius: 430,
      count: 26,
      dotRadius: 17,
      color: _alpha(accent, 46),
      phase: phase);
  _dotRing(canvas,
      cx: 140,
      cy: 1920,
      radius: 340,
      count: 22,
      dotRadius: 14,
      color: _alpha(accent, 36),
      phase: phase + 0.35);
}

void _paintSymbol(
  img.Image canvas,
  img.ColorRgba8 ink,
  img.ColorRgba8 accent,
  int hash,
) {
  final card = img.ColorRgba8(244, 251, 248, 255);

  img.fillRect(
    canvas,
    x1: 534,
    y1: 532,
    x2: 1534,
    y2: 1672,
    radius: 200,
    color: img.ColorRgba8(0, 0, 0, 70),
  );
  img.fillRect(
    canvas,
    x1: 524,
    y1: 520,
    x2: 1524,
    y2: 1660,
    radius: 200,
    color: card,
  );

  const rows = [840, 1100, 1360];
  const barWidths = [470, 400, 330];
  for (var i = 0; i < rows.length; i++) {
    final y = rows[i];
    final done = i < 2;
    if (done) {
      img.fillCircle(canvas, x: 730, y: y, radius: 82, color: accent);
      _check(
        canvas,
        cx: 730,
        cy: y,
        span: 84,
        color: ink,
        thickness: 24,
      );
    } else {
      img.fillCircle(canvas, x: 730, y: y, radius: 82, color: _alpha(ink, 52));
      img.fillCircle(canvas, x: 730, y: y, radius: 60, color: card);
    }
    img.fillRect(
      canvas,
      x1: 900,
      y1: y - 28,
      x2: 900 + barWidths[i],
      y2: y + 28,
      radius: 28,
      color: _alpha(ink, done ? 74 : 42),
    );
  }

  img.fillCircle(canvas, x: 1024, y: 520, radius: 148, color: card);
  img.fillCircle(canvas, x: 1024, y: 520, radius: 108, color: accent);
  _check(
    canvas,
    cx: 1024,
    cy: 520,
    span: 104,
    color: ink,
    thickness: 26,
  );
}

void _check(
  img.Image canvas, {
  required int cx,
  required int cy,
  required double span,
  required img.ColorRgba8 color,
  required int thickness,
}) {
  final p1x = (cx - span * 0.42).round();
  final p1y = (cy + span * 0.02).round();
  final p2x = (cx - span * 0.12).round();
  final p2y = (cy + span * 0.32).round();
  final p3x = (cx + span * 0.44).round();
  final p3y = (cy - span * 0.30).round();

  img.drawLine(
    canvas,
    x1: p1x,
    y1: p1y,
    x2: p2x,
    y2: p2y,
    color: color,
    thickness: thickness,
  );
  img.drawLine(
    canvas,
    x1: p2x,
    y1: p2y,
    x2: p3x,
    y2: p3y,
    color: color,
    thickness: thickness,
  );

  final capRadius = (thickness / 2).round();
  for (final point in [
    [p1x, p1y],
    [p2x, p2y],
    [p3x, p3y],
  ]) {
    img.fillCircle(
      canvas,
      x: point[0],
      y: point[1],
      radius: capRadius,
      color: color,
    );
  }
}

void _dotRing(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int radius,
  required int count,
  required int dotRadius,
  required img.ColorRgba8 color,
  required double phase,
}) {
  for (var i = 0; i < count; i++) {
    final angle = phase + (i / count) * math.pi * 2;
    final x = (cx + math.cos(angle) * radius).round();
    final y = (cy + math.sin(angle) * radius).round();
    img.fillCircle(canvas, x: x, y: y, radius: dotRadius, color: color);
  }
}

img.ColorRgba8 _rgb(int value, [int alpha = 255]) {
  return img.ColorRgba8(
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
    alpha,
  );
}

img.ColorRgba8 _alpha(img.ColorRgba8 color, int alpha) {
  return img.ColorRgba8(
    color.r.toInt(),
    color.g.toInt(),
    color.b.toInt(),
    alpha,
  );
}

int _fnv1a(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
