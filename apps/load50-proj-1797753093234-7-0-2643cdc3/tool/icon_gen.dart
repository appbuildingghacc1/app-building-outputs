import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;
const int _center = _canvas ~/ 2;

const List<int> _bgTopLeft = <int>[52, 62, 188];
const List<int> _bgMiddle = <int>[84, 88, 222];
const List<int> _bgBottomRight = <int>[122, 72, 208];

final img.Color _badge = img.ColorRgb8(88, 103, 242);
final img.Color _card = img.ColorRgb8(248, 248, 255);
final img.Color _teal = img.ColorRgb8(20, 158, 132);
final img.Color _ink = img.ColorRgb8(52, 59, 114);
final img.Color _progressTrack = img.ColorRgb8(219, 224, 255);
final img.Color _progressFill = img.ColorRgb8(79, 91, 213);
final img.Color _pending = img.ColorRgb8(161, 169, 222);
final img.Color _emptyRing = img.ColorRgb8(91, 102, 232);

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Load 7-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$displayName|$style');
  final int shiftX = (seed % 33) - 16;
  final int shiftY = ((seed ~/ 33) % 33) - 16;

  final img.Image foreground = _transparentCanvas();
  _drawSymbol(foreground);

  final img.Image icon = _background(shiftX, shiftY, seed);
  img.compositeImage(icon, foreground);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated 1024x1024 launcher icon for $displayName ($style).',
  );
}

img.Image _transparentCanvas() {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  return image;
}

img.Image _background(int shiftX, int shiftY, int seed) {
  final img.Image image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  for (int y = 0; y < _canvas; y++) {
    for (int x = 0; x < _canvas; x++) {
      final double t = (x + y) / (_canvas * 2 - 2);
      final List<double> rgb;
      if (t < 0.5) {
        rgb = _lerpRgb(_bgTopLeft, _bgMiddle, t * 2);
      } else {
        rgb = _lerpRgb(_bgMiddle, _bgBottomRight, (t - 0.5) * 2);
      }
      image.setPixelRgba(
        x,
        y,
        rgb[0].round(),
        rgb[1].round(),
        rgb[2].round(),
        255,
      );
    }
  }

  final int accentShift = (seed % 29) - 14;
  img.fillCircle(
    image,
    x: 150 + shiftX,
    y: 140 + shiftY,
    radius: 270,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 890 - accentShift,
    y: 900 - shiftY,
    radius: 330,
    color: img.ColorRgba8(176, 150, 255, 34),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 900 + accentShift,
    y: 110 + shiftY,
    radius: 190,
    color: img.ColorRgba8(116, 212, 255, 24),
    antialias: true,
  );

  return image;
}

void _drawSymbol(img.Image canvas) {
  img.fillCircle(
    canvas,
    x: _center,
    y: _center,
    radius: 322,
    color: img.ColorRgba8(255, 255, 255, 30),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _center,
    y: _center,
    radius: 316,
    color: _badge,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 452,
    y: 430,
    radius: 196,
    color: img.ColorRgba8(255, 255, 255, 18),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 604,
    y: 660,
    radius: 150,
    color: img.ColorRgba8(37, 36, 137, 30),
    antialias: true,
  );

  img.fillRect(
    canvas,
    x1: 332,
    y1: 312,
    x2: 692,
    y2: 742,
    radius: 84,
    color: img.ColorRgba8(24, 22, 86, 82),
  );
  img.fillRect(
    canvas,
    x1: 332,
    y1: 297,
    x2: 692,
    y2: 727,
    radius: 84,
    color: _card,
  );

  img.fillRect(
    canvas,
    x1: 372,
    y1: 336,
    x2: 654,
    y2: 352,
    radius: 8,
    color: _progressTrack,
  );
  img.fillRect(
    canvas,
    x1: 372,
    y1: 336,
    x2: 552,
    y2: 352,
    radius: 8,
    color: _progressFill,
  );

  _drawRow(
    canvas,
    rowY: 438,
    checked: true,
    titleEndX: 654,
    subtitleEndX: 586,
  );
  _drawRow(
    canvas,
    rowY: 524,
    checked: true,
    titleEndX: 622,
    subtitleEndX: 566,
  );
  _drawRow(
    canvas,
    rowY: 610,
    checked: false,
    titleEndX: 642,
    subtitleEndX: 592,
  );
}

void _drawRow(
  img.Image canvas, {
  required int rowY,
  required bool checked,
  required int titleEndX,
  required int subtitleEndX,
}) {
  const int circleX = 408;
  const int innerLeftX = 460;

  if (checked) {
    img.fillCircle(
      canvas,
      x: circleX,
      y: rowY,
      radius: 29,
      color: _teal,
      antialias: true,
    );
    _drawCheck(canvas, cx: circleX, cy: rowY, size: 29);
  } else {
    img.fillCircle(
      canvas,
      x: circleX,
      y: rowY,
      radius: 29,
      color: _emptyRing,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: circleX,
      y: rowY,
      radius: 21,
      color: _card,
      antialias: true,
    );
  }

  img.fillRect(
    canvas,
    x1: innerLeftX,
    y1: rowY - 22,
    x2: titleEndX,
    y2: rowY - 4,
    radius: 8,
    color: checked ? _ink : _pending,
  );
  img.fillRect(
    canvas,
    x1: innerLeftX,
    y1: rowY + 8,
    x2: subtitleEndX,
    y2: rowY + 19,
    radius: 5,
    color:
        checked ? img.ColorRgb8(183, 190, 230) : img.ColorRgb8(205, 210, 238),
  );
}

void _drawCheck(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int size,
}) {
  final double scale = size / 29.0;
  final int thickness = (9 * scale).round();
  final int capRadius = (thickness / 2).ceil();

  final int x1 = cx - (13 * scale).round();
  final int y1 = cy + (1 * scale).round();
  final int x2 = cx - (4 * scale).round();
  final int y2 = cy + (10 * scale).round();
  final int x3 = cx + (15 * scale).round();
  final int y3 = cy - (10 * scale).round();

  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: _card,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: _card,
    thickness: thickness,
    antialias: true,
  );

  for (final List<int> point in <List<int>>[
    <int>[x1, y1],
    <int>[x2, y2],
    <int>[x3, y3],
  ]) {
    img.fillCircle(
      canvas,
      x: point[0],
      y: point[1],
      radius: capRadius,
      color: _card,
      antialias: true,
    );
  }
}

List<double> _lerpRgb(List<int> a, List<int> b, double t) {
  final double clamped = t.clamp(0.0, 1.0).toDouble();
  return <double>[
    a[0] + (b[0] - a[0]) * clamped,
    a[1] + (b[1] - a[1]) * clamped,
    a[2] + (b[2] - a[2]) * clamped,
  ];
}

int _stableHash(String input) {
  int hash = 2166136261;
  for (final int code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}
