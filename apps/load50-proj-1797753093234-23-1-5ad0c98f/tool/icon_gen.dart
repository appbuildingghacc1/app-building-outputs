import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';

  final int seed =
      name.codeUnits.fold<int>(0, (int a, int b) => a + b) +
      style.codeUnits.fold<int>(0, (int a, int b) => a + b);

  const List<int> bgTops = <int>[0xFF56702F, 0xFF3F6B4F, 0xFF4E6B3A];
  const List<int> bgBottoms = <int>[0xFF2F4023, 0xFF254A33, 0xFF33421C];
  const List<int> accents = <int>[0xFF628A3C, 0xFF3F8C6B, 0xFF7A8A2F];
  final int choice = seed % bgTops.length;
  final int bgTop = bgTops[choice];
  final int bgBottom = bgBottoms[choice];
  final int accent = accents[choice];
  const int ink = 0xFF2E4220;

  Directory('assets/icon').createSync(recursive: true);

  final img.Image icon = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintGradient(icon, bgTop, bgBottom);
  img.fillCircle(
    icon,
    x: _size ~/ 2,
    y: _size ~/ 2,
    radius: 424,
    color: _rgb(_mix(bgTop, 0xFFFFFF, 0.08)),
  );
  _drawBadgeSymbol(
    icon,
    cx: _size / 2,
    cy: _size / 2,
    scale: 1.08,
    accent: accent,
    ink: ink,
  );
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawBadgeSymbol(
    foreground,
    cx: _size / 2,
    cy: _size / 2,
    scale: 0.95,
    accent: accent,
    ink: ink,
  );
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

img.ColorRgba8 _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _mix(int a, int b, double t) {
  final int ar = (a >> 16) & 0xFF;
  final int ag = (a >> 8) & 0xFF;
  final int ab = a & 0xFF;
  final int br = (b >> 16) & 0xFF;
  final int bg = (b >> 8) & 0xFF;
  final int bb = b & 0xFF;
  final int r = (ar + (br - ar) * t).round();
  final int g = (ag + (bg - ag) * t).round();
  final int bl = (ab + (bb - ab) * t).round();
  return (r << 16) | (g << 8) | bl;
}

void _paintGradient(img.Image image, int topHex, int bottomHex) {
  final img.ColorRgba8 top = _rgb(topHex);
  final img.ColorRgba8 bottom = _rgb(bottomHex);
  for (int y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final img.ColorRgba8 line = img.ColorRgba8(
      (top.r + (bottom.r - top.r) * t).round(),
      (top.g + (bottom.g - top.g) * t).round(),
      (top.b + (bottom.b - top.b) * t).round(),
      255,
    );
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: line,
    );
  }
}

void _drawBadgeSymbol(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required int accent,
  required int ink,
}) {
  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: (338 * scale).round(),
    color: _rgb(ink),
  );
  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: (324 * scale).round(),
    color: _rgb(0xFFF4F1E4),
  );

  final double ringRadius = 206 * scale;
  final double ringWidth = 34 * scale;
  _arc(
    image,
    cx: cx,
    cy: cy,
    radius: ringRadius,
    startAngle: 0,
    endAngle: math.pi * 2,
    thickness: ringWidth,
    color: _rgb(0xFFD6DDC2),
  );
  _arc(
    image,
    cx: cx,
    cy: cy,
    radius: ringRadius,
    startAngle: -math.pi / 2,
    endAngle: -math.pi / 2 + math.pi * 1.5,
    thickness: ringWidth + 2 * scale,
    color: _rgb(accent),
  );

  final double stroke = 38 * scale;
  _thickLine(
    image,
    cx - 80 * scale,
    cy + 8 * scale,
    cx - 20 * scale,
    cy + 68 * scale,
    stroke,
    _rgb(ink),
  );
  _thickLine(
    image,
    cx - 20 * scale,
    cy + 68 * scale,
    cx + 92 * scale,
    cy - 62 * scale,
    stroke,
    _rgb(ink),
  );
}

void _arc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double startAngle,
  required double endAngle,
  required double thickness,
  required img.Color color,
}) {
  const int steps = 720;
  final int dot = (thickness / 2).round();
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    final double angle = startAngle + (endAngle - startAngle) * t;
    img.fillCircle(
      image,
      x: (cx + math.cos(angle) * radius).round(),
      y: (cy + math.sin(angle) * radius).round(),
      radius: dot,
      color: color,
    );
  }
}

void _thickLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  const int steps = 180;
  final int dot = (thickness / 2).round();
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + (x2 - x1) * t).round(),
      y: (y1 + (y2 - y1) * t).round(),
      radius: dot,
      color: color,
    );
  }
}
