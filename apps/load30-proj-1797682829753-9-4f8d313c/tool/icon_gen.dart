import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int hash = _stableHash('$name|$style');
  final img.Color accent = _accentFor(hash);
  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image opaque = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _paintBackground(opaque);
  _paintSymbol(opaque, scale: 0.86, accent: accent);

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _paintSymbol(foreground, scale: 0.90, accent: accent);

  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Wrote launcher icons for "$name" ($style) to ${output.path}',
  );
}

void _paintBackground(img.Image image) {
  for (int y = 0; y < image.height; y += 1) {
    final double t = y / (image.height - 1);
    final img.Color color = img.ColorRgb8(
      _lerp(15, 7, t),
      _lerp(79, 49, t),
      _lerp(71, 45, t),
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: color,
    );
  }
  img.fillCircle(
    image,
    x: 512,
    y: 420,
    radius: 430,
    color: img.ColorRgba8(231, 246, 239, 18),
    antialias: true,
  );
}

void _paintSymbol(
  img.Image image, {
  required double scale,
  required img.Color accent,
}) {
  final _Canvas t = _Canvas(scale);
  final img.Color ink = img.ColorRgb8(12, 55, 49);
  final img.Color card = img.ColorRgb8(232, 247, 239);

  img.fillRect(
    image,
    x1: t.x(422),
    y1: t.y(136),
    x2: t.x(602),
    y2: t.y(260),
    radius: t.n(58),
    color: card,
  );
  img.fillRect(
    image,
    x1: t.x(232),
    y1: t.y(192),
    x2: t.x(792),
    y2: t.y(832),
    radius: t.n(110),
    color: card,
  );

  const List<int> rowCenters = <int>[344, 512, 680];
  for (int index = 0; index < rowCenters.length; index += 1) {
    final int centerY = rowCenters[index];
    final int top = centerY - 52;
    final int bottom = centerY + 52;

    img.fillRect(
      image,
      x1: t.x(300),
      y1: t.y(top),
      x2: t.x(404),
      y2: t.y(bottom),
      radius: t.n(22),
      color: ink,
    );

    if (index < 2) {
      _thickLine(
        image,
        t.x(328),
        t.y(centerY - 4),
        t.x(356),
        t.y(centerY + 24),
        t.n(16),
        accent,
      );
      _thickLine(
        image,
        t.x(356),
        t.y(centerY + 24),
        t.x(392),
        t.y(centerY - 28),
        t.n(16),
        accent,
      );
    } else {
      img.fillRect(
        image,
        x1: t.x(316),
        y1: t.y(top + 16),
        x2: t.x(388),
        y2: t.y(bottom - 16),
        radius: t.n(10),
        color: card,
      );
    }

    _thickLine(
      image,
      t.x(456),
      t.y(centerY),
      t.x(700),
      t.y(centerY),
      t.n(42),
      ink,
    );
  }
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: false,
  );
  final int radius = math.max(1, thickness ~/ 2);
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

img.Color _accentFor(int hash) {
  const List<List<int>> accents = <List<int>>[
    <int>[255, 138, 101],
    <int>[255, 193, 94],
    <int>[196, 167, 255],
  ];
  final List<int> rgb = accents[hash % accents.length];
  return img.ColorRgb8(rgb[0], rgb[1], rgb[2]);
}

int _stableHash(String value) {
  int hash = 17;
  for (final int code in value.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}

int _lerp(int start, int end, double t) =>
    (start + (end - start) * t).round();

class _Canvas {
  const _Canvas(this.scale);

  final double scale;

  int x(num value) => (512 + (value - 512) * scale).round();

  int y(num value) => (512 + (value - 484) * scale).round();

  int n(num value) => math.max(1, (value * scale).round());
}
