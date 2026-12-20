import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 15-0';
  final style = args.length > 1 ? args[1] : 'Modern';
  final seed = _stableHash('$name|$style');

  final icon = _buildOpaqueIcon(seed);
  final foreground = _buildForegroundIcon();

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File(
    '${outputDir.path}/app_icon.png',
  ).writeAsBytesSync(img.encodePng(icon, level: 9));
  File(
    '${outputDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

img.Color _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

img.Color _hex(int value, [int alpha = 255]) => img.ColorRgba8(
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
      alpha,
    );

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _buildOpaqueIcon(int seed) {
  const size = 1024;
  final canvas = img.Image(width: size, height: size, numChannels: 4);

  final top = _hex(0xFF42997B);
  final bottom = _hex(0xFF17543F);
  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final r = (top.r + (bottom.r - top.r) * t).round();
    final g = (top.g + (bottom.g - top.g) * t).round();
    final b = (top.b + (bottom.b - top.b) * t).round();
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  final shiftX = (seed % 7) * 12 - 36;
  final shiftY = ((seed ~/ 7) % 5) * 10 - 20;
  img.fillCircle(
    canvas,
    x: 860 + shiftX,
    y: 132 + shiftY,
    radius: 350,
    color: _rgba(255, 255, 255, 20),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 86 + shiftX,
    y: 934 + shiftY,
    radius: 310,
    color: _rgba(8, 45, 33, 42),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 936 + shiftX ~/ 2,
    y: 748 + shiftY,
    radius: 150,
    color: _rgba(242, 184, 75, 34),
    antialias: true,
  );

  _drawChecklist(canvas);
  return canvas;
}

img.Image _buildForegroundIcon() {
  final canvas = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(canvas, color: _rgba(0, 0, 0, 0));
  _drawChecklist(canvas);
  return canvas;
}

void _drawChecklist(img.Image canvas) {
  final shadow = _rgba(9, 39, 29, 48);
  final green = _hex(0xFF2F7D62);
  final deepGreen = _hex(0xFF1C5A46);
  final cream = _hex(0xFFF8FBF9);
  final checkColor = _hex(0xFFFBFDFC);
  final amber = _hex(0xFFF2B84B);
  final doneBar = _hex(0xFF9DBFB1);
  final pendingBar = _hex(0xFFC9DAD2);
  final track = _hex(0xFFDCE8E1);

  img.fillRect(
    canvas,
    x1: 286,
    y1: 270,
    x2: 766,
    y2: 790,
    radius: 80,
    color: shadow,
  );
  img.fillRect(
    canvas,
    x1: 264,
    y1: 244,
    x2: 760,
    y2: 782,
    radius: 82,
    color: green,
  );
  img.fillRect(
    canvas,
    x1: 272,
    y1: 252,
    x2: 752,
    y2: 774,
    radius: 74,
    color: cream,
  );

  const dotY = 322;
  for (var i = 0; i < 7; i++) {
    final x = 332 + i * 40;
    if (i < 5) {
      img.fillCircle(
        canvas,
        x: x,
        y: dotY,
        radius: 11,
        color: green,
        antialias: true,
      );
    } else {
      img.fillCircle(
        canvas,
        x: x,
        y: dotY,
        radius: 11,
        color: pendingBar,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: x,
        y: dotY,
        radius: 5,
        color: cream,
        antialias: true,
      );
    }
  }

  for (var row = 0; row < 3; row++) {
    final cy = 420 + row * 100;
    if (row < 2) {
      img.fillCircle(
        canvas,
        x: 360,
        y: cy,
        radius: 38,
        color: green,
        antialias: true,
      );
      _drawCheck(
        canvas,
        cx: 360,
        cy: cy,
        color: checkColor,
        thickness: 17,
        scale: 1.0,
      );
      img.drawLine(
        canvas,
        x1: 422,
        y1: cy,
        x2: row == 0 ? 690 : 658,
        y2: cy,
        color: doneBar,
        thickness: 28,
        antialias: true,
      );
    } else {
      img.fillCircle(
        canvas,
        x: 360,
        y: cy,
        radius: 38,
        color: green,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: 360,
        y: cy,
        radius: 25,
        color: cream,
        antialias: true,
      );
      img.drawLine(
        canvas,
        x1: 422,
        y1: cy,
        x2: 620,
        y2: cy,
        color: pendingBar,
        thickness: 28,
        antialias: true,
      );
    }
  }

  img.fillRect(
    canvas,
    x1: 344,
    y1: 704,
    x2: 680,
    y2: 730,
    radius: 13,
    color: track,
  );
  img.fillRect(
    canvas,
    x1: 344,
    y1: 704,
    x2: 568,
    y2: 730,
    radius: 13,
    color: amber,
  );
  img.fillCircle(
    canvas,
    x: 568,
    y: 717,
    radius: 19,
    color: amber,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 568,
    y: 717,
    radius: 11,
    color: cream,
    antialias: true,
  );

  img.fillCircle(
    canvas,
    x: 704,
    y: 292,
    radius: 88,
    color: shadow,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 700,
    y: 286,
    radius: 84,
    color: deepGreen,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 700,
    y: 286,
    radius: 74,
    color: amber,
    antialias: true,
  );
  _drawCheck(
    canvas,
    cx: 700,
    cy: 286,
    color: deepGreen,
    thickness: 22,
    scale: 1.42,
  );
}

void _drawCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required img.Color color,
  required num thickness,
  required double scale,
}) {
  final p1x = (cx - 18 * scale).round();
  final p1y = (cy - 1 * scale).round();
  final p2x = (cx - 4 * scale).round();
  final p2y = (cy + 14 * scale).round();
  final p3x = (cx + 23 * scale).round();
  final p3y = (cy - 20 * scale).round();

  _strokeSegment(
    canvas,
    x1: p1x.toDouble(),
    y1: p1y.toDouble(),
    x2: p2x.toDouble(),
    y2: p2y.toDouble(),
    color: color,
    thickness: thickness.toDouble(),
  );
  _strokeSegment(
    canvas,
    x1: p2x.toDouble(),
    y1: p2y.toDouble(),
    x2: p3x.toDouble(),
    y2: p3y.toDouble(),
    color: color,
    thickness: thickness.toDouble(),
  );
}

void _strokeSegment(
  img.Image canvas, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required img.Color color,
  required double thickness,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final radius = math.max(1, (thickness / 2).round());
  final steps = math.max(1, (length / (thickness * 0.22)).ceil());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
