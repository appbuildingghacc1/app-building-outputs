import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Deterministic launcher icon generator for Load 32-0.
///
/// Usage: dart run tool/icon_gen.dart "<display name>" "<design style>"
///
/// The mark is a bold checklist card on a tonal indigo gradient: one item
/// already checked, one still open, one waiting. It mirrors the daily
/// checklist in the app and the Material 3 Expressive look (large rounded
/// shapes, a single clear primary, generous contrast).
const int _outputSize = 1024;
const int _supersample = 2;
const int _canvas = _outputSize * _supersample;

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.glow,
    required this.deep,
    required this.primary,
    required this.ink,
    required this.soft,
    required this.track,
  });

  final int top;
  final int bottom;
  final int glow;
  final int deep;
  final int primary;
  final int ink;
  final int soft;
  final int track;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: 0x7767F8,
    bottom: 0x3929B8,
    glow: 0xFFFFFF,
    deep: 0x120A58,
    primary: 0x4A3AD6,
    ink: 0x241B60,
    soft: 0x8E85E8,
    track: 0xC9C3F7,
  ),
  _Palette(
    top: 0x9763F5,
    bottom: 0x4726AA,
    glow: 0xFFFFFF,
    deep: 0x180A50,
    primary: 0x5A34C9,
    ink: 0x2B1A55,
    soft: 0x9C88EA,
    track: 0xD6CBF7,
  ),
  _Palette(
    top: 0x2FB6CE,
    bottom: 0x1C4C9E,
    glow: 0xFFFFFF,
    deep: 0x0B2148,
    primary: 0x1F5FBF,
    ink: 0x122A50,
    soft: 0x74A6E6,
    track: 0xBBD6F7,
  ),
  _Palette(
    top: 0xEE6C93,
    bottom: 0x6D2A86,
    glow: 0xFFFFFF,
    deep: 0x320B45,
    primary: 0x9A2F8B,
    ink: 0x3B1244,
    soft: 0xB77FCF,
    track: 0xE9CBEF,
  ),
];

img.Color _rgba(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

int _px(num value) => (value * _supersample).round();

int _lerp(num a, num b, double t) => (a + (b - a) * t).round();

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

void _paintBackground(img.Image image, _Palette palette) {
  final top = _rgba(palette.top);
  final bottom = _rgba(palette.bottom);
  for (var y = 0; y < _canvas; y++) {
    final t = y / (_canvas - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvas - 1,
      y2: y,
      color: img.ColorRgba8(
        _lerp(top.r, bottom.r, t),
        _lerp(top.g, bottom.g, t),
        _lerp(top.b, bottom.b, t),
        255,
      ),
    );
  }

  img.fillCircle(
    image,
    x: _px(880),
    y: _px(110),
    radius: _px(420),
    color: _rgba(palette.glow, 28),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _px(120),
    y: _px(960),
    radius: _px(470),
    color: _rgba(palette.deep, 72),
    antialias: true,
  );
}

void _drawCheck(
  img.Image image,
  double originX,
  double originY,
  double boxSize,
  img.Color color,
  double thickness,
) {
  final (double, double) a = (
    originX + boxSize * 0.24,
    originY + boxSize * 0.53,
  );
  final (double, double) b = (
    originX + boxSize * 0.43,
    originY + boxSize * 0.71,
  );
  final (double, double) c = (
    originX + boxSize * 0.77,
    originY + boxSize * 0.33,
  );
  final double radius = thickness / 2;

  void stamp(double x, double y) {
    img.fillCircle(
      image,
      x: _px(x),
      y: _px(y),
      radius: _px(radius),
      color: color,
      antialias: true,
    );
  }

  // Stamp overlapping discs along both segments so the stroke gets clean
  // round caps and a smooth join at the elbow.
  void stroke((double, double) from, (double, double) to) {
    final double dx = to.$1 - from.$1;
    final double dy = to.$2 - from.$2;
    final double length = math.sqrt(dx * dx + dy * dy);
    final int steps = (length / (radius * 0.3)).ceil();
    for (var i = 0; i <= steps; i++) {
      final double t = i / steps;
      stamp(from.$1 + dx * t, from.$2 + dy * t);
    }
  }

  stroke(a, b);
  stroke(b, c);
}

void _paintChecklist(img.Image image, _Palette palette,
    {required bool opaque}) {
  // The whole card stays inside the central 66% safe zone, even under a
  // circular adaptive-icon mask.
  const double cardLeft = 262;
  const double cardTop = 212;
  const double cardRight = 762;
  const double cardBottom = 812;
  const double cardRadius = 140;
  const double cardPadding = 58;

  if (opaque) {
    _fillRoundedRect(
      image,
      cardLeft + 10,
      cardTop + 44,
      cardRight + 10,
      cardBottom + 52,
      cardRadius + 8,
      _rgba(palette.deep, 42),
    );
    _fillRoundedRect(
      image,
      cardLeft + 4,
      cardTop + 24,
      cardRight + 4,
      cardBottom + 28,
      cardRadius,
      _rgba(palette.deep, 78),
    );
  }

  _fillRoundedRect(
    image,
    cardLeft,
    cardTop,
    cardRight,
    cardBottom,
    cardRadius,
    img.ColorRgba8(255, 255, 255, 255),
  );

  const double boxSize = 118;
  const double boxLeft = cardLeft + cardPadding;
  const double boxRadius = 39;
  const double barLeft = boxLeft + boxSize + 30;
  const double barRight = cardRight - cardPadding;
  const double barHeight = 70;
  const double rowTop = 283;
  const double rowPitch = 170;
  const double barTopOffset = (boxSize - barHeight) / 2;

  final ink = _rgba(palette.ink);
  final primary = _rgba(palette.primary);
  final soft = _rgba(palette.soft);
  final track = _rgba(palette.track);
  final white = img.ColorRgba8(255, 255, 255, 255);

  // Row 1: done. Filled checkbox with a white check mark and a full-width bar.
  _fillRoundedRect(image, boxLeft, rowTop, boxLeft + boxSize, rowTop + boxSize,
      boxRadius, primary);
  _drawCheck(image, boxLeft, rowTop, boxSize, white, 15);
  _fillRoundedRect(
    image,
    barLeft,
    rowTop + barTopOffset,
    barRight,
    rowTop + barTopOffset + barHeight,
    barHeight / 2,
    ink,
  );

  // Row 2: still open. Outlined checkbox with a slightly shorter bar.
  final double row2 = rowTop + rowPitch;
  _fillRoundedRect(
      image, boxLeft, row2, boxLeft + boxSize, row2 + boxSize, boxRadius, ink);
  _fillRoundedRect(
    image,
    boxLeft + 16,
    row2 + 16,
    boxLeft + boxSize - 16,
    row2 + boxSize - 16,
    boxRadius - 16,
    white,
  );
  _fillRoundedRect(
    image,
    barLeft,
    row2 + barTopOffset,
    barRight - 26,
    row2 + barTopOffset + barHeight,
    barHeight / 2,
    ink,
  );

  // Row 3: waiting. Soft outlined checkbox and a short tinted bar.
  final double row3 = rowTop + rowPitch * 2;
  _fillRoundedRect(
      image, boxLeft, row3, boxLeft + boxSize, row3 + boxSize, boxRadius, soft);
  _fillRoundedRect(
    image,
    boxLeft + 16,
    row3 + 16,
    boxLeft + boxSize - 16,
    row3 + boxSize - 16,
    boxRadius - 16,
    white,
  );
  _fillRoundedRect(
    image,
    barLeft,
    row3 + barTopOffset,
    barRight - 66,
    row3 + barTopOffset + barHeight,
    barHeight / 2,
    track,
  );
}

img.Image _render(_Palette palette, {required bool opaque}) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(
    image,
    color: opaque
        ? img.ColorRgba8(0, 0, 0, 255)
        : img.ColorRgba8(255, 255, 255, 0),
  );
  if (opaque) {
    _paintBackground(image, palette);
  }
  _paintChecklist(image, palette, opaque: opaque);
  return img.copyResize(
    image,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

int _hash(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

_Palette _paletteFor(String name, String style) {
  final normalized = style.toLowerCase();
  final modern = normalized.isEmpty ||
      normalized.contains('modern') ||
      normalized.contains('material') ||
      normalized.contains('m3') ||
      normalized.contains('expressive');
  if (modern) {
    final family = _hash(name) % 2;
    return _palettes[family];
  }
  return _palettes[_hash('$name|$style') % _palettes.length];
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 32-0';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final palette = _paletteFor(name, style);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _render(palette, opaque: true);
  final foreground = _render(palette, opaque: false);

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated launcher icons for "$name" ($style) in ${directory.path}',
  );
}
