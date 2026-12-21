import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 52';
  final String style =
      args.length > 1 ? args[1].trim().toLowerCase() : 'modern';
  final bool vivid = style.contains('bold') ||
      style.contains('vibrant') ||
      style.contains('playful') ||
      style.contains('expressive');

  final img.Image background = _paintBackground(vivid: vivid);
  _paintSymbol(background, withShadow: true);

  final img.Image foreground =
      img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground, withShadow: false);

  final Directory outputDir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

img.Image _paintBackground({required bool vivid}) {
  final img.Image canvas =
      img.Image(width: _size, height: _size, numChannels: 4);
  final img.Color top =
      vivid ? img.ColorRgb8(88, 102, 242) : img.ColorRgb8(86, 100, 230);
  final img.Color bottom =
      vivid ? img.ColorRgb8(47, 57, 176) : img.ColorRgb8(53, 64, 180);

  const int bandHeight = 4;
  for (int y = 0; y < _size; y += bandHeight) {
    final double t = y / (_size - 1);
    final img.Color band = _mix(top, bottom, t);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: math.min(y + bandHeight - 1, _size - 1),
      color: band,
    );
  }

  img.fillCircle(
    canvas,
    x: 884,
    y: 148,
    radius: 344,
    color: img.ColorRgba8(130, 145, 255, 58),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 92,
    y: 930,
    radius: 372,
    color: img.ColorRgba8(26, 36, 126, 92),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 876,
    y: 876,
    radius: 180,
    color: img.ColorRgba8(143, 227, 198, 26),
    antialias: true,
  );

  const int orbitDots = 60;
  for (int i = 0; i < orbitDots; i++) {
    final double angle = (math.pi * 2 * i) / orbitDots;
    final int x = (512 + math.cos(angle) * 430).round();
    final int y = (512 + math.sin(angle) * 430).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: 8,
      color: img.ColorRgba8(201, 209, 255, 86),
      antialias: true,
    );
  }

  return canvas;
}

void _paintSymbol(img.Image canvas, {required bool withShadow}) {
  final img.Color card = img.ColorRgb8(248, 246, 255);
  final img.Color line = img.ColorRgb8(210, 207, 234);
  final img.Color lineSoft = img.ColorRgb8(220, 217, 239);
  final img.Color indigo = img.ColorRgb8(70, 85, 201);
  final img.Color teal = img.ColorRgb8(15, 138, 122);
  final img.Color mint = img.ColorRgb8(143, 227, 198);
  final img.Color openRing = img.ColorRgb8(194, 190, 222);
  final img.Color white = img.ColorRgb8(255, 255, 255);

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: 280,
      y1: 298,
      x2: 762,
      y2: 780,
      radius: 126,
      color: img.ColorRgba8(17, 21, 80, 74),
    );
  }

  _fillRoundedRect(canvas,
      x: 272, y: 272, width: 480, height: 480, radius: 116, color: card);

  final List<int> rowCenters = <int>[398, 512, 626];
  for (int i = 0; i < rowCenters.length; i++) {
    final int y = rowCenters[i];
    final bool isChecked = i < 2;
    final img.Color circleColor = i == 0 ? indigo : teal;
    final img.Color rowLineColor = isChecked ? line : lineSoft;

    _roundLine(canvas,
        x1: 442, y1: y, x2: 660, y2: y, thickness: 26, color: rowLineColor);

    if (isChecked) {
      img.fillCircle(canvas,
          x: 374, y: y, radius: 34, color: circleColor, antialias: true);
      _checkMark(canvas, centerX: 374, centerY: y, color: white);
    } else {
      img.fillCircle(canvas,
          x: 374, y: y, radius: 31, color: openRing, antialias: true);
      img.fillCircle(canvas,
          x: 374, y: y, radius: 23, color: card, antialias: true);
    }
  }

  img.fillCircle(canvas,
      x: 728, y: 292, radius: 46, color: mint, antialias: true);
  img.fillCircle(canvas,
      x: 798, y: 242, radius: 14, color: mint, antialias: true);
  img.fillCircle(canvas,
      x: 682, y: 228, radius: 9, color: mint, antialias: true);
}

void _checkMark(img.Image canvas,
    {required int centerX, required int centerY, required img.Color color}) {
  final int x1 = centerX - 15;
  final int y1 = centerY + 1;
  final int x2 = centerX - 3;
  final int y2 = centerY + 13;
  final int x3 = centerX + 18;
  final int y3 = centerY - 12;
  _roundLine(canvas,
      x1: x1, y1: y1, x2: x2, y2: y2, thickness: 10, color: color);
  _roundLine(canvas,
      x1: x2, y1: y2, x2: x3, y2: y3, thickness: 10, color: color);
}

void _roundLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int capRadius = thickness ~/ 2;
  img.fillCircle(canvas,
      x: x1, y: y1, radius: capRadius, color: color, antialias: true);
  img.fillCircle(canvas,
      x: x2, y: y2, radius: capRadius, color: color, antialias: true);
}

void _fillRoundedRect(
  img.Image canvas, {
  required int x,
  required int y,
  required int width,
  required int height,
  required int radius,
  required img.Color color,
}) {
  final int x2 = x + width - 1;
  final int y2 = y + height - 1;
  img.fillRect(canvas,
      x1: x, y1: y + radius, x2: x2, y2: y2 - radius, color: color);
  img.fillRect(canvas,
      x1: x + radius, y1: y, x2: x2 - radius, y2: y2, color: color);
  img.fillCircle(canvas,
      x: x + radius,
      y: y + radius,
      radius: radius,
      color: color,
      antialias: true);
  img.fillCircle(canvas,
      x: x2 - radius,
      y: y + radius,
      radius: radius,
      color: color,
      antialias: true);
  img.fillCircle(canvas,
      x: x + radius,
      y: y2 - radius,
      radius: radius,
      color: color,
      antialias: true);
  img.fillCircle(canvas,
      x: x2 - radius,
      y: y2 - radius,
      radius: radius,
      color: color,
      antialias: true);
}

img.Color _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgb8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}
