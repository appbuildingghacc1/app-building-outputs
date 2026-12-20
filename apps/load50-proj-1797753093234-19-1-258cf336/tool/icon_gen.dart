import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final styleKey = style.toLowerCase();
  final palette = _paletteForStyle(styleKey);

  final icon = _paint(foreground: false, palette: palette);
  final foreground = _paint(foreground: true, palette: palette);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(icon, level: 6),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground, level: 6),
  );

  stdout.writeln('Generated launcher icons for "$name" in style "$style".');
}

class _IconPalette {
  const _IconPalette({
    required this.accent,
    required this.onAccent,
  });

  final img.Color accent;
  final img.Color onAccent;
}

_IconPalette _paletteForStyle(String styleKey) {
  if (styleKey.contains('bold') ||
      styleKey.contains('playful') ||
      styleKey.contains('expressive')) {
    return _IconPalette(
      accent: _hex(0xF08A62),
      onAccent: _hex(0x361812),
    );
  }
  if (styleKey.contains('calm') || styleKey.contains('minimal')) {
    return _IconPalette(
      accent: _hex(0x8FD3B3),
      onAccent: _hex(0x102E25),
    );
  }
  return _IconPalette(
    accent: _hex(0xF2B05E),
    onAccent: _hex(0x1C312A),
  );
}

img.Image _paint({required bool foreground, required _IconPalette palette}) {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: _rgba(0, 0, 0, 0));

  if (!foreground) {
    _paintBackground(canvas);
  }
  _paintChecklistSymbol(canvas, palette);
  return canvas;
}

void _paintBackground(img.Image canvas) {
  img.fill(canvas, color: _hex(0x0F332C));

  img.fillCircle(
    canvas,
    x: 826,
    y: 176,
    radius: 372,
    color: _hex(0x17473C),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 826,
    y: 176,
    radius: 248,
    color: _hex(0x1E5649),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 138,
    y: 886,
    radius: 344,
    color: _hex(0x0B2924),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 512,
    y: 512,
    radius: 392,
    color: _rgba(42, 110, 93, 62),
    antialias: true,
  );

  const dots = [
    (110, 122, 10),
    (144, 122, 6),
    (168, 122, 4),
    (914, 902, 10),
    (880, 902, 6),
    (856, 902, 4),
  ];
  for (final dot in dots) {
    img.fillCircle(
      canvas,
      x: dot.$1,
      y: dot.$2,
      radius: dot.$3,
      color: _rgba(211, 238, 227, 180),
      antialias: true,
    );
  }
}

void _paintChecklistSymbol(img.Image canvas, _IconPalette palette) {
  const cream = 0xF4FBF6;
  const green = 0x2E7D63;
  const paleMint = 0xCFE4DA;
  const mutedMint = 0xC9DDD3;

  _roundedRect(canvas, 256, 242, 800, 836, 116, _rgba(5, 27, 23, 120));

  img.fillCircle(
    canvas,
    x: 738,
    y: 730,
    radius: 90,
    color: _rgba(5, 27, 23, 120),
    antialias: true,
  );

  _roundedRect(canvas, 232, 206, 776, 782, 112, _hex(cream));

  _roundedRect(canvas, 316, 274, 392, 304, 15, _hex(green));
  _roundedRect(canvas, 408, 274, 492, 304, 15, _hex(0xD5E9DF));

  const rowCenters = [394, 520, 646];
  const lineEnds = [704, 648, 630];

  for (var i = 0; i < rowCenters.length; i++) {
    final y = rowCenters[i];
    final done = i < 2;

    if (done) {
      img.fillCircle(
        canvas,
        x: 364,
        y: y,
        radius: 44,
        color: _hex(green),
        antialias: true,
      );
      _stroke(
        canvas,
        [
          img.Point(342, y + 2),
          img.Point(359, y + 19),
          img.Point(388, y - 16),
        ],
        color: _hex(cream),
        thickness: 18,
      );
    } else {
      img.fillCircle(
        canvas,
        x: 364,
        y: y,
        radius: 44,
        color: _hex(paleMint),
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: 364,
        y: y,
        radius: 32,
        color: _hex(cream),
        antialias: true,
      );
    }

    _roundedRect(
      canvas,
      446,
      y - 14,
      lineEnds[i],
      y + 14,
      14,
      _hex(done ? green : mutedMint),
    );
  }

  img.fillCircle(
    canvas,
    x: 732,
    y: 724,
    radius: 82,
    color: palette.accent,
    antialias: true,
  );
  _stroke(
    canvas,
    [
      img.Point(690, 726),
      img.Point(717, 753),
      img.Point(774, 692),
    ],
    color: palette.onAccent,
    thickness: 22,
  );
}

void _roundedRect(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.fillRect(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    radius: radius,
    color: color,
  );
}

void _stroke(
  img.Image canvas,
  List<img.Point> points, {
  required img.Color color,
  required int thickness,
}) {
  final radius = thickness ~/ 2;
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[i];
    final b = points[i + 1];
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final distance = math.sqrt(dx * dx + dy * dy);
    final steps = math.max(1, distance.ceil());
    for (var step = 0; step <= steps; step++) {
      final t = step / steps;
      img.fillCircle(
        canvas,
        x: (a.x + dx * t).round(),
        y: (a.y + dy * t).round(),
        radius: radius,
        color: color,
        antialias: true,
      );
    }
  }
}

img.Color _hex(int value, {int alpha = 0xFF}) {
  return img.ColorRgba8(
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
    alpha,
  );
}

img.Color _rgba(int red, int green, int blue, int alpha) {
  return img.ColorRgba8(red, green, blue, alpha);
}
