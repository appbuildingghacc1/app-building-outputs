import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _cx = _size / 2;
const double _cy = _size / 2;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

class _Palette {
  const _Palette(this.top, this.bottom, this.disc, this.check, this.accent);

  final _Rgb top;
  final _Rgb bottom;
  final _Rgb disc;
  final _Rgb check;
  final _Rgb accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    _Rgb(0x1B, 0x4A, 0x34),
    _Rgb(0x43, 0x82, 0x5D),
    _Rgb(0xEA, 0xF5, 0xEE),
    _Rgb(0x1B, 0x4A, 0x34),
    _Rgb(0xF2, 0xC1, 0x4E),
  ),
  _Palette(
    _Rgb(0x12, 0x3D, 0x4F),
    _Rgb(0x2F, 0x76, 0x8A),
    _Rgb(0xE6, 0xF4, 0xF6),
    _Rgb(0x12, 0x3D, 0x4F),
    _Rgb(0xF4, 0xB8, 0x60),
  ),
  _Palette(
    _Rgb(0x28, 0x37, 0x60),
    _Rgb(0x4D, 0x61, 0x9A),
    _Rgb(0xEC, 0xEE, 0xF9),
    _Rgb(0x28, 0x37, 0x60),
    _Rgb(0xE8, 0xC4, 0x68),
  ),
  _Palette(
    _Rgb(0x45, 0x2A, 0x42),
    _Rgb(0x7C, 0x4B, 0x70),
    _Rgb(0xF6, 0xEC, 0xF3),
    _Rgb(0x45, 0x2A, 0x42),
    _Rgb(0xEF, 0xC4, 0x6A),
  ),
];

void main(List<String> args) {
  final String name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 25';
  final String style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'modern';
  final _Palette palette =
      _palettes[_stableHash('$name|$style') % _palettes.length];

  final Directory dir = Directory('assets/icon')..createSync(recursive: true);

  final img.Image icon = _render(palette, opaque: true);
  final img.Image foreground = _render(palette, opaque: false);

  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for $name ($style).');
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.Image _render(_Palette palette, {required bool opaque}) {
  final img.Image image = opaque
      ? img.Image(width: _size, height: _size, numChannels: 3)
      : img.Image(width: _size, height: _size, numChannels: 4);

  if (opaque) {
    for (int y = 0; y < _size; y++) {
      final double t = y / (_size - 1);
      final int r = _lerp(palette.top.r, palette.bottom.r, t);
      final int g = _lerp(palette.top.g, palette.bottom.g, t);
      final int b = _lerp(palette.top.b, palette.bottom.b, t);
      for (int x = 0; x < _size; x++) {
        image.setPixelRgb(x, y, r, g, b);
      }
    }
  }

  final int discRadius = opaque ? 278 : 236;
  final double arcRadius = opaque ? 336 : 296;
  final double arcHalf = opaque ? 13 : 11;
  final double scale = opaque ? 1.0 : 0.84;
  final double halfStroke = 29 * scale;

  final double ax1 = _cx + (-104 * scale);
  final double ay1 = _cy + (10 * scale);
  final double ax2 = _cx + (-28 * scale);
  final double ay2 = _cy + (84 * scale);
  final double ax3 = _cx + (116 * scale);
  final double ay3 = _cy + (-80 * scale);

  const double startAngle = -150 * math.pi / 180;
  const double sweep = 240 * math.pi / 180;

  final double startX = _cx + arcRadius * math.cos(startAngle);
  final double startY = _cy + arcRadius * math.sin(startAngle);
  final double endX = _cx + arcRadius * math.cos(startAngle + sweep);
  final double endY = _cy + arcRadius * math.sin(startAngle + sweep);

  for (int y = 0; y < _size; y++) {
    for (int x = 0; x < _size; x++) {
      final double px = x + 0.5;
      final double py = y + 0.5;
      final double dx = px - _cx;
      final double dy = py - _cy;
      final double dist = math.sqrt(dx * dx + dy * dy);

      if (dist > arcRadius + arcHalf + 2 && dist > discRadius + 2) {
        continue;
      }

      double arcCoverage = 0;
      final double radial = (dist - arcRadius).abs() - arcHalf;
      if (radial < 1) {
        double rel = math.atan2(dy, dx) - startAngle;
        while (rel < 0) {
          rel += 2 * math.pi;
        }
        while (rel >= 2 * math.pi) {
          rel -= 2 * math.pi;
        }
        if (rel <= sweep) {
          arcCoverage = _coverage(radial);
        }
      }
      final double cap1 = math.sqrt(
            (px - startX) * (px - startX) + (py - startY) * (py - startY),
          ) -
          arcHalf;
      final double cap2 = math.sqrt(
            (px - endX) * (px - endX) + (py - endY) * (py - endY),
          ) -
          arcHalf;
      arcCoverage = math.max(
        arcCoverage,
        math.max(_coverage(cap1), _coverage(cap2)),
      );
      if (arcCoverage > 0) {
        _paint(image, x, y, palette.accent, arcCoverage, opaque);
      }

      final double discCoverage = _coverage(dist - discRadius);
      if (discCoverage > 0) {
        _paint(image, x, y, palette.disc, discCoverage, opaque);
      }

      final double leg1 =
          _segmentDistance(px, py, ax1, ay1, ax2, ay2) - halfStroke;
      final double leg2 =
          _segmentDistance(px, py, ax2, ay2, ax3, ay3) - halfStroke;
      final double checkCoverage =
          math.max(_coverage(leg1), _coverage(leg2));
      if (checkCoverage > 0) {
        _paint(image, x, y, palette.check, checkCoverage, opaque);
      }
    }
  }

  return image;
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();

double _coverage(double signedDistance) =>
    (0.5 - signedDistance).clamp(0.0, 1.0).toDouble();

double _segmentDistance(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double vx = bx - ax;
  final double vy = by - ay;
  final double wx = px - ax;
  final double wy = py - ay;
  final double len2 = vx * vx + vy * vy;
  final double t = len2 == 0
      ? 0
      : ((wx * vx + wy * vy) / len2).clamp(0.0, 1.0).toDouble();
  final double cx = ax + vx * t;
  final double cy = ay + vy * t;
  final double dx = px - cx;
  final double dy = py - cy;
  return math.sqrt(dx * dx + dy * dy);
}

void _paint(
  img.Image image,
  int x,
  int y,
  _Rgb color,
  double coverage,
  bool opaque,
) {
  final double sa = coverage.clamp(0.0, 1.0).toDouble();
  if (opaque) {
    final img.Pixel p = image.getPixel(x, y);
    image.setPixelRgb(
      x,
      y,
      (p.r + (color.r - p.r) * sa).round(),
      (p.g + (color.g - p.g) * sa).round(),
      (p.b + (color.b - p.b) * sa).round(),
    );
    return;
  }

  final img.Pixel p = image.getPixel(x, y);
  final double da = p.a / 255.0;
  final double oa = sa + da * (1 - sa);
  if (oa <= 0) {
    return;
  }
  image.setPixelRgba(
    x,
    y,
    ((color.r * sa + p.r * da * (1 - sa)) / oa).round(),
    ((color.g * sa + p.g * da * (1 - sa)) / oa).round(),
    ((color.b * sa + p.b * da * (1 - sa)) / oa).round(),
    (oa * 255).round(),
  );
}
