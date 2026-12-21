import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Stress 90';
  final style = args.length > 1 ? args[1] : 'Modern';

  stdout.writeln('Drawing a $style launcher icon for $displayName.');

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(icon);
  _drawSymbol(icon, cx: _size / 2, cy: _size / 2, scale: 1.0);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0x000000, 0));
  _drawSymbol(foreground, cx: _size / 2, cy: _size / 2, scale: 0.78);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout
    ..writeln('Wrote ${outputDir.path}/app_icon.png (1024x1024, opaque)')
    ..writeln(
      'Wrote ${outputDir.path}/app_icon_foreground.png '
      '(1024x1024, transparent, central 66% safe zone)',
    );
}

void _paintBackground(img.Image canvas) {
  img.fill(canvas, color: _rgba(0x0B3D36));
  img.fillCircle(
    canvas,
    x: 116,
    y: 64,
    radius: 590,
    color: _rgba(0x115349),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 1030,
    y: 1030,
    radius: 520,
    color: _rgba(0x0A5F52),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 920,
    y: 70,
    radius: 190,
    color: _rgba(0x166356),
    antialias: true,
  );
}

void _drawSymbol(
  img.Image canvas, {
  required double cx,
  required double cy,
  required double scale,
}) {
  final warmTick = _rgba(0xFFB58C);
  final mintTick = _rgba(0x8EDCC8);

  for (var index = 0; index < 9; index++) {
    final angle = -math.pi / 2 + index * (2 * math.pi / 9);
    final innerRadius = 330.0 * scale;
    final outerRadius = 392.0 * scale;
    final color = index % 3 == 0 ? warmTick : mintTick;
    _drawCapsule(
      canvas,
      cx + math.cos(angle) * innerRadius,
      cy + math.sin(angle) * innerRadius,
      cx + math.cos(angle) * outerRadius,
      cy + math.sin(angle) * outerRadius,
      46.0 * scale,
      color,
    );
  }

  img.fillCircle(
    canvas,
    x: cx.round(),
    y: cy.round(),
    radius: (270.0 * scale).round(),
    color: _rgba(0xE9FAF4),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: cx.round(),
    y: cy.round(),
    radius: (224.0 * scale).round(),
    color: _rgba(0xCFF2E6),
    antialias: true,
  );

  final checkColor = _rgba(0x084D43);
  final thickness = 72.0 * scale;
  final p1x = cx - 132.0 * scale;
  final p1y = cy + 4.0 * scale;
  final p2x = cx - 40.0 * scale;
  final p2y = cy + 98.0 * scale;
  final p3x = cx + 128.0 * scale;
  final p3y = cy - 92.0 * scale;

  _drawCapsule(canvas, p1x, p1y, p2x, p2y, thickness, checkColor);
  _drawCapsule(canvas, p2x, p2y, p3x, p3y, thickness, checkColor);

  img.fillCircle(
    canvas,
    x: (cx + 182.0 * scale).round(),
    y: (cy - 150.0 * scale).round(),
    radius: (28.0 * scale).round(),
    color: _rgba(0xFF9A6C),
    antialias: true,
  );
}

void _drawCapsule(
  img.Image canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.ColorRgba8 color,
) {
  final radius = thickness / 2;
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  final left = math.max(0, (math.min(x1, x2) - radius - 1).floor());
  final right = math.min(
    canvas.width - 1,
    (math.max(x1, x2) + radius + 1).ceil(),
  );
  final top = math.max(0, (math.min(y1, y2) - radius - 1).floor());
  final bottom = math.min(
    canvas.height - 1,
    (math.max(y1, y2) + radius + 1).ceil(),
  );

  for (var y = top; y <= bottom; y++) {
    for (var x = left; x <= right; x++) {
      final px = x + 0.5 - x1;
      final py = y + 0.5 - y1;
      final projection = lengthSquared == 0
          ? 0.0
          : ((px * dx + py * dy) / lengthSquared).clamp(0.0, 1.0);
      final nearestX = projection * dx;
      final nearestY = projection * dy;
      final distance = math.sqrt(
        (px - nearestX) * (px - nearestX) + (py - nearestY) * (py - nearestY),
      );
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage <= 0) continue;
      _blendPixel(canvas, x, y, color, coverage);
    }
  }
}

void _blendPixel(
  img.Image canvas,
  int x,
  int y,
  img.ColorRgba8 color,
  double coverage,
) {
  final pixel = canvas.getPixel(x, y);
  final srcA = (color.a / 255.0) * coverage;
  final dstA = pixel.a / 255.0;
  final outA = srcA + dstA * (1 - srcA);
  if (outA <= 0) return;

  final outR = (color.r * srcA + pixel.r * dstA * (1 - srcA)) / outA;
  final outG = (color.g * srcA + pixel.g * dstA * (1 - srcA)) / outA;
  final outB = (color.b * srcA + pixel.b * dstA * (1 - srcA)) / outA;
  canvas.setPixelRgba(
    x,
    y,
    outR.round().clamp(0, 255),
    outG.round().clamp(0, 255),
    outB.round().clamp(0, 255),
    (outA * 255).round().clamp(0, 255),
  );
}

img.ColorRgba8 _rgba(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}
