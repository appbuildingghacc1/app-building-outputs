import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart "<display name>" "<style>"',
    );
    exitCode = 64;
    return;
  }
  final name = args[0];
  final style = args[1];
  final quiet = style.toLowerCase().contains('minimal') ||
      style.toLowerCase().contains('quiet');

  final outDir = Directory('assets/icon')..createSync(recursive: true);
  final opaque = _render(opaque: true, quiet: quiet);
  final foreground = _render(opaque: false, quiet: quiet);

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated app_icon.png and app_icon_foreground.png '
    '(${_size}x$_size) for $name [$style].',
  );
}

img.Image _render({required bool opaque, required bool quiet}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  if (!opaque) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  const center = _size / 2;
  final radius = opaque ? _size * 0.33 : _size * 0.31;
  final ringWidth = radius * 0.036;
  final strokeHalf = radius * 0.116;
  final glyph = _glyphPoints(center, radius);
  final gx = glyph.$1;
  final gy = glyph.$2;

  var minX = double.infinity;
  var maxX = double.negativeInfinity;
  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  for (var i = 0; i < gx.length; i++) {
    minX = math.min(minX, gx[i]);
    maxX = math.max(maxX, gx[i]);
    minY = math.min(minY, gy[i]);
    maxY = math.max(maxY, gy[i]);
  }
  final pad = strokeHalf + 18;
  minX -= pad;
  maxX += pad;
  minY -= pad;
  maxY += pad;

  final outerEdge = radius + 1.5;
  final ringInner = radius - ringWidth;
  final hairlineRadius = radius - ringWidth - 15;
  final glowRadius = 0.72 * _size;

  for (var y = 0; y < _size; y++) {
    final py = y + 0.5;
    final cy = py - center;
    for (var x = 0; x < _size; x++) {
      final px = x + 0.5;
      final cx = px - center;
      final d = math.sqrt(cx * cx + cy * cy);

      if (!opaque && d > outerEdge) {
        continue;
      }

      double br = 0;
      double bg = 0;
      double bb = 0;
      if (opaque) {
        final t = ((px + py) / (2 * _size)).clamp(0.0, 1.0);
        br = _mix(0x10, 0x04, t);
        bg = _mix(0x4E, 0x1A, t);
        bb = _mix(0x3D, 0x14, t);

        final glow = math.pow(1 - (d / glowRadius).clamp(0.0, 1.0), 2) * 0.34;
        br = _mixD(br, 0x22, glow);
        bg = _mixD(bg, 0x7C, glow);
        bb = _mixD(bb, 0x60, glow);

        if (!quiet) {
          final outerRing = _band(d, _size * 0.405, 1.5);
          if (outerRing > 0) {
            br = _mixD(br, 0xE8, outerRing * 0.26);
            bg = _mixD(bg, 0xCB, outerRing * 0.26);
            bb = _mixD(bb, 0x90, outerRing * 0.26);
          }
          final echoRing = _band(d, _size * 0.452, 1.1);
          if (echoRing > 0) {
            br = _mixD(br, 0xE8, echoRing * 0.13);
            bg = _mixD(bg, 0xCB, echoRing * 0.13);
            bb = _mixD(bb, 0x90, echoRing * 0.13);
          }
        }
      }

      if (d > outerEdge) {
        image.setPixelRgba(x, y, br.round(), bg.round(), bb.round(), 255);
        continue;
      }

      final medAlpha = ((radius - d) / 1.5 + 0.5).clamp(0.0, 1.0);

      final gradientT = (0.5 + (cx + cy) / (2.2 * radius)).clamp(0.0, 1.0);
      var mr = _mixD(0x18, 0x07, gradientT);
      var mg = _mixD(0x70, 0x2D, gradientT);
      var mb = _mixD(0x59, 0x23, gradientT);

      final hx = cx + radius * 0.34;
      final hy = cy + radius * 0.42;
      final highlight = math.pow(
              1 -
                  (math.sqrt(hx * hx + hy * hy) / (0.96 * radius))
                      .clamp(0.0, 1.0),
              2) *
          0.25;
      mr = _mixD(mr, 0x4A, highlight);
      mg = _mixD(mg, 0xAD, highlight);
      mb = _mixD(mb, 0x8C, highlight);

      final hairline = _band(d, hairlineRadius, 1.4);
      if (hairline > 0) {
        mr = _mixD(mr, 0xE8, hairline * 0.34);
        mg = _mixD(mg, 0xCB, hairline * 0.34);
        mb = _mixD(mb, 0x90, hairline * 0.34);
      }

      if (px >= minX && px <= maxX && py >= minY && py <= maxY) {
        final dist = _distanceToPolyline(px, py, gx, gy);
        if (dist < strokeHalf + 18) {
          final glow = (1 - ((dist - strokeHalf) / 18).clamp(0.0, 1.0));
          mr = _mixD(mr, 0xE8, glow * 0.22);
          mg = _mixD(mg, 0xCB, glow * 0.22);
          mb = _mixD(mb, 0x90, glow * 0.22);
        }
        final sCoverage = ((strokeHalf - dist) / 1.5 + 0.5).clamp(0.0, 1.0);
        if (sCoverage > 0) {
          mr = _mixD(mr, 0xFF, sCoverage);
          mg = _mixD(mg, 0xF8, sCoverage);
          mb = _mixD(mb, 0xEA, sCoverage);
        }
      }

      final ringT = ((d - ringInner) / 1.4 + 0.5).clamp(0.0, 1.0) * medAlpha;
      if (ringT > 0) {
        final goldT = ((cx + cy) / (2 * radius) + 0.5).clamp(0.0, 1.0);
        final gr = _mixD(0xF4, 0xC2, goldT);
        final gg = _mixD(0xDD, 0x99, goldT);
        final gb = _mixD(0xA6, 0x4B, goldT);
        mr = _mixD(mr, gr, ringT);
        mg = _mixD(mg, gg, ringT);
        mb = _mixD(mb, gb, ringT);
      }

      if (opaque) {
        final r = br * (1 - medAlpha) + mr * medAlpha;
        final g = bg * (1 - medAlpha) + mg * medAlpha;
        final b = bb * (1 - medAlpha) + mb * medAlpha;
        image.setPixelRgba(x, y, r.round(), g.round(), b.round(), 255);
      } else {
        image.setPixelRgba(
          x,
          y,
          mr.round(),
          mg.round(),
          mb.round(),
          (medAlpha * 255).round(),
        );
      }
    }
  }

  return image;
}

(List<double>, List<double>) _glyphPoints(double center, double radius) {
  const segments = <List<List<double>>>[
    [
      [0.67, 0.31],
      [0.61, 0.22],
      [0.48, 0.17],
      [0.39, 0.20],
    ],
    [
      [0.39, 0.20],
      [0.28, 0.235],
      [0.295, 0.43],
      [0.41, 0.47],
    ],
    [
      [0.41, 0.47],
      [0.55, 0.515],
      [0.70, 0.54],
      [0.70, 0.68],
    ],
    [
      [0.70, 0.68],
      [0.70, 0.81],
      [0.57, 0.845],
      [0.46, 0.83],
    ],
    [
      [0.46, 0.83],
      [0.36, 0.82],
      [0.30, 0.76],
      [0.28, 0.68],
    ],
  ];
  const steps = 36;
  final xs = <double>[];
  final ys = <double>[];
  for (final seg in segments) {
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final mt = 1 - t;
      final b0 = mt * mt * mt;
      final b1 = 3 * mt * mt * t;
      final b2 = 3 * mt * t * t;
      final b3 = t * t * t;
      final gx =
          b0 * seg[0][0] + b1 * seg[1][0] + b2 * seg[2][0] + b3 * seg[3][0];
      final gy =
          b0 * seg[0][1] + b1 * seg[1][1] + b2 * seg[2][1] + b3 * seg[3][1];
      xs.add(center + (gx - 0.5) * 2 * radius * 1.10);
      ys.add(center + (gy - 0.5) * 2 * radius * 0.98);
    }
  }
  return (xs, ys);
}

double _distanceToPolyline(
  double x,
  double y,
  List<double> xs,
  List<double> ys,
) {
  var best = double.infinity;
  for (var i = 0; i < xs.length; i++) {
    final dx = x - xs[i];
    final dy = y - ys[i];
    final d2 = dx * dx + dy * dy;
    if (d2 < best) best = d2;
  }
  return math.sqrt(best);
}

double _band(double value, double center, double halfWidth) {
  final distance = (value - center).abs();
  return (1 - ((distance - halfWidth) / 1.2).clamp(0.0, 1.0));
}

double _mix(int from, int to, double t) {
  return from + (to - from) * t;
}

double _mixD(num from, num to, double t) {
  return from + (to - from) * t;
}
