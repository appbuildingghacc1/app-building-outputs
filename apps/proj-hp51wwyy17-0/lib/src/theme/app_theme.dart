import 'package:flutter/material.dart';

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadii {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 28;
}

class AppTheme {
  static const Color _pine = Color(0xFF2F5D50);
  static const Color _terracotta = Color(0xFF9A5626);

  static const List<Color> _lightAccents = [
    Color(0xFF2F5D50),
    Color(0xFF9A5626),
    Color(0xFF6E6224),
    Color(0xFF425E7A),
  ];

  static const List<Color> _darkAccents = [
    Color(0xFF9AD3BD),
    Color(0xFFF0B58A),
    Color(0xFFD8C47A),
    Color(0xFFA9C4E2),
  ];

  static Color accentFor(BuildContext context, String id) {
    final palette =
        Theme.of(context).brightness == Brightness.dark ? _darkAccents : _lightAccents;
    var sum = 0;
    for (final unit in id.codeUnits) {
      sum += unit;
    }
    return palette[sum % palette.length];
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _pine,
      brightness: Brightness.light,
    ).copyWith(
      primary: _pine,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD8EAE1),
      onPrimaryContainer: const Color(0xFF0E231C),
      secondary: _terracotta,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFF7E0D0),
      onSecondaryContainer: const Color(0xFF34180A),
      tertiary: const Color(0xFF5B6B3F),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFE4E9D3),
      onTertiaryContainer: const Color(0xFF1E2610),
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: const Color(0xFFF9DEDC),
      onErrorContainer: const Color(0xFF410E0B),
      surface: const Color(0xFFFBF8F1),
      onSurface: const Color(0xFF211F19),
      onSurfaceVariant: const Color(0xFF5C574B),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF7F3EA),
      surfaceContainer: const Color(0xFFF2EEE4),
      surfaceContainerHigh: const Color(0xFFECE8DD),
      surfaceContainerHighest: const Color(0xFFE6E1D6),
      outline: const Color(0xFF7A7568),
      outlineVariant: const Color(0xFFD8D2C4),
      inverseSurface: const Color(0xFF322F28),
      onInverseSurface: const Color(0xFFF5F1E6),
      inversePrimary: const Color(0xFF9AD3BD),
    );
    return _build(
      scheme: scheme,
      scaffold: const Color(0xFFF4F0E6),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _pine,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF9AD3BD),
      onPrimary: const Color(0xFF0B2A21),
      primaryContainer: const Color(0xFF234B3E),
      onPrimaryContainer: const Color(0xFFC9E9DA),
      secondary: const Color(0xFFF0B58A),
      onSecondary: const Color(0xFF3D1E0C),
      secondaryContainer: const Color(0xFF5A3420),
      onSecondaryContainer: const Color(0xFFFFDCC4),
      tertiary: const Color(0xFFC4CEA2),
      onTertiary: const Color(0xFF2D3517),
      tertiaryContainer: const Color(0xFF434C2A),
      onTertiaryContainer: const Color(0xFFE0E9C4),
      error: const Color(0xFFF2B8B5),
      onError: const Color(0xFF601410),
      errorContainer: const Color(0xFF8C1D18),
      onErrorContainer: const Color(0xFFF9DEDC),
      surface: const Color(0xFF191813),
      onSurface: const Color(0xFFF0ECE2),
      onSurfaceVariant: const Color(0xFFC2BCAE),
      surfaceContainerLowest: const Color(0xFF100F0B),
      surfaceContainerLow: const Color(0xFF1D1B16),
      surfaceContainer: const Color(0xFF211F19),
      surfaceContainerHigh: const Color(0xFF2A2821),
      surfaceContainerHighest: const Color(0xFF34312A),
      outline: const Color(0xFF928C7E),
      outlineVariant: const Color(0xFF47443B),
      inverseSurface: const Color(0xFFF0ECE2),
      onInverseSurface: const Color(0xFF322F28),
      inversePrimary: const Color(0xFF2F5D50),
    );
    return _build(
      scheme: scheme,
      scaffold: const Color(0xFF12110C),
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color scaffold,
  }) {
    final text = _textTheme(scheme.onSurface, scheme.onSurfaceVariant);
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: text,
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          iconSize: 24,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle:
            text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
        contentTextStyle:
            text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
    );
  }

  static TextTheme _textTheme(Color onSurface, Color onSurfaceVariant) {
    final base = TextTheme(
      displaySmall: const TextStyle(
        fontSize: 32,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      headlineMedium: const TextStyle(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      headlineSmall: const TextStyle(
        fontSize: 23,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleLarge: const TextStyle(
        fontSize: 19,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: const TextStyle(
        fontSize: 14.5,
        height: 1.3,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14.5,
        height: 1.55,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: const TextStyle(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: const TextStyle(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: const TextStyle(
        fontSize: 12.5,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: const TextStyle(
        fontSize: 11.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
    return base
        .apply(bodyColor: onSurface, displayColor: onSurface)
        .copyWith(
          bodySmall: base.bodySmall?.copyWith(color: onSurfaceVariant),
          labelMedium: base.labelMedium?.copyWith(color: onSurfaceVariant),
          labelSmall: base.labelSmall?.copyWith(color: onSurfaceVariant),
        );
  }
}
