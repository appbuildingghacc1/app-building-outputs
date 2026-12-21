import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 22';
  final String style = args.length > 1 ? args[1] : 'modern';

  final int canvas = _outputSize * _supersample;
  final double scale = canvas / 1024;

  final int hash = _stableHash('$name|$style');
  final double baseHue = 162 + (hash % 15) - 7;
  final img.Color top = _hsl(baseHue, 0.55, 0.15);
  final img.Color bottom = _hsl(baseHue + 4, 0.52, 0.34);
  final img.Color ring = _hsl(baseHue, 0.45, 0.55, 110);
  final img.Color accent =
      hash.isEven ? _hsl(42, 0.86, 0.62) : _hsl(34, 0.84, 0.58);
  final img.Color cream = _hsl(44, 0.45, 0.95);
  final img.Color ink = _hsl(baseHue, 0.42, 0.24);
  final img.Color muted = _hsl(baseHue, 0.18, 0.72);

  final img.Image background = _gradientCanvas(canvas, top, bottom);
  _decorateBackground(background, canvas, ring);
  _drawChecklist(
    background,
    scale: scale,
    card: cream,
    ink: ink,
    muted: muted,
    accent: accent,
    shadow: true,
  );

  final img.Image foreground =
      img.Image(width: canvas, height: canvas, numChannels: 4);
  _drawChecklist(
    foreground,
    scale: scale,
    card: cream,
    ink: ink,
    muted: muted,
    accent: accent,
    shadow: true,
  );

  final img.Image full = img.copyResize(
    background,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );
  final img.Image mark = img.copyResize(
    foreground,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
  );

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(mark));

  stdout.writeln(
    'Wrote assets/icon/app_icon.png and app_icon_foreground.png for "$name" '
    '($style).',
  );
}

int _stableHash(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _gradientCanvas(int size, img.Color top, img.Color bottom) {
  final img.Image image = img.Image(width: size, height: size, numChannels: 4);
  for (int y = 0; y < size; y += 1) {
    final double t = y / (size - 1);
    final img.Color color = img.ColorRgba8(
      _lerp(top.r, bottom.r, t),
      _lerp(top.g, bottom.g, t),
      _lerp(top.b, bottom.b, t),
      255,
    );
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: size - 1,
      y2: y,
      color: color,
    );
  }
  return image;
}

void _decorateBackground(img.Image image, int canvas, img.Color ring) {
  final int center = canvas ~/ 2;
  _ring(
    image,
    center: center,
    centerY: center,
    radius: (430 * canvas / 1024).round(),
    thickness: (20 * canvas / 1024).round(),
    color: ring,
  );
  img.fillCircle(
    image,
    x: (826 * canvas / 1024).round(),
    y: (206 * canvas / 1024).round(),
    radius: (150 * canvas / 1024).round(),
    color: _hsl(168, 0.6, 0.6, 46),
  );
}

void _drawChecklist(
  img.Image image, {
  required double scale,
  required img.Color card,
  required img.Color ink,
  required img.Color muted,
  required img.Color accent,
  required bool shadow,
}) {
  int s(num value) => (value * scale).round();

  final int left = s(292);
  final int top = s(262);
  final int right = s(732);
  final int bottom = s(762);
  final int radius = s(80);

  if (shadow) {
    img.fillRect(
      image,
      x1: left + s(16),
      y1: top + s(22),
      x2: right + s(16),
      y2: bottom + s(22),
      radius: radius,
      color: _hsl(168, 0.5, 0.12, 150),
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: card,
  );

  final int circleX = s(382);
  final int lineStart = s(452);
  final int lineEnd = s(652);
  final int lineThickness = s(22);
  final int circleRadius = s(42);
  final List<int> rowY = <int>[s(384), s(512), s(640)];

  for (int index = 0; index < rowY.length; index += 1) {
    final int y = rowY[index];
    final bool checked = index < 2;

    if (checked) {
      img.fillCircle(
        image,
        x: circleX,
        y: y,
        radius: circleRadius,
        color: accent,
      );
      _drawCheckMark(image, circleX, y, s(17), s(9), ink);
      _roundedLine(
        image,
        x1: lineStart,
        y1: y,
        x2: lineEnd,
        y2: y,
        thickness: lineThickness,
        color: ink,
      );
    } else {
      _ring(
        image,
        center: circleX,
        centerY: y,
        radius: circleRadius,
        thickness: s(9),
        color: muted,
      );
      _roundedLine(
        image,
        x1: lineStart,
        y1: y,
        x2: lineEnd,
        y2: y,
        thickness: lineThickness,
        color: muted,
      );
    }
  }

  final int barY = s(706);
  final int barHeight = s(18);
  final int barLeft = s(372);
  final int barRight = s(652);
  final int barSplit = s(560);
  img.fillRect(
    image,
    x1: barLeft,
    y1: barY,
    x2: barRight,
    y2: barY + barHeight,
    radius: s(9),
    color: muted,
  );
  img.fillRect(
    image,
    x1: barLeft,
    y1: barY,
    x2: barSplit,
    y2: barY + barHeight,
    radius: s(9),
    color: accent,
  );
}

void _drawCheckMark(
  img.Image image,
  int centerX,
  int centerY,
  int size,
  int thickness,
  img.Color color,
) {
  final int ax = centerX - size;
  final int ay = centerY + (size ~/ 8);
  final int bx = centerX - (size ~/ 3);
  final int by = centerY + size;
  final int cx = centerX + size;
  final int cy = centerY - size;
  _roundedLine(
    image,
    x1: ax,
    y1: ay,
    x2: bx,
    y2: by,
    thickness: thickness,
    color: color,
  );
  _roundedLine(
    image,
    x1: bx,
    y1: by,
    x2: cx,
    y2: cy,
    thickness: thickness,
    color: color,
  );
}

void _ring(
  img.Image image, {
  required int center,
  required int centerY,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  final int half = math.max(1, thickness ~/ 2);
  for (int offset = -half; offset <= half; offset += 1) {
    img.drawCircle(
      image,
      x: center,
      y: centerY,
      radius: radius + offset,
      color: color,
    );
  }
}

void _roundedLine(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    thickness: thickness,
    color: color,
  );
  final int radius = math.max(1, thickness ~/ 2);
  img.fillCircle(image, x: x1, y: y1, radius: radius, color: color);
  img.fillCircle(image, x: x2, y: y2, radius: radius, color: color);
}

int _lerp(num a, num b, double t) =>
    (a + (b - a) * t).round().clamp(0, 255).toInt();

img.Color _hsl(double hue, double saturation, double lightness, [int alpha = 255]) {
  final double h = (hue % 360 + 360) % 360;
  final double c = (1 - (2 * lightness - 1).abs()) * saturation;
  final double x = c * (1 - ((h / 60) % 2 - 1).abs());
  final double m = lightness - c / 2;
  double r = 0;
  double g = 0;
  double b = 0;
  if (h < 60) {
    r = c;
    g = x;
  } else if (h < 120) {
    r = x;
    g = c;
  } else if (h < 180) {
    g = c;
    b = x;
  } else if (h < 240) {
    g = x;
    b = c;
  } else if (h < 300) {
    r = x;
    b = c;
  } else {
    r = c;
    b = x;
  }
  return img.ColorRgba8(
    ((r + m) * 255).round().clamp(0, 255),
    ((g + m) * 255).round().clamp(0, 255),
    ((b + m) * 255).round().clamp(0, 255),
    alpha,
  );
}
