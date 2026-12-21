import 'package:flutter/painting.dart';

const List<String> kEmojiFontFallback = <String>[
  'Noto Color Emoji',
  'Apple Color Emoji',
  'Segoe UI Emoji',
];

TextStyle emojiTextStyle({double fontSize = 22}) {
  return TextStyle(
    fontSize: fontSize,
    height: 1.1,
    fontFamilyFallback: kEmojiFontFallback,
  );
}
