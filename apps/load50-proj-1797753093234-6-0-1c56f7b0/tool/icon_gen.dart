import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _logicalSize = 1024;
const int _supersample = 2;

class _Palette {
  const _Palette({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.mint,
    required this.mintSoft,
    required this.accent,
    required this.card,
    required this.ink,
  });

  final int primary;
  final int primaryLight;
  final int primaryDark;
  final int mint;
  final int mintSoft;
  final int accent;
  final int card;
  final int ink;
}

const List<_Palette> _palettes = [
  _Palette(
    primary: 0x006B5E,
    primaryLight: 0x0B7C6E,
    primaryDark: 0x004F45,
    mint: 0x8FD3C7,
    mintSoft: 0xC9E8E2,
    accent: 0xCC4B20,
    card: 0xF7FBF9,
    ink: 0x003D35,
  ),
  _Palette(
    primary: 0x3F51B5,
    primaryLight: 0x5668CC,
    primaryDark: 0x283593,
    mint: 0xAAB6F2,
    mintSoft: 0xD5DAF9,
    accent: 0xB85C00,
    card: 0xF8F9FF,
    ink: 0x1A237E,
  ),
  _Palette(
    primary: 0x2E6B3E,
    primaryLight: 0x3F8250,
    primaryDark: 0x1D4D2B,
    mint: 0x9CD5A9,
    mintSoft: 0xD1EBD7,
    accent: 0xB84B2E,
    card: 0xF8FCF8,
    ink: 0x123A1E,
  ),
];

int _hashSeed(String value) {
  var hash = 17;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _rgba(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xff,
    (hex >> 8) & 0xff,
    hex & 0xff,
    alpha,
  );
}

class _Painter {
  _Painter(this.image);

  final img.Image image;

  int s(num value) => (value * _supersample).round();

  void fill(img.Color color) {
    img.fill(image, color: color);
  }

  void circle(num cx, num cy, num radius, img.Color color) {
    img.fillCircle(
      image,
      x: s(cx),
      y: s(cy),
      radius: (radius * _supersample).round(),
      color: color,
      antialias: true,
    );
  }

  void roundedRect(
    num x1,
    num y1,
    num x2,
    num y2,
    num radius,
    img.Color color,
  ) {
    img.fillRect(
      image,
      x1: s(x1),
      y1: s(y1),
      x2: s(x2),
      y2: s(y2),
      radius: radius * _supersample,
      color: color,
    );
  }

  void line(num x1, num y1, num x2, num y2, img.Color color, num thickness) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final distance = math.sqrt(dx * dx + dy * dy);
    final radius = thickness / 2;
    final steps = math.max(1, (distance / (thickness * 0.16)).ceil());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      circle(x1 + dx * t, y1 + dy * t, radius, color);
    }
  }

  void check(num cx, num cy, num size, img.Color color, num thickness) {
    final a = (cx - size * 0.42, cy + size * 0.02);
    final b = (cx - size * 0.10, cy + size * 0.33);
    final c = (cx + size * 0.46, cy - size * 0.32);
    line(a.$1, a.$2, b.$1, b.$2, color, thickness);
    line(b.$1, b.$2, c.$1, c.$2, color, thickness);
  }
}

img.Image _downsample(img.Image source, int factor) {
  final width = source.width ~/ factor;
  final height = source.height ~/ factor;
  final output = img.Image(width: width, height: height, numChannels: 4);
  final samples = factor * factor;

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      num alphaSum = 0;
      num redSum = 0;
      num greenSum = 0;
      num blueSum = 0;
      for (var dy = 0; dy < factor; dy++) {
        for (var dx = 0; dx < factor; dx++) {
          final pixel = source.getPixel(x * factor + dx, y * factor + dy);
          final alpha = pixel.a.toDouble();
          alphaSum += alpha;
          redSum += pixel.r * alpha;
          greenSum += pixel.g * alpha;
          blueSum += pixel.b * alpha;
        }
      }
      if (alphaSum == 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          (redSum / alphaSum).round(),
          (greenSum / alphaSum).round(),
          (blueSum / alphaSum).round(),
          (alphaSum / samples).round(),
        );
      }
    }
  }
  return output;
}

void _drawBackground(_Painter painter, _Palette palette, int seed) {
  painter.fill(_rgba(palette.primary));
  painter.circle(900, 110, 390, _rgba(palette.primaryLight));
  painter.circle(50, 1000, 380, _rgba(palette.primaryDark));
  painter.circle(850, 930, 190, _rgba(palette.primaryLight, 150));
  painter.circle(118, 120, 220, _rgba(palette.primaryDark, 110));

  final dotX = 146 + (seed % 9) - 4;
  final dotY = 196 + ((seed >> 4) % 9) - 4;
  painter.circle(dotX, dotY, 30, _rgba(palette.accent));
  painter.circle(908, 880, 18, _rgba(palette.mint));
  painter.circle(86, 842, 12, _rgba(palette.mintSoft, 210));
}

void _drawSymbol(
  _Painter painter,
  _Palette palette, {
  required double scale,
  required bool transparentCanvas,
}) {
  num mx(num x) => 520 + (x - 520) * scale;
  num my(num y) => 520 + (y - 520) * scale;
  num ms(num value) => value * scale;

  final card = _rgba(palette.card);
  final primary = _rgba(palette.primary);
  final mint = _rgba(palette.mint);
  final mintSoft = _rgba(palette.mintSoft);
  final accent = _rgba(palette.accent);
  final white = _rgba(0xFFFFFF);

  final shadow = transparentCanvas
      ? _rgba(palette.ink, 74)
      : _rgba(palette.ink, 96);
  painter.roundedRect(mx(237), my(244), mx(717), my(834), ms(118), shadow);

  painter.roundedRect(mx(220), my(222), mx(700), my(812), ms(118), card);

  const rowCenters = [350, 500, 650];
  for (var index = 0; index < rowCenters.length; index++) {
    final y = rowCenters[index];
    final checked = index < 2;
    if (checked) {
      painter.circle(mx(332), my(y), ms(42), primary);
      painter.check(mx(334), my(y), ms(42), white, ms(13));
      painter.roundedRect(
        mx(410),
        my(y - 18),
        mx(636 - index * 10),
        my(y + 18),
        ms(18),
        mint,
      );
    } else {
      painter.circle(mx(332), my(y), ms(46), primary);
      painter.circle(mx(332), my(y), ms(32), card);
      painter.roundedRect(
        mx(410),
        my(y - 18),
        mx(560),
        my(y + 18),
        ms(18),
        mintSoft,
      );
    }
  }

  painter.roundedRect(mx(386), my(190), mx(534), my(254), ms(32), accent);
  painter.roundedRect(
    mx(418),
    my(209),
    mx(502),
    my(220),
    ms(5.5),
    _rgba(0xFFFFFF, 120),
  );

  painter.circle(mx(720), my(714), ms(118), shadow);
  painter.circle(mx(712), my(704), ms(116), card);
  painter.circle(mx(712), my(704), ms(102), accent);
  painter.check(mx(714), my(704), ms(102), white, ms(26));
}

img.Image _renderOpaque(_Palette palette, int seed) {
  final canvas = img.Image(
    width: _logicalSize * _supersample,
    height: _logicalSize * _supersample,
    numChannels: 4,
  );
  final painter = _Painter(canvas);
  _drawBackground(painter, palette, seed);
  _drawSymbol(painter, palette, scale: 1.08, transparentCanvas: false);
  return _downsample(canvas, _supersample);
}

img.Image _renderForeground(_Palette palette, int seed) {
  final canvas = img.Image(
    width: _logicalSize * _supersample,
    height: _logicalSize * _supersample,
    numChannels: 4,
  );
  final painter = _Painter(canvas);
  _drawSymbol(painter, palette, scale: 1.0, transparentCanvas: true);
  return _downsample(canvas, _supersample);
}

_Palette _pickPalette(String style, int seed) {
  final normalized = style.toLowerCase();
  if (normalized.contains('modern') ||
      normalized.contains('material') ||
      normalized.contains('expressive')) {
    return _palettes.first;
  }
  return _palettes[seed % _palettes.length];
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _hashSeed('$name|$style');
  final palette = _pickPalette(style, seed);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final opaque = _renderOpaque(palette, seed);
  final foreground = _renderForeground(palette, seed);

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $name ($style) icons in ${directory.path} '
    '[${opaque.width}x${opaque.height}]',
  );
}
