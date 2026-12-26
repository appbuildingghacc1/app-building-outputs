import 'package:flutter/material.dart';

import 'models.dart';

@immutable
class MujazPalette {
  const MujazPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.warningSoft,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.outline,
    required this.outlineVariant,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroAccent,
    required this.onHeroAccent,
    required this.cardShadow,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.inversePrimary,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color warningSoft;
  final Color onWarning;
  final Color error;
  final Color onError;
  final Color outline;
  final Color outlineVariant;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color onHeroMuted;
  final Color heroAccent;
  final Color onHeroAccent;
  final Color cardShadow;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color inversePrimary;

  static const MujazPalette light = MujazPalette(
    background: Color(0xFFF6F0E4),
    surface: Color(0xFFFFFCF6),
    surfaceRaised: Color(0xFFFFFDF9),
    surfaceVariant: Color(0xFFECE5D8),
    onSurface: Color(0xFF1D1B17),
    onSurfaceVariant: Color(0xFF5B554B),
    primary: Color(0xFF0F5B4A),
    onPrimary: Color(0xFFFFF8EC),
    primaryContainer: Color(0xFFD9EDE6),
    onPrimaryContainer: Color(0xFF0B3D32),
    accent: Color(0xFFA64B06),
    onAccent: Color(0xFFFFF8EC),
    accentSoft: Color(0xFFF4E5CF),
    success: Color(0xFF2F7D5C),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFF8A5300),
    warningSoft: Color(0xFFF8E7CC),
    onWarning: Color(0xFF4D2D00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    outline: Color(0xFF9C8F7C),
    outlineVariant: Color(0xFFE4DCCD),
    heroStart: Color(0xFF145F4E),
    heroEnd: Color(0xFF0A3E34),
    onHero: Color(0xFFFFF8EC),
    onHeroMuted: Color(0xFFDCEBE4),
    heroAccent: Color(0xFFF4B566),
    onHeroAccent: Color(0xFF382000),
    cardShadow: Color(0xFF4A3A20),
    inverseSurface: Color(0xFF2B2A26),
    onInverseSurface: Color(0xFFF8F2E8),
    inversePrimary: Color(0xFFF4B566),
  );

  static const MujazPalette dark = MujazPalette(
    background: Color(0xFF0F1412),
    surface: Color(0xFF18201D),
    surfaceRaised: Color(0xFF1F2925),
    surfaceVariant: Color(0xFF26312C),
    onSurface: Color(0xFFF4EFE6),
    onSurfaceVariant: Color(0xFFB9C2BB),
    primary: Color(0xFF74D3B9),
    onPrimary: Color(0xFF05261E),
    primaryContainer: Color(0xFF1D4B3F),
    onPrimaryContainer: Color(0xFFC8F5E7),
    accent: Color(0xFFF2B36B),
    onAccent: Color(0xFF3A2200),
    accentSoft: Color(0xFF33281A),
    success: Color(0xFF7DD6A8),
    onSuccess: Color(0xFF06301F),
    warning: Color(0xFFF2C46B),
    warningSoft: Color(0xFF3B2E17),
    onWarning: Color(0xFFFFE3B5),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    outline: Color(0xFF89968F),
    outlineVariant: Color(0xFF2E3A35),
    heroStart: Color(0xFF1C5144),
    heroEnd: Color(0xFF0E2D26),
    onHero: Color(0xFFFFF8EC),
    onHeroMuted: Color(0xFFC6DDD5),
    heroAccent: Color(0xFFF4B566),
    onHeroAccent: Color(0xFF382000),
    cardShadow: Color(0xFF000000),
    inverseSurface: Color(0xFFEAE4D9),
    onInverseSurface: Color(0xFF1D1B17),
    inversePrimary: Color(0xFF0F5B4A),
  );

  static MujazPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

@immutable
class CategoryStyle {
  const CategoryStyle({
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final IconData icon;

  static CategoryStyle of(BuildContext context, NewsCategory category) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    switch (category) {
      case NewsCategory.general:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF2B2A24) : const Color(0xFFE9E2D4),
          foreground:
              isDark ? const Color(0xFFE9DFC8) : const Color(0xFF40372B),
          icon: Icons.article_rounded,
        );
      case NewsCategory.world:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF173A33) : const Color(0xFFDCEBE6),
          foreground:
              isDark ? const Color(0xFFA9E5D5) : const Color(0xFF0E4F41),
          icon: Icons.public_rounded,
        );
      case NewsCategory.business:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF3D2E18) : const Color(0xFFF8E6CB),
          foreground:
              isDark ? const Color(0xFFF5CD92) : const Color(0xFF6B4310),
          icon: Icons.trending_up_rounded,
        );
      case NewsCategory.tech:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF262B52) : const Color(0xFFE3E4F5),
          foreground:
              isDark ? const Color(0xFFC7CCFF) : const Color(0xFF2E3575),
          icon: Icons.memory_rounded,
        );
      case NewsCategory.sport:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF213A22) : const Color(0xFFE2EEDB),
          foreground:
              isDark ? const Color(0xFFB4E0AD) : const Color(0xFF2B5A2A),
          icon: Icons.sports_soccer_rounded,
        );
      case NewsCategory.culture:
        return CategoryStyle(
          background:
              isDark ? const Color(0xFF3E2237) : const Color(0xFFF2DFEA),
          foreground:
              isDark ? const Color(0xFFF1BFE0) : const Color(0xFF6A2C55),
          icon: Icons.auto_stories_rounded,
        );
    }
  }
}

class AppMotion {
  static const SpringDescription snappy = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 28,
  );

  static const SpringDescription gentle = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 26,
  );

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 360);
}

class AppTheme {
  static ThemeData light() => _build(MujazPalette.light, Brightness.light);

  static ThemeData dark() => _build(MujazPalette.dark, Brightness.dark);

  static ThemeData _build(MujazPalette p, Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: p.accentSoft,
      onSecondaryContainer: p.onSurface,
      tertiary: p.heroStart,
      onTertiary: p.onHero,
      error: p.error,
      onError: p.onError,
      surface: p.surface,
      onSurface: p.onSurface,
      onSurfaceVariant: p.onSurfaceVariant,
      surfaceTint: Colors.transparent,
      outline: p.outline,
      outlineVariant: p.outlineVariant,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.inverseSurface,
      onInverseSurface: p.onInverseSurface,
      inversePrimary: p.inversePrimary,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceRaised,
      surfaceContainerHighest: p.surfaceVariant,
    );

    final TextTheme textTheme = _textTheme(p);
    final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: p.onSurfaceVariant, size: 24),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(
        color: p.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.22),
        selectionHandleColor: p.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceVariant,
          disabledForegroundColor: p.onSurfaceVariant,
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: buttonShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.primary,
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: buttonShape,
          side: BorderSide(color: p.outlineVariant, width: 1.2),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.onSurface,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: p.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.inverseSurface,
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: p.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: p.inversePrimary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return states.contains(WidgetState.selected)
              ? p.onPrimary
              : p.surface;
        }),
        trackColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return states.contains(WidgetState.selected)
              ? p.primary
              : p.surfaceVariant;
        }),
        trackOutlineColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return states.contains(WidgetState.selected)
              ? Colors.transparent
              : p.outline;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll<double>(1.2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.outlineVariant,
        circularTrackColor: Colors.transparent,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 500),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: p.inverseSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: TextStyle(
          color: p.onInverseSurface,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      ),
    );
  }

  static TextTheme _textTheme(MujazPalette p) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: p.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: p.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.3,
        color: p.onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.3,
        color: p.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: p.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: p.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: p.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: p.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: p.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: p.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: p.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: p.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: p.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: p.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: p.onSurfaceVariant,
      ),
    );
  }
}
