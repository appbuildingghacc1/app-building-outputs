import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int design = 1024;
const int supersample = 2;

int p(int value) => value * supersample;

img.Color rgba(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

void fillRounded(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.fillRect(
    canvas,
    x1: p(x1),
    y1: p(y1),
    x2: p(x2),
    y2: p(y2),
    radius: radius * supersample,
    color: color,
  );
}

void circle(
  img.Image canvas,
  int cx,
  int cy,
  int radius,
  img.Color color, {
  bool antialias = false,
}) {
  img.fillCircle(
    canvas,
    x: p(cx),
    y: p(cy),
    radius: radius * supersample,
    color: color,
    antialias: antialias,
  );
}

void stroke(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    canvas,
    x1: p(x1),
    y1: p(y1),
    x2: p(x2),
    y2: p(y2),
    color: color,
    thickness: thickness * supersample,
    antialias: true,
  );
  final cap = thickness ~/ 2;
  circle(canvas, x1, y1, cap, color, antialias: true);
  circle(canvas, x2, y2, cap, color, antialias: true);
}

void sparkle(
  img.Image canvas,
  int cx,
  int cy,
  int outer,
  int inner,
  img.Color color,
) {
  final vertices = <img.Point>[];
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + i * math.pi / 4;
    final radius = i.isEven ? outer : inner;
    vertices.add(
      img.Point(
        p(cx + (math.cos(angle) * radius).round()),
        p(cy + (math.sin(angle) * radius).round()),
      ),
    );
  }
  img.fillPolygon(canvas, vertices: vertices, color: color);
}

void drawSymbol(img.Image canvas) {
  final softShadow = rgba(0x0B0940, 96);
  final hardShadow = rgba(0x221C86, 240);
  final paper = rgba(0xF7F8FF);
  final ringYellow = rgba(0xFFD166);
  final ringPeach = rgba(0xFF9F5A);
  final ringMint = rgba(0x4FE0B0);

  fillRounded(canvas, 274, 276, 810, 812, 100, softShadow);
  fillRounded(canvas, 258, 260, 794, 796, 96, hardShadow);

  fillRounded(canvas, 321, 194, 355, 256, 17, ringYellow);
  fillRounded(canvas, 487, 194, 521, 256, 17, ringPeach);
  fillRounded(canvas, 653, 194, 687, 256, 17, ringMint);

  fillRounded(canvas, 236, 236, 772, 772, 92, paper);

  final rowCenters = <int>[386, 508, 630];
  final boxColors = <img.Color>[
    rgba(0x2F6FED),
    rgba(0x0E8A6B),
    rgba(0xC4CDF0),
  ];
  final barEnds = <int>[716, 676, 644];
  final barColors = <img.Color>[
    rgba(0xB6C1EC),
    rgba(0xB6C1EC),
    rgba(0xD3D9F4),
  ];
  final white = rgba(0xFFFFFF);

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    fillRounded(canvas, 296, cy - 42, 380, cy + 42, 26, boxColors[i]);
    if (i == 2) {
      fillRounded(canvas, 308, cy - 30, 368, cy + 30, 18, paper);
    } else {
      stroke(canvas, 317, cy + 3, 333, cy + 19, 15, white);
      stroke(canvas, 333, cy + 19, 361, cy - 16, 15, white);
    }
    fillRounded(
      canvas,
      408,
      cy - 15,
      barEnds[i],
      cy + 15,
      15,
      barColors[i],
    );
  }

  final starGold = rgba(0xFFC15E);
  final starLight = rgba(0xFFD98A);
  sparkle(canvas, 810, 286, 34, 9, starGold);
  sparkle(canvas, 204, 744, 22, 6, starLight);
}

img.Color lerpColor(
  List<int> a,
  List<int> b,
  double t,
) {
  int channel(int index) => (a[index] + (b[index] - a[index]) * t).round();
  return img.ColorRgba8(
    channel(0),
    channel(1),
    channel(2),
    255,
  );
}

img.Image buildBackground() {
  final canvas = img.Image(
    width: p(design),
    height: p(design),
    numChannels: 4,
  );
  const stops = [
    [0x5B, 0x63, 0xF0],
    [0x6B, 0x4F, 0xDD],
    [0x3C, 0x2D, 0xA8],
  ];
  final max = canvas.width + canvas.height - 2;
  for (var y = 0; y < canvas.height; y++) {
    for (var x = 0; x < canvas.width; x++) {
      final t = (x + y) / max;
      final color = t < 0.5
          ? lerpColor(stops[0], stops[1], t / 0.5)
          : lerpColor(stops[1], stops[2], (t - 0.5) / 0.5);
      canvas.setPixelRgba(x, y, color.r, color.g, color.b, 255);
    }
  }

  circle(canvas, 870, 150, 380, rgba(0x9A8CFF, 80));
  circle(canvas, 110, 930, 330, rgba(0x241E86, 128));
  circle(canvas, 900, 880, 130, rgba(0xFFB06A, 102));
  return canvas;
}

img.Image render(bool transparentBackground) {
  final img.Image canvas;
  if (transparentBackground) {
    canvas = img.Image(
      width: p(design),
      height: p(design),
      numChannels: 4,
    );
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    canvas = buildBackground();
  }
  drawSymbol(canvas);
  return img.copyResize(
    canvas,
    width: design,
    height: design,
    interpolation: img.Interpolation.cubic,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 15-1';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  stdout.writeln('Generating icon for "$name" [$style]');

  final output = Directory('assets/icon')..createSync(recursive: true);

  final full = render(false);
  final foreground = render(true);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote assets/icon/app_icon.png');
  stdout.writeln('Wrote assets/icon/app_icon_foreground.png');
}
