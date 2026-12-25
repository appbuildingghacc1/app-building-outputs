import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _iconSize = 1024;
const int _supersample = 2;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}

int _lerpChannel(int a, int b, double t) =>
    (a + (b - a) * t).round().clamp(0, 255);

img.ColorRgba8 _rgba(int rgb, [int alpha = 255]) => img.ColorRgba8(
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
      alpha,
    );

img.Image _buildBackground() {
  const top = _Rgb(0x37, 0x30, 0xA3);
  const bottom = _Rgb(0x0F, 0x76, 0x6E);
  const amberGlow = _Rgb(0xFB, 0xBF, 0x24);
  const tealGlow = _Rgb(0x99, 0xF6, 0xE4);

  final image = img.Image(width: _iconSize, height: _iconSize, numChannels: 4);
  for (var y = 0; y < _iconSize; y++) {
    final ty = y / (_iconSize - 1);
    for (var x = 0; x < _iconSize; x++) {
      final tx = x / (_iconSize - 1);
      final t = (tx * 0.38 + ty * 0.62).clamp(0.0, 1.0);
      var r = _lerpChannel(top.r, bottom.r, t);
      var g = _lerpChannel(top.g, bottom.g, t);
      var b = _lerpChannel(top.b, bottom.b, t);

      final dx1 = tx - 0.84;
      final dy1 = ty - 0.11;
      final d1 = math.sqrt(dx1 * dx1 + dy1 * dy1);
      final glow1 = (1 - d1 / 0.62).clamp(0.0, 1.0);
      final a1 = glow1 * glow1 * 0.24;
      r = _lerpChannel(r, amberGlow.r, a1);
      g = _lerpChannel(g, amberGlow.g, a1);
      b = _lerpChannel(b, amberGlow.b, a1);

      final dx2 = tx - 0.10;
      final dy2 = ty - 0.93;
      final d2 = math.sqrt(dx2 * dx2 + dy2 * dy2);
      final glow2 = (1 - d2 / 0.56).clamp(0.0, 1.0);
      final a2 = glow2 * glow2 * 0.20;
      r = _lerpChannel(r, tealGlow.r, a2);
      g = _lerpChannel(g, tealGlow.g, a2);
      b = _lerpChannel(b, tealGlow.b, a2);

      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  img.fillCircle(
    image,
    x: 894,
    y: 116,
    radius: 214,
    color: _rgba(0xFFFFFF, 18),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 82,
    y: 934,
    radius: 182,
    color: _rgba(0xFFFFFF, 14),
    antialias: true,
  );
  return image;
}

class _SymbolPainter {
  _SymbolPainter(this.image, this.scale);

  final img.Image image;
  final int scale;

  int _p(num value) => (value * scale).round();

  void roundedRect(
    num x1,
    num y1,
    num x2,
    num y2,
    num radius,
    int rgb, [
    int alpha = 255,
  ]) {
    img.fillRect(
      image,
      x1: _p(x1),
      y1: _p(y1),
      x2: _p(x2),
      y2: _p(y2),
      radius: _p(radius),
      color: _rgba(rgb, alpha),
    );
  }

  void circle(num cx, num cy, num radius, int rgb, [int alpha = 255]) {
    img.fillCircle(
      image,
      x: _p(cx),
      y: _p(cy),
      radius: _p(radius),
      color: _rgba(rgb, alpha),
      antialias: true,
    );
  }

  void sparkle(num cx, num cy, num outer, num inner, int rgb) {
    final vertices = <img.Point>[];
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final radius = i.isEven ? outer : inner;
      vertices.add(
        img.Point(
          _p(cx + math.cos(angle) * radius),
          _p(cy + math.sin(angle) * radius),
        ),
      );
    }
    img.fillPolygon(
      image,
      vertices: vertices,
      color: _rgba(rgb),
    );
  }
}

img.Image _buildSymbol() {
  final high = img.Image(
    width: _iconSize * _supersample,
    height: _iconSize * _supersample,
    numChannels: 4,
  );
  img.fill(high, color: _rgba(0xFFFFFF, 0));
  final painter = _SymbolPainter(high, _supersample);

  painter.circle(380, 704, 112, 0xFFFFFF, 38);
  painter.roundedRect(402, 240, 762, 768, 54, 0x000000, 44);
  painter.roundedRect(388, 219, 748, 747, 54, 0xFFFFFF);

  painter.roundedRect(428, 274, 530, 298, 12, 0xF59E0B);
  painter.roundedRect(428, 340, 702, 384, 22, 0x312E81);
  painter.roundedRect(428, 420, 708, 444, 12, 0x0F766E);
  painter.roundedRect(428, 474, 660, 498, 12, 0x14B8A6);
  painter.roundedRect(428, 528, 690, 552, 12, 0x0F766E);
  painter.roundedRect(428, 582, 606, 606, 12, 0x14B8A6);

  painter.circle(380, 704, 98, 0xF59E0B);
  painter.circle(354, 678, 56, 0xFCD34D, 90);
  painter.sparkle(380, 704, 58, 15, 0x312E81);
  painter.sparkle(438, 650, 17, 5, 0x312E81);

  return img.copyResize(
    high,
    width: _iconSize,
    height: _iconSize,
    interpolation: img.Interpolation.cubic,
  );
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display-name> <design-style>',
    );
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];

  final background = _buildBackground();
  final symbol = _buildSymbol();

  final full = img.Image.from(background);
  img.compositeImage(
    full,
    symbol,
    dstX: 0,
    dstY: 0,
    blend: img.BlendMode.alpha,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final fullFile = File('${directory.path}/app_icon.png');
  final foregroundFile = File('${directory.path}/app_icon_foreground.png');

  fullFile.writeAsBytesSync(img.encodePng(full, level: 6));
  foregroundFile.writeAsBytesSync(img.encodePng(symbol, level: 6));

  stdout.writeln(
    'Generated $name ($style) -> ${fullFile.path}, ${foregroundFile.path}',
  );
}
