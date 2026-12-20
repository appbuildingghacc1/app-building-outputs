import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final palette = _paletteFor(name, style);

  final full = _render(palette, withBackground: true);
  final foreground = _render(palette, withBackground: false);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated icons for "$name" ($style): '
    '${outputDir.path}/app_icon.png and app_icon_foreground.png',
  );
}

img.Image _render(_IconPalette palette, {required bool withBackground}) {
  const scale = 2;
  final size = _finalSize * scale;
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(
    canvas,
    color: withBackground ? palette.background : img.ColorRgba8(0, 0, 0, 0),
  );

  if (withBackground) {
    _paintBackdrop(canvas, palette, scale);
  }
  _paintChecklist(canvas, palette, scale);

  return img.copyResize(
    canvas,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
}

void _paintBackdrop(img.Image canvas, _IconPalette palette, int scale) {
  int px(num value) => (value * scale).round();

  img.fillCircle(
    canvas,
    x: px(846),
    y: px(166),
    radius: px(338),
    color: palette.backgroundAccent,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: px(104),
    y: px(930),
    radius: px(420),
    color: palette.backgroundDeep,
    antialias: true,
  );

  _ring(
    canvas,
    cx: px(512),
    cy: px(512),
    radius: px(462),
    thickness: px(22),
    color: palette.ring,
  );
}

void _paintChecklist(img.Image canvas, _IconPalette palette, int scale) {
  int px(num value) => (value * scale).round();

  img.fillRect(
    canvas,
    x1: px(308),
    y1: px(276),
    x2: px(728),
    y2: px(786),
    radius: px(76),
    color: palette.shadow,
  );

  img.fillRect(
    canvas,
    x1: px(292),
    y1: px(258),
    x2: px(716),
    y2: px(770),
    radius: px(76),
    color: palette.card,
  );

  img.fillRect(
    canvas,
    x1: px(420),
    y1: px(214),
    x2: px(592),
    y2: px(308),
    radius: px(40),
    color: palette.accent,
  );
  img.fillRect(
    canvas,
    x1: px(464),
    y1: px(246),
    x2: px(548),
    y2: px(274),
    radius: px(14),
    color: palette.clipSlot,
  );

  final rowCenters = <int>[392, 494, 596];
  final lineEnds = <int>[656, 630, 592];

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    if (i == 0) {
      img.fillCircle(
        canvas,
        x: px(392),
        y: px(cy),
        radius: px(38),
        color: palette.check,
        antialias: true,
      );
      _roundLine(
        canvas,
        x1: px(372),
        y1: px(cy + 2),
        x2: px(388),
        y2: px(cy + 18),
        thickness: px(14),
        color: palette.checkMark,
      );
      _roundLine(
        canvas,
        x1: px(388),
        y1: px(cy + 18),
        x2: px(414),
        y2: px(cy - 14),
        thickness: px(14),
        color: palette.checkMark,
      );
    } else {
      img.fillCircle(
        canvas,
        x: px(392),
        y: px(cy),
        radius: px(35),
        color: palette.outline,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: px(392),
        y: px(cy),
        radius: px(26),
        color: palette.card,
        antialias: true,
      );
    }

    _roundLine(
      canvas,
      x1: px(460),
      y1: px(cy),
      x2: px(lineEnds[i]),
      y2: px(cy),
      thickness: px(24),
      color: i == 0 ? palette.ink : palette.mutedInk,
    );
  }

  img.fillRect(
    canvas,
    x1: px(360),
    y1: px(684),
    x2: px(652),
    y2: px(706),
    radius: px(11),
    color: palette.track,
  );
  img.fillRect(
    canvas,
    x1: px(360),
    y1: px(684),
    x2: px(526),
    y2: px(706),
    radius: px(11),
    color: palette.check,
  );
}

void _roundLine(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final radius = (thickness / 2).floor();
  img.fillCircle(
    canvas,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _ring(
  img.Image canvas, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  const steps = 1440;
  final dotRadius = (thickness / 2).floor();
  for (var i = 0; i < steps; i++) {
    final angle = (i / steps) * math.pi * 2;
    final x = (cx + math.cos(angle) * radius).round();
    final y = (cy + math.sin(angle) * radius).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: dotRadius,
      color: color,
      antialias: true,
    );
  }
}

class _IconPalette {
  const _IconPalette({
    required this.background,
    required this.backgroundAccent,
    required this.backgroundDeep,
    required this.ring,
    required this.accent,
    required this.clipSlot,
    required this.card,
    required this.shadow,
    required this.ink,
    required this.mutedInk,
    required this.outline,
    required this.check,
    required this.checkMark,
    required this.track,
  });

  final img.Color background;
  final img.Color backgroundAccent;
  final img.Color backgroundDeep;
  final img.Color ring;
  final img.Color accent;
  final img.Color clipSlot;
  final img.Color card;
  final img.Color shadow;
  final img.Color ink;
  final img.Color mutedInk;
  final img.Color outline;
  final img.Color check;
  final img.Color checkMark;
  final img.Color track;
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

_IconPalette _paletteFor(String name, String style) {
  final normalized = style.toLowerCase();
  final nameHash = _stableHash(name);
  if (normalized.contains('play')) {
    return _IconPalette(
      background: img.ColorRgba8(53, 42, 156, 255),
      backgroundAccent: img.ColorRgba8(73, 59, 188, 255),
      backgroundDeep: img.ColorRgba8(38, 29, 124, 255),
      ring: img.ColorRgba8(96, 83, 212, 255),
      accent: img.ColorRgba8(255, 138, 101, 255),
      clipSlot: img.ColorRgba8(38, 29, 124, 255),
      card: img.ColorRgba8(255, 249, 238, 255),
      shadow: img.ColorRgba8(20, 14, 72, 80),
      ink: img.ColorRgba8(37, 38, 72, 255),
      mutedInk: img.ColorRgba8(77, 78, 118, 255),
      outline: img.ColorRgba8(154, 155, 190, 255),
      check: img.ColorRgba8(79, 70, 229, 255),
      checkMark: img.ColorRgba8(255, 249, 238, 255),
      track: img.ColorRgba8(222, 220, 244, 255),
    );
  }
  if (normalized.contains('prof') || normalized.contains('corporate')) {
    return _IconPalette(
      background: img.ColorRgba8(15, 54, 94, 255),
      backgroundAccent: img.ColorRgba8(25, 74, 123, 255),
      backgroundDeep: img.ColorRgba8(9, 40, 72, 255),
      ring: img.ColorRgba8(45, 99, 150, 255),
      accent: img.ColorRgba8(126, 184, 255, 255),
      clipSlot: img.ColorRgba8(9, 40, 72, 255),
      card: img.ColorRgba8(248, 251, 255, 255),
      shadow: img.ColorRgba8(0, 20, 42, 80),
      ink: img.ColorRgba8(24, 46, 71, 255),
      mutedInk: img.ColorRgba8(71, 96, 124, 255),
      outline: img.ColorRgba8(148, 169, 192, 255),
      check: img.ColorRgba8(21, 112, 170, 255),
      checkMark: img.ColorRgba8(248, 251, 255, 255),
      track: img.ColorRgba8(215, 229, 243, 255),
    );
  }
  if (normalized.contains('warm') || normalized.contains('organic')) {
    return _IconPalette(
      background: img.ColorRgba8(120, 53, 15, 255),
      backgroundAccent: img.ColorRgba8(155, 71, 21, 255),
      backgroundDeep: img.ColorRgba8(86, 36, 8, 255),
      ring: img.ColorRgba8(181, 92, 36, 255),
      accent: img.ColorRgba8(255, 205, 117, 255),
      clipSlot: img.ColorRgba8(86, 36, 8, 255),
      card: img.ColorRgba8(255, 250, 238, 255),
      shadow: img.ColorRgba8(54, 20, 0, 80),
      ink: img.ColorRgba8(72, 43, 24, 255),
      mutedInk: img.ColorRgba8(116, 81, 57, 255),
      outline: img.ColorRgba8(188, 158, 134, 255),
      check: img.ColorRgba8(180, 83, 9, 255),
      checkMark: img.ColorRgba8(255, 250, 238, 255),
      track: img.ColorRgba8(240, 224, 204, 255),
    );
  }
  return _IconPalette(
    background: img.ColorRgba8(0, 91, 67, 255),
    backgroundAccent: img.ColorRgba8(10, 119, 89, 255),
    backgroundDeep: img.ColorRgba8(0, 66, 50, 255),
    ring: img.ColorRgba8(20, 131, 98, 255),
    accent: nameHash.isEven
        ? img.ColorRgba8(255, 180, 94, 255)
        : img.ColorRgba8(255, 145, 104, 255),
    clipSlot: img.ColorRgba8(0, 66, 50, 255),
    card: img.ColorRgba8(255, 248, 231, 255),
    shadow: img.ColorRgba8(0, 35, 26, 80),
    ink: img.ColorRgba8(23, 63, 54, 255),
    mutedInk: img.ColorRgba8(58, 99, 88, 255),
    outline: img.ColorRgba8(134, 179, 165, 255),
    check: img.ColorRgba8(0, 122, 91, 255),
    checkMark: img.ColorRgba8(255, 248, 231, 255),
    track: img.ColorRgba8(216, 233, 224, 255),
  );
}
