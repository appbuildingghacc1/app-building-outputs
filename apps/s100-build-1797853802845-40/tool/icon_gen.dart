import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 40';
  final style = args.length > 1 ? args[1] : 'modern';
  final hash = _hash('$name|$style');

  final accents = <img.Color>[
    img.ColorRgba8(0xB8, 0xF1, 0xCE, 0xFF),
    img.ColorRgba8(0xDD, 0xF2, 0xA4, 0xFF),
    img.ColorRgba8(0xFF, 0xD9, 0xA8, 0xFF),
  ];
  final accent = accents[hash % accents.length];

  final background = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(background, color: img.ColorRgba8(0x18, 0x42, 0x36, 0xFF));
  img.fillCircle(
    background,
    x: 512,
    y: 512,
    radius: 462,
    color: img.ColorRgba8(0x23, 0x5A, 0x48, 0xFF),
    antialias: true,
  );

  final dotColor = img.ColorRgba8(0xB8, 0xF1, 0xCE, 0x70);
  for (final point in <List<int>>[
    <int>[196, 196],
    <int>[828, 196],
    <int>[196, 828],
    <int>[828, 828],
  ]) {
    img.fillCircle(
      background,
      x: point[0],
      y: point[1],
      radius: 13,
      color: dotColor,
      antialias: true,
    );
  }

  _drawChecklistSymbol(background, accent, withShadow: true);
  _writePng('assets/icon/app_icon.png', background);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklistSymbol(foreground, accent, withShadow: false);
  _writePng('assets/icon/app_icon_foreground.png', foreground);
}

int _hash(String value) {
  var hash = 7;
  for (final code in value.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}

void _drawChecklistSymbol(
  img.Image image,
  img.Color accent, {
  required bool withShadow,
}) {
  const cardX1 = 262;
  const cardY1 = 278;
  const cardX2 = 762;
  const cardY2 = 748;
  const cardRadius = 88;

  final cream = img.ColorRgba8(0xF7, 0xF3, 0xE6, 0xFF);

  if (withShadow) {
    img.fillRect(
      image,
      x1: cardX1,
      y1: cardY1 + 18,
      x2: cardX2,
      y2: cardY2 + 18,
      radius: cardRadius,
      color: img.ColorRgba8(0x08, 0x1E, 0x18, 0x66),
    );
  }

  img.fillRect(
    image,
    x1: cardX1,
    y1: cardY1,
    x2: cardX2,
    y2: cardY2,
    radius: cardRadius,
    color: cream,
  );

  final doneLine = img.ColorRgba8(0x2F, 0x6B, 0x57, 0xFF);
  final pendingLine = img.ColorRgba8(0xA7, 0xBF, 0xB3, 0xFF);
  final pendingRing = img.ColorRgba8(0x8F, 0xA9, 0x9C, 0xFF);
  final checkColor = img.ColorRgba8(0x14, 0x3D, 0x2E, 0xFF);

  const rowYs = <int>[392, 513, 634];
  for (var i = 0; i < rowYs.length; i++) {
    final cy = rowYs[i];
    const cx = 362;
    final done = i < 2;

    if (done) {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 38,
        color: accent,
        antialias: true,
      );
      _drawCheck(image, cx: cx, cy: cy, color: checkColor);
    } else {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 38,
        color: pendingRing,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 27,
        color: cream,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: 432,
      y1: cy - 15,
      x2: i == 2 ? 620 : 664,
      y2: cy + 15,
      radius: 15,
      color: done ? doneLine : pendingLine,
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required img.Color color,
}) {
  final start = img.Point(cx - 17, cy + 1);
  final corner = img.Point(cx - 5, cy + 13);
  final end = img.Point(cx + 19, cy - 14);
  _drawThickLine(image, start, corner, color, 13);
  _drawThickLine(image, corner, end, color, 13);
}

void _drawThickLine(
  img.Image image,
  img.Point a,
  img.Point b,
  img.Color color,
  int thickness,
) {
  img.drawLine(
    image,
    x1: a.x.toInt(),
    y1: a.y.toInt(),
    x2: b.x.toInt(),
    y2: b.y.toInt(),
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final cap = (thickness / 2).round();
  img.fillCircle(
    image,
    x: a.x.round(),
    y: a.y.round(),
    radius: cap,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: b.x.round(),
    y: b.y.round(),
    radius: cap,
    color: color,
    antialias: true,
  );
}

void _writePng(String path, img.Image image) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}
