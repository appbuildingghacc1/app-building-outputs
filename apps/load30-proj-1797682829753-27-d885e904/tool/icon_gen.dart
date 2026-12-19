import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _scale = 2;
const int _canvasSize = _outputSize * _scale;

int _s(num value) => (value * _scale).round();

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  final img.Image full = _render(withBackground: true);
  final img.Image foreground = _render(withBackground: false);

  final String fullPath = '${outputDir.path}/app_icon.png';
  final String foregroundPath = '${outputDir.path}/app_icon_foreground.png';
  File(fullPath).writeAsBytesSync(img.encodePng(full));
  File(foregroundPath).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $fullPath and $foregroundPath for "$name" ($style).',
  );
}

img.Image _render({required bool withBackground}) {
  final img.Image canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (withBackground) {
    _drawBackground(canvas);
  } else {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  }

  _drawSymbol(canvas);

  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

void _drawBackground(img.Image canvas) {
  const int topR = 15;
  const int topG = 61;
  const int topB = 50;
  const int bottomR = 30;
  const int bottomG = 122;
  const int bottomB = 90;

  for (var y = 0; y < _canvasSize; y++) {
    final double t = y / (_canvasSize - 1);
    final img.ColorRgba8 color = img.ColorRgba8(
      (topR + (bottomR - topR) * t).round(),
      (topG + (bottomG - topG) * t).round(),
      (topB + (bottomB - topB) * t).round(),
      255,
    );
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: color,
      alphaBlend: false,
    );
  }

  img.fillCircle(
    canvas,
    x: _s(934),
    y: _s(62),
    radius: _s(338),
    color: img.ColorRgba8(157, 240, 199, 26),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _s(86),
    y: _s(968),
    radius: _s(318),
    color: img.ColorRgba8(255, 181, 71, 30),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _s(880),
    y: _s(900),
    radius: _s(180),
    color: img.ColorRgba8(10, 46, 36, 36),
    antialias: true,
  );
}

void _drawSymbol(img.Image canvas) {
  final img.Color shadow = img.ColorRgba8(8, 30, 24, 80);
  final img.Color card = img.ColorRgba8(255, 248, 234, 255);
  final img.Color ink = img.ColorRgba8(34, 76, 60, 255);
  final img.Color quietInk = img.ColorRgba8(180, 201, 187, 255);
  final img.Color amber = img.ColorRgba8(255, 181, 71, 255);
  final img.Color checkInk = img.ColorRgba8(23, 61, 48, 255);
  final img.Color ringSage = img.ColorRgba8(154, 183, 162, 255);
  final img.Color starEdge = img.ColorRgba8(15, 54, 43, 255);
  final img.Color starFill = img.ColorRgba8(255, 193, 90, 255);

  // Soft offset shadow behind the checklist card.
  img.fillRect(
    canvas,
    x1: _s(238),
    y1: _s(248),
    x2: _s(786),
    y2: _s(840),
    radius: _s(116),
    color: shadow,
  );

  // The daily checklist card.
  img.fillRect(
    canvas,
    x1: _s(240),
    y1: _s(230),
    x2: _s(784),
    y2: _s(820),
    radius: _s(112),
    color: card,
    alphaBlend: false,
  );

  const List<int> rowY = <int>[360, 525, 690];
  const int circleX = 356;
  const int circleRadius = 52;

  // Row 1: checked.
  _drawCheckedRow(
    canvas,
    centerX: circleX,
    centerY: rowY[0],
    radius: circleRadius,
    circleColor: amber,
    checkColor: checkInk,
    barColor: ink,
    barEndX: 704,
  );

  // Row 2: checked.
  _drawCheckedRow(
    canvas,
    centerX: circleX,
    centerY: rowY[1],
    radius: circleRadius,
    circleColor: amber,
    checkColor: checkInk,
    barColor: ink,
    barEndX: 704,
  );

  // Row 3: still open.
  img.fillCircle(
    canvas,
    x: _s(circleX),
    y: _s(rowY[2]),
    radius: _s(circleRadius),
    color: ringSage,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _s(circleX),
    y: _s(rowY[2]),
    radius: _s(circleRadius - 12),
    color: card,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: _s(452),
    y1: _s(rowY[2] - 22),
    x2: _s(650),
    y2: _s(rowY[2] + 22),
    radius: _s(22),
    color: quietInk,
    alphaBlend: false,
  );

  // Expressive spark at the top-right corner of the card.
  const int starX = 788;
  const int starY = 236;
  img.fillPolygon(
    canvas,
    vertices: _sparkVertices(starX, starY, 54),
    color: starEdge,
  );
  img.fillPolygon(
    canvas,
    vertices: _sparkVertices(starX, starY, 46),
    color: starFill,
  );
}

void _drawCheckedRow(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required int radius,
  required img.Color circleColor,
  required img.Color checkColor,
  required img.Color barColor,
  required int barEndX,
}) {
  img.fillCircle(
    canvas,
    x: _s(centerX),
    y: _s(centerY),
    radius: _s(radius),
    color: circleColor,
    antialias: true,
  );

  const List<List<int>> check = <List<int>>[
    <int>[-22, 1],
    <int>[-6, 17],
    <int>[24, -16],
  ];
  for (var i = 0; i < check.length - 1; i++) {
    _drawRoundSegment(
      canvas,
      x1: centerX + check[i][0],
      y1: centerY + check[i][1],
      x2: centerX + check[i + 1][0],
      y2: centerY + check[i + 1][1],
      halfWidth: 11,
      color: checkColor,
    );
  }

  img.fillRect(
    canvas,
    x1: _s(452),
    y1: _s(centerY - 22),
    x2: _s(barEndX),
    y2: _s(centerY + 22),
    radius: _s(22),
    color: barColor,
    alphaBlend: false,
  );
}

void _drawRoundSegment(
  img.Image canvas, {
  required num x1,
  required num y1,
  required num x2,
  required num y2,
  required num halfWidth,
  required img.Color color,
}) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(2, (length / 2).ceil());
  for (var i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      canvas,
      x: _s(x1 + dx * t),
      y: _s(y1 + dy * t),
      radius: _s(halfWidth),
      color: color,
      antialias: true,
    );
  }
}

List<img.Point> _sparkVertices(int centerX, int centerY, int outerRadius) {
  final double innerRadius = outerRadius * 0.28;
  final List<img.Point> points = <img.Point>[];
  for (var i = 0; i < 8; i++) {
    final double angle = -math.pi / 2 + i * math.pi / 4;
    final double radius = i.isEven ? outerRadius.toDouble() : innerRadius;
    points.add(
      img.Point(
        _s(centerX + math.cos(angle) * radius),
        _s(centerY + math.sin(angle) * radius),
      ),
    );
  }
  return points;
}
