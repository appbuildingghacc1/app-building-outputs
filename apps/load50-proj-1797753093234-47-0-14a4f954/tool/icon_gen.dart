import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.primary,
    required this.success,
    required this.pending,
    required this.inner,
  });

  final List<int> top;
  final List<int> bottom;
  final List<int> primary;
  final List<int> success;
  final List<int> pending;
  final List<int> inner;
}

const List<_Palette> _palettes = [
  _Palette(
    top: [67, 81, 214],
    bottom: [122, 90, 232],
    primary: [62, 75, 198],
    success: [30, 158, 106],
    pending: [216, 213, 242],
    inner: [236, 234, 251],
  ),
  _Palette(
    top: [13, 128, 128],
    bottom: [38, 166, 154],
    primary: [16, 107, 108],
    success: [233, 150, 46],
    pending: [206, 231, 229],
    inner: [228, 243, 241],
  ),
  _Palette(
    top: [222, 96, 74],
    bottom: [243, 156, 86],
    primary: [176, 66, 54],
    success: [32, 146, 104],
    pending: [240, 219, 202],
    inner: [250, 236, 224],
  ),
  _Palette(
    top: [103, 58, 178],
    bottom: [190, 82, 164],
    primary: [90, 48, 154],
    success: [36, 160, 120],
    pending: [224, 213, 238],
    inner: [240, 232, 248],
  ),
];

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'modern';

  final signature = style.codeUnits.fold<int>(
    0,
    (value, unit) => (value * 31 + unit) & 0x7fffffff,
  );
  final normalized = style.toLowerCase();
  final palette = normalized.contains('modern')
      ? _palettes[0]
      : _palettes[signature % _palettes.length];

  final background = _renderBackground(palette);
  final foreground = _renderForeground(palette);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" in "$style" style.');
}

img.Image _renderBackground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 3);
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgb(_mix(palette.top, palette.bottom, t)),
    );
  }

  img.fillCircle(
    image,
    x: 838,
    y: 196,
    radius: 236,
    color: _rgba(255, 255, 255, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 168,
    y: 856,
    radius: 268,
    color: _rgba(255, 255, 255, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 892,
    y: 748,
    radius: 24,
    color: _rgba(255, 255, 255, 56),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 130,
    y: 286,
    radius: 18,
    color: _rgba(255, 255, 255, 48),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 772,
    y: 924,
    radius: 13,
    color: _rgba(255, 255, 255, 44),
    antialias: true,
  );

  _drawSymbol(image, palette);
  return image;
}

img.Image _renderForeground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(image, palette);
  return image;
}

/// Draws a rounded checklist card with two checked rows and one open row.
/// All geometry stays inside the central 66% adaptive-icon safe zone.
void _drawSymbol(img.Image canvas, _Palette palette) {
  final primary = _rgb(palette.primary);
  final cardColor = _rgb([251, 250, 255]);
  final cardShadow = _rgba(18, 22, 74, 84);

  _roundedRect(
    canvas,
    x: 260,
    y: 232,
    width: 504,
    height: 592,
    radius: 76,
    color: cardShadow,
  );
  _roundedRect(
    canvas,
    x: 260,
    y: 216,
    width: 504,
    height: 592,
    radius: 76,
    color: cardColor,
  );

  const rowYs = [360, 512, 664];
  const barEnds = [668, 624, 648];
  const checkboxX = 402;
  const barStart = 492;
  const checkboxRadius = 54;

  for (var row = 0; row < rowYs.length; row++) {
    final y = rowYs[row];
    final done = row < 2;

    if (done) {
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: y,
        radius: checkboxRadius,
        color: _rgb(palette.success),
        antialias: true,
      );
      final checkColor = _rgb([255, 255, 255]);
      _capsule(canvas, checkboxX - 24, y + 2, checkboxX - 6, y + 20, 9, checkColor);
      _capsule(canvas, checkboxX - 6, y + 20, checkboxX + 26, y - 22, 9, checkColor);
    } else {
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: y,
        radius: checkboxRadius,
        color: primary,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: checkboxX,
        y: y,
        radius: checkboxRadius - 12,
        color: _rgb(palette.inner),
        antialias: true,
      );
    }

    _roundedRect(
      canvas,
      x: barStart,
      y: y - 17,
      width: barEnds[row] - barStart,
      height: 34,
      radius: 17,
      color: done ? primary : _rgb(palette.pending),
    );
  }
}

void _roundedRect(
  img.Image canvas, {
  required int x,
  required int y,
  required int width,
  required int height,
  required int radius,
  required img.Color color,
}) {
  img.fillRect(
    canvas,
    x1: x,
    y1: y,
    x2: x + width - 1,
    y2: y + height - 1,
    radius: radius,
    color: color,
  );
}

void _capsule(
  img.Image canvas,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  img.Color color,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, distance.ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius.round(),
      color: color,
      antialias: true,
    );
  }
}

List<int> _mix(List<int> a, List<int> b, double t) {
  return [
    (a[0] + (b[0] - a[0]) * t).round(),
    (a[1] + (b[1] - a[1]) * t).round(),
    (a[2] + (b[2] - a[2]) * t).round(),
  ];
}

img.ColorRgb8 _rgb(List<int> channels) =>
    img.ColorRgb8(channels[0], channels[1], channels[2]);

img.ColorRgba8 _rgba(int r, int g, int b, int a) =>
    img.ColorRgba8(r, g, b, a);
