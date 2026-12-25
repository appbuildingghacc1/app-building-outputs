import 'package:flutter/material.dart';

import 'models.dart';

class AppAccent {
  const AppAccent(this.name, this.color);

  final String name;
  final Color color;
}

const List<AppAccent> kAppAccents = <AppAccent>[
  AppAccent('زمردي', Color(0xFF0F766E)),
  AppAccent('بنفسجي', Color(0xFF4338CA)),
  AppAccent('أزرق', Color(0xFF1D4ED8)),
  AppAccent('وردي', Color(0xFFBE185D)),
  AppAccent('برتقالي', Color(0xFFC2410C)),
  AppAccent('أخضر', Color(0xFF15803D)),
];

const double kDefaultFontSize = 18;
const double kDefaultLineHeight = 1.85;
const double kMinFontSize = 15;
const double kMaxFontSize = 28;
const double kMinLineHeight = 1.4;
const double kMaxLineHeight = 2.2;

Color successForeground(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFF86EFAC)
    : const Color(0xFF166534);

Color successContainer(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFF14532D)
    : const Color(0xFFDCFCE7);

ThemeData buildAppTheme({
  required Color seed,
  required Brightness brightness,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: scheme.surface,
  );
  final textTheme = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.3,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.35,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      height: 1.45,
    ),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.6),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.55),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelMedium?.copyWith(
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color:
              selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          size: 26,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.secondaryContainer,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: scheme.inversePrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
      valueIndicatorShape: const DropSliderValueIndicatorShape(),
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      linearMinHeight: 6,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
  );
}

class ReadingPalette {
  const ReadingPalette({
    required this.background,
    required this.foreground,
    required this.muted,
    required this.accent,
  });

  final Color background;
  final Color foreground;
  final Color muted;
  final Color accent;
}

ReadingPalette resolveReadingPalette({
  required ReadingTone tone,
  required Brightness brightness,
  required ColorScheme scheme,
}) {
  switch (tone) {
    case ReadingTone.paper:
      return const ReadingPalette(
        background: Color(0xFFFBF6EC),
        foreground: Color(0xFF2A2620),
        muted: Color(0xFF665D50),
        accent: Color(0xFF0F766E),
      );
    case ReadingTone.warm:
      return const ReadingPalette(
        background: Color(0xFFF6E4C8),
        foreground: Color(0xFF3A2A18),
        muted: Color(0xFF725638),
        accent: Color(0xFF9A3412),
      );
    case ReadingTone.night:
      return const ReadingPalette(
        background: Color(0xFF10161D),
        foreground: Color(0xFFDDE5EC),
        muted: Color(0xFFA3AFBA),
        accent: Color(0xFF5EEAD4),
      );
    case ReadingTone.auto:
      if (brightness == Brightness.dark) {
        return ReadingPalette(
          background: const Color(0xFF14191F),
          foreground: const Color(0xFFE4E8EC),
          muted: const Color(0xFFA6B0B9),
          accent: scheme.primary,
        );
      }
      return ReadingPalette(
        background: const Color(0xFFFDFBF6),
        foreground: const Color(0xFF1F211F),
        muted: const Color(0xFF585D58),
        accent: scheme.primary,
      );
  }
}
