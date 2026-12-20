import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final img.Image icon = _drawIcon(foreground: false);
  final img.Image foreground = _drawIcon(foreground: true);

  final Directory outputDir = Directory('assets/icon');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 9));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln(
    'Generated launcher icons for $displayName using the $style direction.',
  );
}

img.ColorRgba8 _color(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

class _IconLayout {
  const _IconLayout({
    required this.cardLeft,
    required this.cardTop,
    required this.cardWidth,
    required this.cardHeight,
    required this.cardRadius,
    required this.sunRadius,
    required this.sunDx,
    required this.sunDy,
    required this.ringRadius,
    required this.rowOffset,
    required this.rowGap,
    required this.barHeight,
    required this.barStartGap,
    required this.barEndGap,
  });

  final int cardLeft;
  final int cardTop;
  final int cardWidth;
  final int cardHeight;
  final int cardRadius;
  final int sunRadius;
  final int sunDx;
  final int sunDy;
  final int ringRadius;
  final int rowOffset;
  final int rowGap;
  final int barHeight;
  final int barStartGap;
  final int barEndGap;

  int get cardRight => cardLeft + cardWidth;

  int get cardBottom => cardTop + cardHeight;

  int get sunX => cardRight + sunDx;

  int get sunY => cardTop + sunDy;

  int get circleX => cardLeft + (ringRadius * 2) + 8;

  int get rowOneY => cardTop + rowOffset;

  int get rowTwoY => rowOneY + rowGap;

  int get rowThreeY => rowTwoY + rowGap;

  int get barLeft => circleX + ringRadius + barStartGap;

  int barRight(int index) {
    final int extra = index == 0 ? 0 : (index == 1 ? 48 : 24);
    return cardRight - barEndGap - extra;
  }
}

const _IconLayout _fullLayout = _IconLayout(
  cardLeft: 184,
  cardTop: 186,
  cardWidth: 620,
  cardHeight: 676,
  cardRadius: 100,
  sunRadius: 88,
  sunDx: 20,
  sunDy: 10,
  ringRadius: 58,
  rowOffset: 164,
  rowGap: 178,
  barHeight: 50,
  barStartGap: 42,
  barEndGap: 72,
);

const _IconLayout _foregroundLayout = _IconLayout(
  cardLeft: 232,
  cardTop: 226,
  cardWidth: 556,
  cardHeight: 576,
  cardRadius: 88,
  sunRadius: 56,
  sunDx: -4,
  sunDy: 12,
  ringRadius: 52,
  rowOffset: 146,
  rowGap: 148,
  barHeight: 44,
  barStartGap: 38,
  barEndGap: 62,
);

img.Image _drawIcon({required bool foreground}) {
  final img.Image image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(image, color: _color(0x000000, 0));

  if (!foreground) {
    _drawBackground(image);
    _drawChecklistSymbol(image, _fullLayout, withShadow: true);
  } else {
    _drawChecklistSymbol(image, _foregroundLayout, withShadow: false);
  }

  return image;
}

void _drawBackground(img.Image image) {
  img.fill(image, color: _color(0x073E32));
  img.fillCircle(
    image,
    x: 846,
    y: 96,
    radius: 486,
    color: _color(0x0C5343),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 60,
    y: 990,
    radius: 430,
    color: _color(0x0B4B3D),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 962,
    y: 872,
    radius: 250,
    color: _color(0x0A4739),
    antialias: true,
  );
}

void _drawChecklistSymbol(
  img.Image image,
  _IconLayout layout, {
  required bool withShadow,
}) {
  final img.Color sun = _color(0xFFC24B);
  final img.Color card = _color(0xFAF4E6);
  final img.Color forest = _color(0x0B4B3C);
  final img.Color amber = _color(0xE59A1E);
  final img.Color doneBar = _color(0x1A4A3C);
  final img.Color pendingBar = _color(0x7B9D90);

  if (withShadow) {
    img.fillRect(
      image,
      x1: layout.cardLeft + 14,
      y1: layout.cardTop + 24,
      x2: layout.cardRight + 14,
      y2: layout.cardBottom + 24,
      radius: layout.cardRadius,
      color: _color(0x021A15, 105),
    );
  }

  img.fillCircle(
    image,
    x: layout.sunX,
    y: layout.sunY,
    radius: layout.sunRadius,
    color: sun,
    antialias: true,
  );

  img.fillRect(
    image,
    x1: layout.cardLeft,
    y1: layout.cardTop,
    x2: layout.cardRight,
    y2: layout.cardBottom,
    radius: layout.cardRadius,
    color: card,
  );

  _drawCompletedRow(
    image,
    layout: layout,
    centerY: layout.rowOneY,
    barIndex: 0,
    barColor: doneBar,
    circleColor: forest,
    checkColor: card,
  );
  _drawCompletedRow(
    image,
    layout: layout,
    centerY: layout.rowTwoY,
    barIndex: 1,
    barColor: doneBar,
    circleColor: forest,
    checkColor: card,
  );
  _drawPendingRow(
    image,
    layout: layout,
    centerY: layout.rowThreeY,
    barIndex: 2,
    ringColor: amber,
    innerColor: card,
    barColor: pendingBar,
  );
}

void _drawCompletedRow(
  img.Image image, {
  required _IconLayout layout,
  required int centerY,
  required int barIndex,
  required img.Color barColor,
  required img.Color circleColor,
  required img.Color checkColor,
}) {
  final int cx = layout.circleX;
  img.fillCircle(
    image,
    x: cx,
    y: centerY,
    radius: layout.ringRadius,
    color: circleColor,
    antialias: true,
  );
  _drawCheck(
    image,
    cx: cx,
    cy: centerY,
    scale: layout.ringRadius / 58.0,
    color: checkColor,
  );
  _drawBar(
    image,
    layout: layout,
    centerY: centerY,
    barIndex: barIndex,
    color: barColor,
  );
}

void _drawPendingRow(
  img.Image image, {
  required _IconLayout layout,
  required int centerY,
  required int barIndex,
  required img.Color ringColor,
  required img.Color innerColor,
  required img.Color barColor,
}) {
  final int cx = layout.circleX;
  img.fillCircle(
    image,
    x: cx,
    y: centerY,
    radius: layout.ringRadius,
    color: ringColor,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: centerY,
    radius: layout.ringRadius - 15,
    color: innerColor,
    antialias: true,
  );
  _drawBar(
    image,
    layout: layout,
    centerY: centerY,
    barIndex: barIndex,
    color: barColor,
  );
}

void _drawBar(
  img.Image image, {
  required _IconLayout layout,
  required int centerY,
  required int barIndex,
  required img.Color color,
}) {
  final int half = layout.barHeight ~/ 2;
  img.fillRect(
    image,
    x1: layout.barLeft,
    y1: centerY - half,
    x2: layout.barRight(barIndex),
    y2: centerY + half,
    radius: half,
    color: color,
  );
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required double scale,
  required img.Color color,
}) {
  int px(double value) => (value * scale).round();

  final int x1 = cx - px(23);
  final int y1 = cy + px(2);
  final int x2 = cx - px(5);
  final int y2 = cy + px(20);
  final int x3 = cx + px(26);
  final int y3 = cy - px(19);
  final int thickness = (px(21)).clamp(8, 64);

  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: false,
  );
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: false,
  );

  final int jointRadius = (thickness / 2.0).round();
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: jointRadius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: jointRadius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x3,
    y: y3,
    radius: jointRadius,
    color: color,
    antialias: true,
  );
}
