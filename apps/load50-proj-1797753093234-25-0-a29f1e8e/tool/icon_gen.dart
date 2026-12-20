import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 25-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final img.Color accent = _accentFor(style);

  final img.Image background = img.Image(width: 1024, height: 1024);
  _paint(background, accent: accent, foreground: false);

  final img.Image foreground =
      img.Image(width: 1024, height: 1024, numChannels: 4);
  _paint(foreground, accent: accent, foreground: true);

  final Directory dir = Directory('assets/icon');
  dir.createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated habit icon for "$name" in "$style" style.');
}

img.Color _accentFor(String style) {
  final List<img.Color> palette = <img.Color>[
    img.ColorRgba8(167, 232, 198, 255),
    img.ColorRgba8(247, 201, 120, 255),
    img.ColorRgba8(242, 166, 152, 255),
  ];
  var sum = 0;
  for (final int unit in style.codeUnits) {
    sum = (sum + unit) % 1000;
  }
  return palette[sum % palette.length];
}

(int, int) _point(int cx, int cy, int dx, int dy, double scale) {
  return (
    cx + (dx * scale).round(),
    cy + (dy * scale).round(),
  );
}

void _paint(
  img.Image canvas, {
  required img.Color accent,
  required bool foreground,
}) {
  final int cx = canvas.width ~/ 2;
  final int cy = canvas.height ~/ 2;

  if (!foreground) {
    img.fill(canvas, color: img.ColorRgba8(16, 48, 38, 255));
    img.fillCircle(
      canvas,
      x: cx,
      y: cy,
      radius: 432,
      color: img.ColorRgba8(24, 74, 58, 255),
      antialias: true,
    );
  }

  final int ringRadius = foreground ? 290 : 360;
  final int ringHalf = foreground ? 11 : 15;
  img.fillCircle(
    canvas,
    x: cx,
    y: cy,
    radius: ringRadius + ringHalf,
    color: accent,
    antialias: true,
  );
  if (foreground) {
    img.fillCircle(
      canvas,
      x: cx,
      y: cy,
      radius: ringRadius - ringHalf,
      color: img.ColorRgba8(0, 0, 0, 0),
      blend: img.BlendMode.direct,
    );
  } else {
    img.fillCircle(
      canvas,
      x: cx,
      y: cy,
      radius: ringRadius - ringHalf,
      color: img.ColorRgba8(24, 74, 58, 255),
      antialias: true,
    );
  }

  final double scale = foreground ? 0.82 : 1.0;
  final img.Color white = img.ColorRgba8(250, 252, 250, 255);
  final int strokeRadius = foreground ? 27 : 35;

  final (int, int) p1 = _point(cx, cy, -182, 30, scale);
  final (int, int) p2 = _point(cx, cy, -20, 120, scale);
  final (int, int) p3 = _point(cx, cy, 188, -140, scale);

  _strokeSegment(canvas, p1, p2, strokeRadius, white);
  _strokeSegment(canvas, p2, p3, strokeRadius, white);
  img.fillCircle(canvas, x: p2.$1, y: p2.$2, radius: strokeRadius, color: white);

  final (int, int) dot = _point(cx, cy, 0, -ringRadius, 1.0);
  img.fillCircle(
    canvas,
    x: dot.$1,
    y: dot.$2,
    radius: foreground ? 20 : 24,
    color: img.ColorRgba8(247, 201, 120, 255),
    antialias: true,
  );
}

void _strokeSegment(
  img.Image canvas,
  (int, int) a,
  (int, int) b,
  int radius,
  img.Color color,
) {
  final int dx = b.$1 - a.$1;
  final int dy = b.$2 - a.$2;
  final int steps = dx.abs() > dy.abs() ? dx.abs() : dy.abs();
  if (steps == 0) {
    img.fillCircle(
      canvas,
      x: a.$1,
      y: a.$2,
      radius: radius,
      color: color,
      antialias: true,
    );
    return;
  }
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    final int x = (a.$1 + dx * t).round();
    final int y = (a.$2 + dy * t).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
