import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.card,
    required this.barDone,
    required this.barTodo,
  });

  final img.ColorRgba8 primary;
  final img.ColorRgba8 primaryDark;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 card;
  final img.ColorRgba8 barDone;
  final img.ColorRgba8 barTodo;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    primary: img.ColorRgba8(79, 91, 213, 255),
    primaryDark: img.ColorRgba8(52, 63, 168, 255),
    accent: img.ColorRgba8(255, 111, 97, 255),
    card: img.ColorRgba8(255, 255, 255, 255),
    barDone: img.ColorRgba8(217, 221, 255, 255),
    barTodo: img.ColorRgba8(230, 232, 242, 255),
  ),
  _Palette(
    primary: img.ColorRgba8(15, 118, 110, 255),
    primaryDark: img.ColorRgba8(11, 79, 74, 255),
    accent: img.ColorRgba8(255, 179, 0, 255),
    card: img.ColorRgba8(255, 255, 255, 255),
    barDone: img.ColorRgba8(211, 241, 236, 255),
    barTodo: img.ColorRgba8(230, 236, 234, 255),
  ),
  _Palette(
    primary: img.ColorRgba8(123, 67, 151, 255),
    primaryDark: img.ColorRgba8(82, 38, 95, 255),
    accent: img.ColorRgba8(61, 220, 151, 255),
    card: img.ColorRgba8(255, 255, 255, 255),
    barDone: img.ColorRgba8(232, 217, 242, 255),
    barTodo: img.ColorRgba8(236, 232, 239, 255),
  ),
  _Palette(
    primary: img.ColorRgba8(46, 125, 50, 255),
    primaryDark: img.ColorRgba8(27, 94, 32, 255),
    accent: img.ColorRgba8(255, 138, 101, 255),
    card: img.ColorRgba8(255, 255, 255, 255),
    barDone: img.ColorRgba8(217, 239, 217, 255),
    barTodo: img.ColorRgba8(231, 238, 231, 255),
  ),
  _Palette(
    primary: img.ColorRgba8(194, 65, 12, 255),
    primaryDark: img.ColorRgba8(138, 44, 7, 255),
    accent: img.ColorRgba8(37, 99, 235, 255),
    card: img.ColorRgba8(255, 255, 255, 255),
    barDone: img.ColorRgba8(255, 226, 211, 255),
    barTodo: img.ColorRgba8(240, 234, 230, 255),
  ),
];

int _hash(String value) {
  int hash = 0x811C9DC5;
  for (final int code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 23';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _hash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final img.Image full = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(full, color: img.ColorRgba8(0, 0, 0, 255));
  _drawBackground(full, palette, seed);
  _drawSymbol(full, palette, scale: 1.26, withShadow: true);

  final img.Image foreground =
      img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette, scale: 1.0, withShadow: false);

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $name icon (style: $style) at assets/icon/app_icon.png '
    'and assets/icon/app_icon_foreground.png',
  );
}

void _drawBackground(img.Image image, _Palette palette, int seed) {
  final img.ColorRgba8 top = palette.primary;
  final img.ColorRgba8 bottom = palette.primaryDark;
  for (int y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final int r = (top.r + (bottom.r - top.r) * t).round();
    final int g = (top.g + (bottom.g - top.g) * t).round();
    final int b = (top.b + (bottom.b - top.b) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  final int shift = (seed % 41) - 20;
  img.fillCircle(
    image,
    x: 890 + shift,
    y: 120 - shift ~/ 2,
    radius: 310,
    color: img.ColorRgba8(255, 255, 255, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 120 - shift,
    y: 930 + shift ~/ 2,
    radius: 350,
    color: img.ColorRgba8(18, 22, 72, 44),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 190 + shift,
    y: 206,
    radius: 46,
    color: palette.accent,
    antialias: true,
  );
}

void _drawSymbol(
  img.Image image,
  _Palette palette, {
  required double scale,
  required bool withShadow,
}) {
  const double center = 512;

  int x(double value) => (center + (value - center) * scale).round();
  int y(double value) => (center + (value - center) * scale).round();
  int len(double value) => math.max(1, (value * scale).round());

  final img.ColorRgba8 white = img.ColorRgba8(255, 255, 255, 255);

  final int left = x(292);
  final int top = y(262);
  final int right = x(732);
  final int bottom = y(762);
  final int cardRadius = len(72);

  if (withShadow) {
    img.fillRect(
      image,
      x1: left,
      y1: y(262 + 16),
      x2: right,
      y2: y(762 + 16),
      radius: len(84),
      color: img.ColorRgba8(16, 20, 70, 70),
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: cardRadius,
    color: palette.card,
  );

  const double circleCenterX = 362;
  const List<double> rowCenters = <double>[362, 512, 662];
  const List<double> barEnds = <double>[690, 652, 676];

  for (int i = 0; i < rowCenters.length; i++) {
    final double cyBase = rowCenters[i];
    final int cx = x(circleCenterX);
    final int cy = y(cyBase);
    final int circleRadius = len(44);

    if (i < 2) {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: circleRadius,
        color: palette.primary,
        antialias: true,
      );
      img.fillPolygon(
        image,
        vertices: <img.Point>[
          img.Point(x(circleCenterX - 24), y(cyBase - 2)),
          img.Point(x(circleCenterX - 6), y(cyBase + 17)),
          img.Point(x(circleCenterX + 27), y(cyBase - 19)),
          img.Point(x(circleCenterX + 17), y(cyBase - 26)),
          img.Point(x(circleCenterX - 6), y(cyBase + 1)),
          img.Point(x(circleCenterX - 15), y(cyBase - 9)),
        ],
        color: white,
      );
    } else {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: circleRadius,
        color: palette.primary,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: len(31),
        color: palette.card,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: len(13),
        color: palette.accent,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: x(432),
      y1: y(cyBase - 13),
      x2: x(barEnds[i]),
      y2: y(cyBase + 13),
      radius: len(13),
      color: i < 2 ? palette.barDone : palette.barTodo,
    );
  }
}
