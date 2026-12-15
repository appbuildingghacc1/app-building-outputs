import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _logicalSize = 1024;
const int _supersample = 3;
const int _s = _logicalSize * _supersample;

typedef _Rgb = ({int r, int g, int b});

const _Rgb _tealStart = (r: 10, g: 124, b: 135);
const _Rgb _tealEnd = (r: 0, g: 69, b: 80);
const _Rgb _cream = (r: 255, g: 247, b: 232);
const _Rgb _ink = (r: 0, g: 73, b: 82);
const _Rgb _inkDeep = (r: 0, g: 50, b: 57);
const _Rgb _window = (r: 154, g: 215, b: 217);
const _Rgb _gold = (r: 255, g: 209, b: 102);

const List<_Rgb> _accents = <_Rgb>[
  (r: 255, g: 205, b: 86),
  (r: 255, g: 156, b: 116),
];

int _px(num logical) => (logical * _supersample).round();

img.Color _c(_Rgb rgb, [int alpha = 255]) {
  return img.ColorRgba8(rgb.r, rgb.g, rgb.b, alpha);
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

void main(List<String> args) {
  if (args.length < 2 || args[0].trim().isEmpty) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display-name> <design-style>',
    );
    exitCode = 64;
    return;
  }

  final name = args[0].trim();
  final style = args[1].trim();
  final seed = _stableHash('$name|$style');
  final accent = _accents[seed % _accents.length];
  final outDir = Directory('assets/icon')..createSync(recursive: true);

  final legacyCanvas = _buildBackground(seed);
  _drawSymbol(legacyCanvas, accent);
  final legacy = img.copyResize(
    legacyCanvas,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );

  final foregroundCanvas = img.Image(width: _s, height: _s, numChannels: 4);
  img.fill(foregroundCanvas, color: _c(_cream, 0));
  _drawSymbol(foregroundCanvas, accent);
  final foreground = img.copyResize(
    foregroundCanvas,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );

  final legacyFile = File('${outDir.path}/app_icon.png')
    ..writeAsBytesSync(img.encodePng(legacy));
  final foregroundFile = File('${outDir.path}/app_icon_foreground.png')
    ..writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated CarSpot icon for "$name" ($style).');
  stdout.writeln('  ${legacyFile.path}: ${legacyFile.lengthSync()} bytes');
  stdout.writeln(
    '  ${foregroundFile.path}: ${foregroundFile.lengthSync()} bytes',
  );
}

img.Image _buildBackground(int seed) {
  final image = img.Image(width: _s, height: _s, numChannels: 4);
  final last = (_s - 1).toDouble();

  for (var y = 0; y < _s; y++) {
    final ty = y / last;
    for (var x = 0; x < _s; x++) {
      final tx = x / last;
      final t = (tx * 0.30 + ty * 0.70).clamp(0.0, 1.0);
      final r = _lerpInt(_tealStart.r, _tealEnd.r, t);
      final g = _lerpInt(_tealStart.g, _tealEnd.g, t);
      final b = _lerpInt(_tealStart.b, _tealEnd.b, t);
      final dx = tx - 0.82;
      final dy = ty - 0.10;
      final glow = (1 - (dx * dx + dy * dy) / 0.34).clamp(0.0, 1.0);
      final lift = (glow * glow * 20).round();
      image.setPixelRgba(
        x,
        y,
        (r + lift).clamp(0, 255),
        (g + lift).clamp(0, 255),
        (b + lift).clamp(0, 255),
        255,
      );
    }
  }

  final drift = (((seed >> 8) % 3) - 1) * 26.0;

  _fillCircle(image, 856, 76, 360, img.ColorRgba8(255, 255, 255, 14));
  _fillCircle(image, 40, 1000, 430, img.ColorRgba8(0, 30, 38, 50));

  _line(
    image,
    -140,
    828 + drift,
    1160,
    236 + drift,
    62,
    img.ColorRgba8(255, 255, 255, 15),
  );
  _line(
    image,
    170 - drift,
    -90,
    880 - drift,
    1120,
    46,
    img.ColorRgba8(255, 255, 255, 11),
  );
  _line(
    image,
    -40,
    250 + drift,
    470,
    1130,
    32,
    img.ColorRgba8(0, 35, 42, 28),
  );

  _line(image, 842, 632, 914, 632, 12, img.ColorRgba8(255, 255, 255, 38));
  _line(image, 878, 596, 878, 668, 12, img.ColorRgba8(255, 255, 255, 38));
  _fillCircle(image, 128, 132, 12, img.ColorRgba8(255, 255, 255, 45));
  _fillCircle(image, 936, 884, 16, img.ColorRgba8(255, 247, 232, 40));

  return image;
}

void _drawSymbol(img.Image image, _Rgb accent) {
  const cx = 556.0;
  const cy = 448.0;
  const radius = 218.0;
  const tipY = 806.0;

  final tipDistance = tipY - cy;
  final cosTheta = radius / tipDistance;
  final sinTheta = math.sqrt(1 - cosTheta * cosTheta);
  final tangentX = radius * sinTheta;
  final tangentY = cy + radius * cosTheta;

  final start = const _Vec(228, 712);
  final c1 = const _Vec(292, 628);
  final c2 = const _Vec(354, 826);
  final end = const _Vec(556, 802);

  for (var index = 1; index <= 12; index++) {
    final t = 0.12 + (index / 13) * 0.84;
    final dot = _cubicPoint(start, c1, c2, end, t);
    final dotRadius = 15.0 - (index / 13) * 3.0;
    _fillCircle(image, dot.dx, dot.dy, dotRadius, _c(accent));
  }

  final shadow = img.ColorRgba8(0, 35, 42, 82);
  _fillCircle(image, start.dx + 4, start.dy + 8, 43, shadow);
  _fillCircle(image, cx + 10, cy + 28, radius + 2, shadow);
  _fillPolygon(
    image,
    <_Vec>[
      _Vec(cx - tangentX + 10, tangentY + 28),
      _Vec(cx + tangentX + 10, tangentY + 28),
      _Vec(cx + 10, tipY + 28),
    ],
    shadow,
  );

  final pinColor = _c(_cream);
  _fillCircle(image, cx, cy, radius, pinColor);
  _fillPolygon(
    image,
    <_Vec>[
      _Vec(cx - tangentX, tangentY),
      _Vec(cx + tangentX, tangentY),
      _Vec(cx, tipY),
    ],
    pinColor,
  );

  _fillRoundedRect(image, cx - 82, 372, cx + 82, 466, 34, _c(_ink));
  _fillRoundedRect(image, cx - 138, 438, cx + 138, 562, 44, _c(_ink));
  _fillRoundedRect(image, cx - 66, 394, cx - 8, 442, 14, _c(_window));
  _fillRoundedRect(image, cx + 8, 394, cx + 66, 442, 14, _c(_window));
  _fillCircle(image, cx - 112, 516, 11, _c(_gold));
  _fillCircle(image, cx + 112, 516, 11, _c(_gold));

  _fillCircle(image, cx - 76, 566, 38, _c(_inkDeep));
  _fillCircle(image, cx + 76, 566, 38, _c(_inkDeep));
  _fillCircle(image, cx - 76, 566, 15, _c(accent));
  _fillCircle(image, cx + 76, 566, 15, _c(accent));

  _fillCircle(image, start.dx, start.dy, 42, pinColor);
  _fillCircle(image, start.dx, start.dy, 27, _c(accent));
  _fillCircle(image, start.dx, start.dy, 12, pinColor);
}

int _lerpInt(int a, int b, double t) => (a + (b - a) * t).round();

_Vec _cubicPoint(
  _Vec p0,
  _Vec p1,
  _Vec p2,
  _Vec p3,
  double t,
) {
  final u = 1 - t;
  return _Vec(
    u * u * u * p0.dx +
        3 * u * u * t * p1.dx +
        3 * u * t * t * p2.dx +
        t * t * t * p3.dx,
    u * u * u * p0.dy +
        3 * u * u * t * p1.dy +
        3 * u * t * t * p2.dy +
        t * t * t * p3.dy,
  );
}

void _fillCircle(
  img.Image image,
  double cx,
  double cy,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: _px(cx),
    y: _px(cy),
    radius: _px(radius),
    color: color,
    antialias: true,
  );
}

void _fillRoundedRect(
  img.Image image,
  double left,
  double top,
  double right,
  double bottom,
  double radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: _px(left),
    y1: _px(top),
    x2: _px(right),
    y2: _px(bottom),
    radius: _px(radius),
    color: color,
  );
}

void _fillPolygon(img.Image image, List<_Vec> points, img.Color color) {
  img.fillPolygon(
    image,
    vertices: points
        .map((_Vec point) => img.Point(_px(point.dx), _px(point.dy)))
        .toList(growable: false),
    color: color,
  );
}

void _line(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: _px(x1),
    y1: _px(y1),
    x2: _px(x2),
    y2: _px(y2),
    thickness: _px(thickness),
    color: color,
  );
}

class _Vec {
  const _Vec(this.dx, this.dy);

  final double dx;
  final double dy;
}
