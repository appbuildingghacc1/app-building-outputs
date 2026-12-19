import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load Test 24';
  final String style = args.length > 1 ? args[1] : 'Modern';

  final int seed =
      (name.codeUnits.fold<int>(0, (int sum, int unit) => sum + unit) +
          style.length) %
      2;
  final img.Color accent = seed == 0
      ? img.ColorRgba8(255, 138, 101, 255)
      : img.ColorRgba8(255, 200, 87, 255);

  final img.Image background = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  img.fill(background, color: img.ColorRgba8(11, 59, 54, 255));
  img.fillCircle(
    background,
    x: 860,
    y: 110,
    radius: 410,
    color: img.ColorRgba8(15, 74, 67, 255),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 118,
    y: 944,
    radius: 350,
    color: img.ColorRgba8(14, 70, 63, 255),
    antialias: true,
  );

  img.fillRect(
    background,
    x1: 272,
    y1: 248,
    x2: 786,
    y2: 838,
    radius: 120,
    color: img.ColorRgba8(7, 43, 39, 255),
  );
  drawChecklistSymbol(background, accent);

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  drawChecklistSymbol(foreground, accent);

  final Directory output = Directory('assets/icon')..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(background),
  );
  File('${output.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );
  stdout.writeln('Generated 1024x1024 launcher icons for $name ($style).');
}

void drawChecklistSymbol(img.Image canvas, img.Color accent) {
  final img.Color cream = img.ColorRgba8(255, 245, 225, 255);
  final img.Color mint = img.ColorRgba8(111, 227, 193, 255);
  final img.Color deep = img.ColorRgba8(11, 59, 54, 255);
  final img.Color muted = img.ColorRgba8(173, 205, 195, 255);

  img.fillRect(
    canvas,
    x1: 250,
    y1: 224,
    x2: 774,
    y2: 806,
    radius: 112,
    color: cream,
  );

  img.fillRect(
    canvas,
    x1: 250,
    y1: 224,
    x2: 774,
    y2: 396,
    radius: 112,
    color: mint,
  );
  img.fillRect(
    canvas,
    x1: 250,
    y1: 336,
    x2: 774,
    y2: 396,
    color: mint,
  );

  img.fillRect(
    canvas,
    x1: 330,
    y1: 188,
    x2: 374,
    y2: 326,
    radius: 22,
    color: accent,
  );
  img.fillRect(
    canvas,
    x1: 650,
    y1: 188,
    x2: 694,
    y2: 326,
    radius: 22,
    color: accent,
  );

  img.fillCircle(canvas, x: 468, y: 352, radius: 9, color: deep, antialias: true);
  img.fillCircle(canvas, x: 512, y: 352, radius: 9, color: deep, antialias: true);
  img.fillCircle(canvas, x: 556, y: 352, radius: 9, color: deep, antialias: true);

  const int checkboxX = 348;
  const int row1 = 492;
  const int row2 = 602;
  const int row3 = 712;

  img.fillCircle(
    canvas,
    x: checkboxX,
    y: row1,
    radius: 42,
    color: deep,
    antialias: true,
  );
  drawCheckMark(canvas, checkboxX, row1, mint);
  img.fillRect(
    canvas,
    x1: 426,
    y1: row1 - 15,
    x2: 700,
    y2: row1 + 15,
    radius: 15,
    color: deep,
  );

  img.fillCircle(
    canvas,
    x: checkboxX,
    y: row2,
    radius: 42,
    color: accent,
    antialias: true,
  );
  drawCheckMark(canvas, checkboxX, row2, cream);
  img.fillRect(
    canvas,
    x1: 426,
    y1: row2 - 15,
    x2: 652,
    y2: row2 + 15,
    radius: 15,
    color: deep,
  );

  img.fillCircle(
    canvas,
    x: checkboxX,
    y: row3,
    radius: 42,
    color: muted,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: checkboxX,
    y: row3,
    radius: 27,
    color: cream,
    antialias: true,
  );
  img.fillRect(
    canvas,
    x1: 426,
    y1: row3 - 15,
    x2: 606,
    y2: row3 + 15,
    radius: 15,
    color: muted,
  );
}

void drawCheckMark(img.Image canvas, int cx, int cy, img.Color color) {
  const int thickness = 13;
  final int p1x = cx - 18;
  final int p1y = cy + 2;
  final int p2x = cx - 4;
  final int p2y = cy + 16;
  final int p3x = cx + 20;
  final int p3y = cy - 13;

  img.drawLine(
    canvas,
    x1: p1x,
    y1: p1y,
    x2: p2x,
    y2: p2y,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: p2x,
    y1: p2y,
    x2: p3x,
    y2: p3y,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.fillCircle(canvas, x: p1x, y: p1y, radius: 7, color: color, antialias: true);
  img.fillCircle(canvas, x: p2x, y: p2y, radius: 7, color: color, antialias: true);
  img.fillCircle(canvas, x: p3x, y: p3y, radius: 7, color: color, antialias: true);
}
