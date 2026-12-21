import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = 512;
const double _ringRadius = 300;
const double _ringHalfWidth = 28;
const double _checkHalfWidth = 30;
const double _arcStart = -math.pi / 2;
const double _arcSpan = math.pi * 2 * 0.66;

const _Color _mint = _Color(167, 216, 189);
const _Color _cream = _Color(248, 242, 227);
const _Color _backgroundCenter = _Color(61, 107, 91);
const _Color _backgroundEdge = _Color(28, 51, 44);
const _Color _backgroundGlow = _Color(80, 130, 112);

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 66';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';

  final seed = _stableHash('$name|$style');
  final accent =
      seed.isEven ? const _Color(242, 192, 120) : const _Color(240, 166, 140);

  final opaque = _render(withBackground: true, accent: accent);
  final foreground = _render(withBackground: false, accent: accent);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for $name ($style) in ${directory.path}',
  );
}

img.Image _render({required bool withBackground, required _Color accent}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final px = x + 0.5;
      final py = y + 0.5;

      var color =
          withBackground ? _background(px, py) : const _Color(0, 0, 0, 0);

      final shadow = _checkMask(px, py - 10);
      if (shadow > 0) {
        color = _over(_Color(8, 24, 19, 0.24 * shadow), color);
      }

      final ring = _ringMask(px, py);
      if (ring > 0) {
        final ringColor = _ringColor(px, py, accent);
        color = _over(ringColor.withAlpha(ring), color);
      }

      final check = _checkMask(px, py);
      if (check > 0) {
        color = _over(_cream.withAlpha(check), color);
      }

      image.setPixelRgba(
        x,
        y,
        _byte(color.r),
        _byte(color.g),
        _byte(color.b),
        _byte(color.a * 255),
      );
    }
  }

  return image;
}

_Color _background(double px, double py) {
  final dx = px - _center;
  final dy = py - _center;
  final radial = (math.sqrt(dx * dx + dy * dy) / 720).clamp(0.0, 1.0);

  var color = _lerp(
    _backgroundCenter,
    _backgroundEdge,
    _smoothstep(0.05, 1.0, radial),
  );

  final glowDistance = _distance(px, py, 320, 250);
  final glow = (1 - _smoothstep(0, 640, glowDistance)) * 0.38;
  color = _lerp(color, _backgroundGlow, glow);

  final vignette = _smoothstep(0.68, 1.2, radial) * 0.22;
  color = _lerp(color, const _Color(10, 24, 20), vignette);

  return color.withAlpha(1);
}

double _ringMask(double px, double py) {
  final dx = px - _center;
  final dy = py - _center;
  final distance = math.sqrt(dx * dx + dy * dy);

  final band = 1 -
      _smoothstep(
        _ringHalfWidth - 1.6,
        _ringHalfWidth + 1.6,
        (distance - _ringRadius).abs(),
      );

  var delta = (math.atan2(dy, dx) - _arcStart) % (math.pi * 2);
  if (delta < 0) delta += math.pi * 2;

  final angular = delta <= _arcSpan ? 1.0 : 0.0;
  var mask = band * angular;

  final startX = _center + _ringRadius * math.cos(_arcStart);
  final startY = _center + _ringRadius * math.sin(_arcStart);
  final endAngle = _arcStart + _arcSpan;
  final endX = _center + _ringRadius * math.cos(endAngle);
  final endY = _center + _ringRadius * math.sin(endAngle);

  final startCap = 1 -
      _smoothstep(
        _ringHalfWidth - 1.6,
        _ringHalfWidth + 1.6,
        _distance(px, py, startX, startY),
      );
  final endCap = 1 -
      _smoothstep(
        _ringHalfWidth - 1.6,
        _ringHalfWidth + 1.6,
        _distance(px, py, endX, endY),
      );

  if (startCap > mask) mask = startCap;
  if (endCap > mask) mask = endCap;
  return mask;
}

_Color _ringColor(double px, double py, _Color accent) {
  final dx = px - _center;
  final dy = py - _center;
  var delta = (math.atan2(dy, dx) - _arcStart) % (math.pi * 2);
  if (delta < 0) delta += math.pi * 2;

  final t =
      delta > _arcSpan + math.pi ? 0.0 : (delta / _arcSpan).clamp(0.0, 1.0);
  return _lerp(_mint, accent, t);
}

double _checkMask(double px, double py) {
  final first = _distanceToSegment(px, py, 366, 528, 464, 626);
  final second = _distanceToSegment(px, py, 464, 626, 666, 414);
  final distance = math.min(first, second);

  return 1 -
      _smoothstep(
        _checkHalfWidth - 1.8,
        _checkHalfWidth + 1.8,
        distance,
      );
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final vx = bx - ax;
  final vy = by - ay;
  final lengthSquared = (vx * vx) + (vy * vy);
  final t = lengthSquared == 0
      ? 0.0
      : (((px - ax) * vx + (py - ay) * vy) / lengthSquared).clamp(0.0, 1.0);
  final closestX = ax + (vx * t);
  final closestY = ay + (vy * t);
  return _distance(px, py, closestX, closestY);
}

double _distance(double x1, double y1, double x2, double y2) {
  final dx = x1 - x2;
  final dy = y1 - y2;
  return math.sqrt((dx * dx) + (dy * dy));
}

double _smoothstep(double edge0, double edge1, double value) {
  if (edge0 == edge1) return value < edge0 ? 0 : 1;
  final t = ((value - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
  return t * t * (3 - (2 * t));
}

_Color _lerp(_Color first, _Color second, double t) {
  return _Color(
    first.r + ((second.r - first.r) * t),
    first.g + ((second.g - first.g) * t),
    first.b + ((second.b - first.b) * t),
    first.a + ((second.a - first.a) * t),
  );
}

_Color _over(_Color top, _Color bottom) {
  final alpha = top.a + (bottom.a * (1 - top.a));
  if (alpha <= 0) return const _Color(0, 0, 0, 0);

  return _Color(
    ((top.r * top.a) + (bottom.r * bottom.a * (1 - top.a))) / alpha,
    ((top.g * top.a) + (bottom.g * bottom.a * (1 - top.a))) / alpha,
    ((top.b * top.a) + (bottom.b * bottom.a * (1 - top.a))) / alpha,
    alpha,
  );
}

int _byte(double value) => value.round().clamp(0, 255);

int _stableHash(String value) {
  var hash = 2166136261;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}

class _Color {
  const _Color(this.r, this.g, this.b, [this.a = 1]);

  final double r;
  final double g;
  final double b;
  final double a;

  _Color withAlpha(double alpha) => _Color(r, g, b, alpha.clamp(0.0, 1.0));
}
