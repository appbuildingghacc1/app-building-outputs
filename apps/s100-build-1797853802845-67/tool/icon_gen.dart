import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;

img.ColorRgba8 _color(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

void _circle(
  img.Image image,
  double x,
  double y,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: x.round(),
    y: y.round(),
    radius: radius.round(),
    color: color,
    antialias: true,
  );
}

void _roundedRect(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: x1.round(),
    y1: y1.round(),
    x2: x2.round(),
    y2: y2.round(),
    radius: radius.round(),
    color: color,
  );
}

void _line(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1.round(),
    y1: y1.round(),
    x2: x2.round(),
    y2: y2.round(),
    thickness: thickness.round(),
    color: color,
    antialias: true,
  );
  _circle(image, x1, y1, thickness / 2, color);
  _circle(image, x2, y2, thickness / 2, color);
}

void _drawHabitSymbol(
  img.Image image, {
  required double centerX,
  required double centerY,
  required double scale,
  required bool shadow,
}) {
  double x(double value) => centerX + value * scale;
  double y(double value) => centerY + value * scale;
  double size(double value) => value * scale;

  final cream = _color(0xFFF7F1E3);
  final deepTeal = _color(0xFF1B4B41);
  final green = _color(0xFF2B8A6E);
  final amber = _color(0xFFF0A63A);
  final muted = _color(0xFFDCD3C0);

  if (shadow) {
    _roundedRect(
      image,
      x(-282),
      y(-294),
      x(298),
      y(336),
      size(112),
      _color(0xFF0A2621, 72),
    );
  }

  _roundedRect(
    image,
    x(-290),
    y(-306),
    x(290),
    y(306),
    size(112),
    cream,
  );

  _circle(image, x(298), y(-304), size(40), amber);
  _circle(image, x(298), y(-304), size(13), cream);

  _circle(image, x(-188), y(-154), size(50), green);
  _line(
    image,
    x(-210),
    y(-154),
    x(-194),
    y(-138),
    size(16),
    _color(0xFFFFFFFF),
  );
  _line(
    image,
    x(-194),
    y(-138),
    x(-164),
    y(-170),
    size(16),
    _color(0xFFFFFFFF),
  );
  _roundedRect(
    image,
    x(-104),
    y(-176),
    x(204),
    y(-132),
    size(22),
    deepTeal,
  );

  _circle(image, x(-188), y(0), size(50), amber);
  _line(
    image,
    x(-210),
    y(0),
    x(-194),
    y(16),
    size(16),
    deepTeal,
  );
  _line(
    image,
    x(-194),
    y(16),
    x(-164),
    y(-16),
    size(16),
    deepTeal,
  );
  _roundedRect(
    image,
    x(-104),
    y(-22),
    x(164),
    y(22),
    size(22),
    deepTeal,
  );

  _circle(image, x(-188), y(154), size(50), muted);
  _roundedRect(
    image,
    x(-104),
    y(132),
    x(116),
    y(176),
    size(22),
    _color(0xFFB9AF9C),
  );
}

img.Image _buildIcon() {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: _color(0xFF184B40));

  _circle(image, 120, 70, 450, _color(0xFF1F5C4E));
  _circle(image, 960, 980, 380, _color(0xFF113B32));
  _circle(image, 860, 140, 150, _color(0xFF236656));

  _drawHabitSymbol(
    image,
    centerX: 506,
    centerY: 510,
    scale: 1,
    shadow: true,
  );
  return image;
}

img.Image _buildForeground() {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: _color(0x00000000, 0));

  _drawHabitSymbol(
    image,
    centerX: 512,
    centerY: 512,
    scale: 0.72,
    shadow: true,
  );
  return image;
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exit(64);
  }

  final displayName = args[0];
  final style = args[1];

  final outputDirectory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _buildIcon();
  final foreground = _buildForeground();

  File('${outputDirectory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));
  File('${outputDirectory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated 1024x1024 launcher icons for $displayName using $style style.',
  );
}
