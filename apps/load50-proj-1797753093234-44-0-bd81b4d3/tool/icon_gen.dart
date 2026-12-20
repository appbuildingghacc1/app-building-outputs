import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

// Geometry reference: Material Symbols "checklist_rounded", redrawn for this
// habit tracker with a circular progress halo and a tonal green palette.
const int _canvasSize = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final tone = _toneFor('$name|$style');

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  final icon = _renderOpaque(tone);
  final foreground = _renderForeground(tone);

  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    '${outputDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated "$name" launcher icon in $style style.');
}

class _Tone {
  const _Tone({
    required this.accentR,
    required this.accentG,
    required this.accentB,
  });

  final int accentR;
  final int accentG;
  final int accentB;
}

const _Tone _coral = _Tone(accentR: 255, accentG: 143, accentB: 107);
const _Tone _amber = _Tone(accentR: 255, accentG: 183, accentB: 107);

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

_Tone _toneFor(String seed) {
  return (_stableHash(seed) & 1) == 0 ? _coral : _amber;
}

img.Color _rgba(int r, int g, int b, [int a = 255]) => img.ColorRgba8(r, g, b, a);

img.Image _blank() => img.Image(width: _canvasSize, height: _canvasSize, numChannels: 4);

img.Image _renderOpaque(_Tone tone) {
  final image = _blank();
  const top = <int>[13, 62, 51];
  const bottom = <int>[24, 104, 84];

  for (var y = 0; y < _canvasSize; y++) {
    final t = y / (_canvasSize - 1);
    final color = _rgba(
      (top[0] + (bottom[0] - top[0]) * t).round(),
      (top[1] + (bottom[1] - top[1]) * t).round(),
      (top[2] + (bottom[2] - top[2]) * t).round(),
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: color,
      alphaBlend: false,
    );
  }

  img.fillCircle(
    image,
    x: 858,
    y: 120,
    radius: 316,
    color: _rgba(31, 117, 95),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 112,
    y: 948,
    radius: 332,
    color: _rgba(10, 52, 43),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 424,
    color: _rgba(173, 236, 214, 28),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 178,
    y: 208,
    radius: 27,
    color: _rgba(tone.accentR, tone.accentG, tone.accentB),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 866,
    y: 820,
    radius: 17,
    color: _rgba(244, 251, 247, 180),
    antialias: true,
  );

  _drawSymbol(image, cx: 512, cy: 512, scale: 1.15, tone: tone);
  return image;
}

img.Image _renderForeground(_Tone tone) {
  final image = _blank();
  img.fill(image, color: _rgba(0, 0, 0, 0));
  _drawSymbol(image, cx: 512, cy: 512, scale: 0.86, tone: tone);
  return image;
}

void _drawSymbol(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required _Tone tone,
}) {
  final card = _rgba(246, 251, 247);
  final shadow = _rgba(5, 36, 29, 120);
  final accent = _rgba(tone.accentR, tone.accentG, tone.accentB);
  final doneTeal = _rgba(28, 107, 87);
  final onAccent = _rgba(12, 58, 47);
  final pendingRing = _rgba(143, 180, 167);
  final pendingBar = _rgba(185, 211, 200);

  final left = (cx - 215 * scale).round();
  final right = (cx + 215 * scale).round();
  final top = (cy - 360 * scale).round();
  final bottom = (cy + 360 * scale).round();
  final cardRadius = (140 * scale).round();
  final shadowOffset = (16 * scale).round();

  _roundedRect(
    image,
    left: left,
    top: top + shadowOffset,
    right: right,
    bottom: bottom + shadowOffset,
    radius: cardRadius,
    color: shadow,
  );
  _roundedRect(
    image,
    left: left,
    top: top,
    right: right,
    bottom: bottom,
    radius: cardRadius,
    color: card,
  );

  const rowCenters = <double>[-182, 0, 182];
  for (var row = 0; row < rowCenters.length; row++) {
    final rowY = cy + rowCenters[row] * scale;
    final circleX = (cx - 108 * scale).round();
    final circleY = rowY.round();
    final circleRadius = (52 * scale).round();

    if (row == 0) {
      img.fillCircle(
        image,
        x: circleX,
        y: circleY,
        radius: circleRadius,
        color: accent,
        antialias: true,
      );
      _drawCheck(image, cx: circleX, cy: circleY, scale: scale, color: onAccent);
    } else if (row == 1) {
      img.fillCircle(
        image,
        x: circleX,
        y: circleY,
        radius: circleRadius,
        color: doneTeal,
        antialias: true,
      );
      _drawCheck(image, cx: circleX, cy: circleY, scale: scale, color: card);
    } else {
      img.fillCircle(
        image,
        x: circleX,
        y: circleY,
        radius: circleRadius,
        color: pendingRing,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: circleX,
        y: circleY,
        radius: circleRadius - (13 * scale).round(),
        color: card,
        antialias: true,
      );
    }

    final barLeft = (cx - 22 * scale).round();
    final barRight = (cx + 148 * scale).round();
    final barHalfHeight = (22 * scale).round();
    _roundedRect(
      image,
      left: barLeft,
      top: (rowY - barHalfHeight).round(),
      right: barRight,
      bottom: (rowY + barHalfHeight).round(),
      radius: (22 * scale).round(),
      color: row < 2 ? doneTeal : pendingBar,
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required img.Color color,
}) {
  final points = <List<int>>[
    <int>[(cx - 24 * scale).round(), (cy + 2 * scale).round()],
    <int>[(cx - 6 * scale).round(), (cy + 20 * scale).round()],
    <int>[(cx + 28 * scale).round(), (cy - 20 * scale).round()],
  ];
  final radius = (11 * scale).round();

  for (var index = 0; index < points.length - 1; index++) {
    _drawCapsule(
      image,
      x1: points[index][0],
      y1: points[index][1],
      x2: points[index + 1][0],
      y2: points[index + 1][1],
      radius: radius,
      color: color,
    );
  }
}

void _drawCapsule(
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
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / math.max(1.0, radius * 0.45)).ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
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

void _roundedRect(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required int radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: color,
  );
}
