import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const double _twoPi = math.pi * 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 31-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int hash = _stableHash('$name|${style.toLowerCase()}');
  final _Palette palette = _paletteFor(hash);

  final Directory outDir = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image full = _paintIcon(
    palette: palette,
    hash: hash,
    foreground: false,
  );
  final img.Image foreground = _paintIcon(
    palette: palette,
    hash: hash,
    foreground: true,
  );

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${outDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

abstract final class _Metrics {
  static const int size = 1024;
  static const double center = size / 2;
  static const double ringRadius = 270;
  static const double ringStroke = 58;
  static const double tickInner = 344;
  static const double tickOuter = 378;
  static const double tickStroke = 9;
}

class _Ink {
  const _Ink(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

class _Palette {
  const _Palette(this.top, this.bottom, this.accent);

  final _Ink top;
  final _Ink bottom;
  final _Ink accent;
}

const _Ink _cream = _Ink(255, 248, 232);

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    _Ink(4, 44, 42),
    _Ink(0, 108, 81),
    _Ink(255, 209, 102),
  ),
  _Palette(
    _Ink(8, 38, 58),
    _Ink(0, 95, 112),
    _Ink(183, 242, 107),
  ),
  _Palette(
    _Ink(18, 42, 32),
    _Ink(0, 104, 65),
    _Ink(255, 184, 120),
  ),
  _Palette(
    _Ink(24, 38, 50),
    _Ink(0, 92, 76),
    _Ink(154, 231, 198),
  ),
];

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

_Palette _paletteFor(int hash) => _palettes[hash % _palettes.length];

double _unit(int hash, int shift) => ((hash >> shift) & 0xFF) / 255.0;

img.Image _paintIcon({
  required _Palette palette,
  required int hash,
  required bool foreground,
}) {
  final _Painter painter = _Painter(_Metrics.size);
  painter.clear();

  if (!foreground) {
    painter.gradient(palette.top, palette.bottom);

    final double angle = _unit(hash, 8) * _twoPi;
    final double distance = 150 + _unit(hash, 16) * 110;
    painter.glow(
      _Metrics.center + math.cos(angle) * distance,
      _Metrics.center + math.sin(angle) * distance,
      _Metrics.size * 0.52,
      palette.accent,
      0.24,
    );

    final double secondAngle = angle + 2.5 + _unit(hash, 24) * 0.7;
    painter.glow(
      _Metrics.center + math.cos(secondAngle) * 360,
      _Metrics.center + math.sin(secondAngle) * 360,
      _Metrics.size * 0.4,
      palette.top,
      0.42,
    );

    painter.fillCircle(
      _Metrics.size * 1.02,
      _Metrics.size * 0.08,
      _Metrics.size * 0.3,
      palette.accent,
      0.08,
    );
  }

  final double scale = foreground ? 0.82 : 1.0;
  final double c = _Metrics.center;
  final double tickOpacity = foreground ? 0.42 : 0.56;

  for (int index = 0; index < 31; index += 1) {
    final double angle = -math.pi / 2 + index * _twoPi / 31;
    final double inner = _Metrics.tickInner * scale;
    final double outer = _Metrics.tickOuter * scale;
    painter.capsule(
      c + math.cos(angle) * inner,
      c + math.sin(angle) * inner,
      c + math.cos(angle) * outer,
      c + math.sin(angle) * outer,
      _Metrics.tickStroke * 0.5 * scale,
      _cream,
      tickOpacity,
    );
  }

  final double ringRadius = _Metrics.ringRadius * scale;
  final double ringStroke = _Metrics.ringStroke * scale;

  painter.ring(
    c,
    c,
    ringRadius,
    ringStroke,
    _cream,
    foreground ? 0.3 : 0.22,
  );
  painter.arc(
    c,
    c,
    ringRadius,
    ringStroke,
    -math.pi / 2,
    _twoPi * 0.72,
    palette.accent,
  );

  final double checkRadius = 30 * scale;
  painter.capsule(
    c - 114 * scale,
    c + 2 * scale,
    c - 28 * scale,
    c + 86 * scale,
    checkRadius,
    _cream,
  );
  painter.capsule(
    c - 28 * scale,
    c + 86 * scale,
    c + 130 * scale,
    c - 98 * scale,
    checkRadius,
    _cream,
  );

  return painter.image;
}

class _Painter {
  _Painter(this.size)
      : image = img.Image(width: size, height: size, numChannels: 4);

  final int size;
  final img.Image image;

  void clear() {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  void _blend(int x, int y, _Ink ink, double coverage) {
    final double sourceAlpha = _clamp01(coverage);
    if (sourceAlpha <= 0.001) {
      return;
    }
    final img.Pixel pixel = image.getPixel(x, y);
    final double destAlpha = pixel.a / 255.0;
    final double outAlpha = sourceAlpha + destAlpha * (1 - sourceAlpha);
    if (outAlpha <= 0) {
      return;
    }

    final double r = (ink.r / 255.0 * sourceAlpha +
            pixel.r / 255.0 * destAlpha * (1 - sourceAlpha)) /
        outAlpha;
    final double g = (ink.g / 255.0 * sourceAlpha +
            pixel.g / 255.0 * destAlpha * (1 - sourceAlpha)) /
        outAlpha;
    final double b = (ink.b / 255.0 * sourceAlpha +
            pixel.b / 255.0 * destAlpha * (1 - sourceAlpha)) /
        outAlpha;

    image.setPixelRgba(
      x,
      y,
      (r * 255).round().clamp(0, 255),
      (g * 255).round().clamp(0, 255),
      (b * 255).round().clamp(0, 255),
      (outAlpha * 255).round().clamp(0, 255),
    );
  }

  void gradient(_Ink top, _Ink bottom) {
    for (int y = 0; y < size; y += 1) {
      final double t = y / (size - 1);
      final int r = (top.r + (bottom.r - top.r) * t).round();
      final int g = (top.g + (bottom.g - top.g) * t).round();
      final int b = (top.b + (bottom.b - top.b) * t).round();
      for (int x = 0; x < size; x += 1) {
        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }
  }

  void glow(
    double cx,
    double cy,
    double radius,
    _Ink ink,
    double opacity,
  ) {
    final int x1 = math.max(0, (cx - radius).floor());
    final int x2 = math.min(size - 1, (cx + radius).ceil());
    final int y1 = math.max(0, (cy - radius).floor());
    final int y2 = math.min(size - 1, (cy + radius).ceil());
    final double radiusSquared = radius * radius;

    for (int y = y1; y <= y2; y += 1) {
      final double dy = y - cy;
      for (int x = x1; x <= x2; x += 1) {
        final double dx = x - cx;
        final double d2 = dx * dx + dy * dy;
        if (d2 >= radiusSquared) {
          continue;
        }
        final double falloff = 1 - d2 / radiusSquared;
        _blend(x, y, ink, falloff * falloff * opacity);
      }
    }
  }

  void fillCircle(
    double cx,
    double cy,
    double radius,
    _Ink ink,
    double opacity,
  ) {
    final int x1 = math.max(0, (cx - radius - 1).floor());
    final int x2 = math.min(size - 1, (cx + radius + 1).ceil());
    final int y1 = math.max(0, (cy - radius - 1).floor());
    final int y2 = math.min(size - 1, (cy + radius + 1).ceil());

    for (int y = y1; y <= y2; y += 1) {
      for (int x = x1; x <= x2; x += 1) {
        final double d = math.sqrt(
          (x - cx) * (x - cx) + (y - cy) * (y - cy),
        );
        final double coverage = _coverage(radius - d) * opacity;
        if (coverage > 0) {
          _blend(x, y, ink, coverage);
        }
      }
    }
  }

  void ring(
    double cx,
    double cy,
    double radius,
    double thickness,
    _Ink ink,
    double opacity,
  ) {
    final double half = thickness / 2;
    final double bound = radius + half + 1.5;
    final int x1 = math.max(0, (cx - bound).floor());
    final int x2 = math.min(size - 1, (cx + bound).ceil());
    final int y1 = math.max(0, (cy - bound).floor());
    final int y2 = math.min(size - 1, (cy + bound).ceil());

    for (int y = y1; y <= y2; y += 1) {
      for (int x = x1; x <= x2; x += 1) {
        final double d = math.sqrt(
          (x - cx) * (x - cx) + (y - cy) * (y - cy),
        );
        final double sd = (d - radius).abs() - half;
        final double coverage = _coverage(-sd) * opacity;
        if (coverage > 0) {
          _blend(x, y, ink, coverage);
        }
      }
    }
  }

  void arc(
    double cx,
    double cy,
    double radius,
    double thickness,
    double start,
    double sweep,
    _Ink ink,
  ) {
    final double half = thickness / 2;
    final double bound = radius + half + 1.5;
    final int x1 = math.max(0, (cx - bound).floor());
    final int x2 = math.min(size - 1, (cx + bound).ceil());
    final int y1 = math.max(0, (cy - bound).floor());
    final int y2 = math.min(size - 1, (cy + bound).ceil());

    final double startX = cx + math.cos(start) * radius;
    final double startY = cy + math.sin(start) * radius;
    final double endX = cx + math.cos(start + sweep) * radius;
    final double endY = cy + math.sin(start + sweep) * radius;

    for (int y = y1; y <= y2; y += 1) {
      for (int x = x1; x <= x2; x += 1) {
        final double dx = x - cx;
        final double dy = y - cy;
        final double d = math.sqrt(dx * dx + dy * dy);

        double delta = (math.atan2(dy, dx) - start) % _twoPi;
        if (delta < 0) {
          delta += _twoPi;
        }

        final double sd;
        if (delta <= sweep) {
          sd = (d - radius).abs() - half;
        } else {
          final double d1 = math.sqrt(
            (x - startX) * (x - startX) + (y - startY) * (y - startY),
          );
          final double d2 = math.sqrt(
            (x - endX) * (x - endX) + (y - endY) * (y - endY),
          );
          sd = math.min(d1, d2) - half;
        }

        final double coverage = _coverage(-sd);
        if (coverage > 0) {
          _blend(x, y, ink, coverage);
        }
      }
    }
  }

  void capsule(
    double ax,
    double ay,
    double bx,
    double by,
    double radius,
    _Ink ink, [
    double opacity = 1,
  ]) {
    final int x1 = math.max(0, (math.min(ax, bx) - radius - 1).floor());
    final int x2 = math.min(
      size - 1,
      (math.max(ax, bx) + radius + 1).ceil(),
    );
    final int y1 = math.max(0, (math.min(ay, by) - radius - 1).floor());
    final int y2 = math.min(
      size - 1,
      (math.max(ay, by) + radius + 1).ceil(),
    );

    final double bax = bx - ax;
    final double bay = by - ay;
    final double lengthSquared = bax * bax + bay * bay;

    for (int y = y1; y <= y2; y += 1) {
      for (int x = x1; x <= x2; x += 1) {
        final double pax = x - ax;
        final double pay = y - ay;
        double t =
            lengthSquared == 0 ? 0 : (pax * bax + pay * bay) / lengthSquared;
        t = t.clamp(0.0, 1.0);
        final double dx = pax - bax * t;
        final double dy = pay - bay * t;
        final double sd = math.sqrt(dx * dx + dy * dy) - radius;
        final double coverage = _coverage(-sd) * opacity;
        if (coverage > 0) {
          _blend(x, y, ink, coverage);
        }
      }
    }
  }
}

double _coverage(double signedDistanceInside) {
  return _clamp01(signedDistanceInside + 0.5);
}

double _clamp01(double value) {
  if (value < 0) {
    return 0;
  }
  if (value > 1) {
    return 1;
  }
  return value;
}
