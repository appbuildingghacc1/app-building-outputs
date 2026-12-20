import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.warmGlow,
    required this.primary,
    required this.ink,
    required this.card,
    required this.cardEdge,
    required this.track,
    required this.pendingFill,
    required this.pending,
    required this.pendingLine,
    required this.check,
  });

  final int bgTop;
  final int bgBottom;
  final int glow;
  final int warmGlow;
  final int primary;
  final int ink;
  final int card;
  final int cardEdge;
  final int track;
  final int pendingFill;
  final int pending;
  final int pendingLine;
  final int check;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0xFF3F7F6A,
    bgBottom: 0xFF133A30,
    glow: 0xFFB9F2D6,
    warmGlow: 0xFFF1E7B8,
    primary: 0xFF267A4E,
    ink: 0xFF214B3B,
    card: 0xFFF4FBF6,
    cardEdge: 0xFFDDEFE4,
    track: 0xFFD8EEE1,
    pendingFill: 0xFFEDF6F0,
    pending: 0xFF9DBFAF,
    pendingLine: 0xFFB7D2C3,
    check: 0xFFFFFFFF,
  ),
  _Palette(
    bgTop: 0xFF377C78,
    bgBottom: 0xFF103A3B,
    glow: 0xFFB4F0E8,
    warmGlow: 0xFFE9F0C6,
    primary: 0xFF1F7A6C,
    ink: 0xFF1D4A47,
    card: 0xFFF2FBF9,
    cardEdge: 0xFFD8EFEA,
    track: 0xFFD4EDE9,
    pendingFill: 0xFFEBF6F4,
    pending: 0xFF96BDB6,
    pendingLine: 0xFFB1D4CE,
    check: 0xFFFFFFFF,
  ),
  _Palette(
    bgTop: 0xFF518056,
    bgBottom: 0xFF1B3C25,
    glow: 0xFFD0F0BD,
    warmGlow: 0xFFEFF2C0,
    primary: 0xFF3B7D3F,
    ink: 0xFF244A2A,
    card: 0xFFF7FBF2,
    cardEdge: 0xFFE2EFD9,
    track: 0xFFDCEDD3,
    pendingFill: 0xFFEEF5E8,
    pending: 0xFFA6C09B,
    pendingLine: 0xFFBDD5B3,
    check: 0xFFFFFFFF,
  ),
];

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  factory _Rgb.fromHex(int hex) =>
      _Rgb((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF);

  final int r;
  final int g;
  final int b;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];
  final double progress = 0.62 + ((seed >> 3) % 12) / 100.0;

  final img.Image icon = _render(palette, progress, opaque: true);
  final img.Image foreground = _render(palette, progress, opaque: false);

  final Directory dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in ${dir.path}',
  );
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.Image _render(_Palette palette, double progress, {required bool opaque}) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  if (opaque) {
    _paintBackground(image, palette);
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }
  _paintChecklist(
    image,
    palette,
    progress: progress,
    withShadow: opaque,
  );
  return image;
}

void _paintBackground(img.Image image, _Palette palette) {
  final _Rgb top = _Rgb.fromHex(palette.bgTop);
  final _Rgb bottom = _Rgb.fromHex(palette.bgBottom);
  final _Rgb glow = _Rgb.fromHex(palette.glow);
  final _Rgb warm = _Rgb.fromHex(palette.warmGlow);

  for (int y = 0; y < _size; y++) {
    final double ty = y / (_size - 1);
    for (int x = 0; x < _size; x++) {
      final double tx = x / (_size - 1);
      final double t = (0.35 * tx + 0.65 * ty).clamp(0.0, 1.0);

      double r = _lerp(top.r, bottom.r, t);
      double g = _lerp(top.g, bottom.g, t);
      double b = _lerp(top.b, bottom.b, t);

      final double d1x = (x - 280) / 720;
      final double d1y = (y - 200) / 720;
      final double glowStrength = _softGlow(d1x * d1x + d1y * d1y) * 0.30;
      r = r + (glow.r - r) * glowStrength;
      g = g + (glow.g - g) * glowStrength;
      b = b + (glow.b - b) * glowStrength;

      final double d2x = (x - 850) / 560;
      final double d2y = (y - 880) / 560;
      final double warmStrength = _softGlow(d2x * d2x + d2y * d2y) * 0.12;
      r = r + (warm.r - r) * warmStrength;
      g = g + (warm.g - g) * warmStrength;
      b = b + (warm.b - b) * warmStrength;

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }
}

double _lerp(int a, int b, double t) => a + (b - a) * t;

double _softGlow(double distanceSquared) {
  if (distanceSquared >= 1) {
    return 0;
  }
  final double falloff = 1 - math.sqrt(distanceSquared);
  return falloff * falloff;
}

img.ColorRgba8 _rgba(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

// Geometry follows Material Symbols "checklist": a rounded surface with
// progress track, circular checks and rounded task lines.
void _paintChecklist(
  img.Image image,
  _Palette palette, {
  required double progress,
  required bool withShadow,
}) {
  const int left = 258;
  const int top = 188;
  const int right = 766;
  const int bottom = 836;
  const int corner = 88;

  final img.ColorRgba8 primary = _rgba(palette.primary);
  final img.ColorRgba8 ink = _rgba(palette.ink);
  final img.ColorRgba8 cardColor = _rgba(palette.card);

  if (withShadow) {
    img.fillRect(
      image,
      x1: left + 4,
      y1: top + 28,
      x2: right + 4,
      y2: bottom + 28,
      radius: corner,
      color: img.ColorRgba8(4, 30, 22, 48),
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: corner,
    color: cardColor,
  );
  img.drawRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: corner,
    thickness: 4,
    color: _rgba(palette.cardEdge),
  );

  // Progress bar.
  const int barLeft = 342;
  const int barRight = 682;
  const int barTop = 280;
  const int barBottom = 314;
  img.fillRect(
    image,
    x1: barLeft,
    y1: barTop,
    x2: barRight,
    y2: barBottom,
    radius: 17,
    color: _rgba(palette.track),
  );
  final int fillRight = (barLeft + (barRight - barLeft) * progress).round();
  img.fillRect(
    image,
    x1: barLeft,
    y1: barTop,
    x2: fillRight,
    y2: barBottom,
    radius: 17,
    color: primary,
  );
  img.fillCircle(
    image,
    x: fillRight - 17,
    y: (barTop + barBottom) ~/ 2,
    radius: 12,
    color: cardColor,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: fillRight - 17,
    y: (barTop + barBottom) ~/ 2,
    radius: 5,
    color: primary,
    antialias: true,
  );

  const List<int> rowCenters = <int>[432, 556, 680];
  for (int row = 0; row < rowCenters.length; row++) {
    final int cy = rowCenters[row];
    final bool done = row < 2;
    if (done) {
      img.fillCircle(
        image,
        x: 404,
        y: cy,
        radius: 46,
        color: primary,
        antialias: true,
      );
      _roundedLine(
        image,
        383,
        cy + 2,
        397,
        cy + 16,
        20,
        _rgba(palette.check),
      );
      _roundedLine(
        image,
        397,
        cy + 16,
        426,
        cy - 15,
        20,
        _rgba(palette.check),
      );
      _roundedLine(image, 486, cy, 682, cy, 34, ink);
    } else {
      img.fillCircle(
        image,
        x: 404,
        y: cy,
        radius: 46,
        color: _rgba(palette.pending),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 404,
        y: cy,
        radius: 32,
        color: _rgba(palette.pendingFill),
        antialias: true,
      );
      _roundedLine(
        image,
        486,
        cy,
        630,
        cy,
        34,
        _rgba(palette.pendingLine),
      );
    }
  }
}

void _roundedLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  // Stamp anti-aliased discs along the segment so thick strokes keep clean,
  // rounded caps at every size.
  final int radius = (thickness / 2).round();
  final int dx = x2 - x1;
  final int dy = y2 - y1;
  final double distance = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, (distance / math.max(1, radius * 0.4)).ceil());
  for (int step = 0; step <= steps; step++) {
    final double t = step / steps;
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
