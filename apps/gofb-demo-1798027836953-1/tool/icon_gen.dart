import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  if (args.length < 2 || args[0].trim().isEmpty || args[1].trim().isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display-name> <style>');
    exitCode = 64;
    return;
  }

  final directory = Directory('assets/icon')..createSync(recursive: true);

  final appIcon = _drawBackground();
  _drawDailyChecklist(appIcon);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon, level: 6));

  final foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawDailyChecklist(foreground);
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Generated launcher icons for ${args[0].trim()}.');
}

img.Image _drawBackground() {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  const top = (28, 39, 118);
  const bottom = (84, 101, 236);

  for (var y = 0; y < _canvasSize; y++) {
    final t = y / (_canvasSize - 1);
    final r = (top.$1 + (bottom.$1 - top.$1) * t).round();
    final g = (top.$2 + (bottom.$2 - top.$2) * t).round();
    final b = (top.$3 + (bottom.$3 - top.$3) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
      alphaBlend: false,
    );
  }

  img.fillCircle(
    image,
    x: 860,
    y: 150,
    radius: 310,
    color: img.ColorRgba8(154, 170, 255, 42),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 140,
    y: 920,
    radius: 350,
    color: img.ColorRgba8(18, 26, 96, 62),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 852,
    y: 834,
    radius: 34,
    color: img.ColorRgba8(255, 199, 112, 238),
    antialias: true,
  );

  return image;
}

void _drawDailyChecklist(img.Image image) {
  final paper = img.ColorRgba8(248, 246, 255, 255);
  final mint = img.ColorRgba8(78, 219, 179, 255);
  final ink = img.ColorRgba8(30, 42, 120, 255);
  final lineDone = img.ColorRgba8(184, 179, 219, 255);
  final lineOpen = img.ColorRgba8(204, 200, 232, 255);
  final outline = img.ColorRgba8(174, 169, 216, 255);

  img.fillRect(
    image,
    x1: 276,
    y1: 300,
    x2: 748,
    y2: 828,
    radius: 88,
    color: img.ColorRgba8(8, 14, 56, 22),
  );
  img.fillRect(
    image,
    x1: 282,
    y1: 294,
    x2: 742,
    y2: 816,
    radius: 84,
    color: img.ColorRgba8(8, 14, 56, 38),
  );

  img.fillRect(
    image,
    x1: 286,
    y1: 286,
    x2: 738,
    y2: 806,
    radius: 78,
    color: paper,
  );

  img.fillRect(
    image,
    x1: 400,
    y1: 214,
    x2: 624,
    y2: 322,
    radius: 54,
    color: mint,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 262,
    radius: 17,
    color: ink,
    antialias: true,
  );

  final rows = <({int top, int lineEnd, bool done})>[
    (top: 380, lineEnd: 662, done: true),
    (top: 512, lineEnd: 630, done: true),
    (top: 644, lineEnd: 654, done: false),
  ];

  for (final row in rows) {
    final centerY = row.top + 38;
    if (row.done) {
      img.fillRect(
        image,
        x1: 346,
        y1: row.top,
        x2: 422,
        y2: row.top + 76,
        radius: 22,
        color: mint,
      );
      _drawCheckMark(image, centerX: 384, centerY: centerY, color: ink);
    } else {
      img.fillRect(
        image,
        x1: 346,
        y1: row.top,
        x2: 422,
        y2: row.top + 76,
        radius: 22,
        color: outline,
      );
      img.fillRect(
        image,
        x1: 355,
        y1: row.top + 9,
        x2: 413,
        y2: row.top + 67,
        radius: 15,
        color: paper,
      );
    }

    img.fillRect(
      image,
      x1: 458,
      y1: centerY - 15,
      x2: row.lineEnd,
      y2: centerY + 15,
      radius: 15,
      color: row.done ? lineDone : lineOpen,
    );
  }
}

void _drawCheckMark(
  img.Image image, {
  required int centerX,
  required int centerY,
  required img.Color color,
}) {
  final start = (centerX - 18, centerY + 1);
  final joint = (centerX - 5, centerY + 14);
  final end = (centerX + 20, centerY - 15);

  img.drawLine(
    image,
    x1: start.$1,
    y1: start.$2,
    x2: joint.$1,
    y2: joint.$2,
    color: color,
    thickness: 14,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: joint.$1,
    y1: joint.$2,
    x2: end.$1,
    y2: end.$2,
    color: color,
    thickness: 14,
    antialias: true,
  );

  for (final point in [start, joint, end]) {
    img.fillCircle(
      image,
      x: point.$1,
      y: point.$2,
      radius: 7,
      color: color,
      antialias: true,
    );
  }
}
