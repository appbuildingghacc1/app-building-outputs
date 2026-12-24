import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Generates the launcher icon for "عاداتي" (habit tracker).
///
/// Usage: dart run tool/icon_gen.dart <display name> <design style>
///
/// The icon is a Material 3 Expressive progress ring with a bold check mark
/// and three tonal habit dots. It is fully deterministic.
void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'عاداتي';
  final style = args.length > 1 ? args[1].toLowerCase() : 'modern';

  const size = 1024;
  const center = size ~/ 2;

  // Tonal green palette derived from the app's seed color.
  final bool darkVariant = style.contains('dark');
  final img.Color top = darkVariant
      ? img.ColorRgba8(38, 82, 64, 255)
      : img.ColorRgba8(47, 107, 79, 255);
  final bottom = darkVariant
      ? img.ColorRgba8(15, 38, 29, 255)
      : img.ColorRgba8(20, 61, 45, 255);
  final img.Color cream = img.ColorRgba8(246, 251, 244, 255);
  final img.Color ringGreen = img.ColorRgba8(47, 107, 79, 255);
  final img.Color dotAmber = img.ColorRgba8(242, 178, 122, 255);
  final img.Color dotMint = img.ColorRgba8(155, 227, 184, 255);
  final img.Color dotSky = img.ColorRgba8(143, 196, 245, 255);

  final background = img.Image(width: size, height: size, numChannels: 4);
  // Vertical tonal gradient.
  for (var y = 0; y < size; y++) {
    final t = y / (size - 1);
    final r = (top.r + (bottom.r - top.r) * t).round();
    final g = (top.g + (bottom.g - top.g) * t).round();
    final b = (top.b + (bottom.b - top.b) * t).round();
    img.drawLine(background,
        x1: 0, y1: y, x2: size - 1, y2: y, color: img.ColorRgba8(r, g, b, 255));
  }
  // Soft tonal circles for depth (Material 3 Expressive shapes).
  img.fillCircle(background,
      x: 880, y: 170, radius: 300, color: img.ColorRgba8(255, 255, 255, 16));
  img.fillCircle(background,
      x: 130, y: 900, radius: 260, color: img.ColorRgba8(255, 255, 255, 14));
  img.fillCircle(background,
      x: 140, y: 150, radius: 120, color: img.ColorRgba8(255, 255, 255, 10));

  final foreground = img.Image(width: size, height: size, numChannels: 4);

  void drawMark(img.Image target) {
    // Outer tone ring + inner disc.
    img.fillCircle(target,
        x: center, y: center, radius: 292, color: cream, antialias: true);
    img.fillCircle(target,
        x: center, y: center, radius: 216, color: ringGreen, antialias: true);

    // Bold rounded check mark (recreated Material Symbols "check" geometry).
    final check = [img.Point(418, 520), img.Point(486, 590), img.Point(618, 438)];
    final img.Color stroke = img.ColorRgba8(246, 251, 244, 255);
    img.drawLine(target,
        x1: check[0].x.toInt(),
        y1: check[0].y.toInt(),
        x2: check[1].x.toInt(),
        y2: check[1].y.toInt(),
        color: stroke,
        thickness: 62,
        antialias: false);
    img.drawLine(target,
        x1: check[1].x.toInt(),
        y1: check[1].y.toInt(),
        x2: check[2].x.toInt(),
        y2: check[2].y.toInt(),
        color: stroke,
        thickness: 62,
        antialias: false);
    // Rounded caps and joint.
    for (final p in check) {
      img.fillCircle(target,
          x: p.x.toInt(),
          y: p.y.toInt(),
          radius: 31,
          color: stroke,
          antialias: true);
    }

    // Three habit dots sitting on the outer ring.
    void ringDot(double angleDegrees, img.Color color) {
      final rad = angleDegrees * math.pi / 180.0;
      final x = (center + 254 * math.cos(rad)).round();
      final y = (center + 254 * math.sin(rad)).round();
      img.fillCircle(target,
          x: x, y: y, radius: 34, color: color, antialias: true);
    }

    ringDot(-35, dotAmber);
    ringDot(35, dotMint);
    ringDot(180, dotSky);
  }

  drawMark(background);
  drawMark(foreground);

  final dir = Directory('assets/icon');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 6));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Generated icon for "$name" (style: $style) in ${dir.path}');
}
