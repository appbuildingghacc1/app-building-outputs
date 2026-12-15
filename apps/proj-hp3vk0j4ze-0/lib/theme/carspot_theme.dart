import 'package:flutter/material.dart';

@immutable
class CarSpotColors extends ThemeExtension<CarSpotColors> {
  const CarSpotColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.mapSurface,
    required this.mapRoad,
    required this.mapRoadEdge,
    required this.mapBlock,
    required this.mapPark,
    required this.mapWater,
  });

  factory CarSpotColors.fromScheme(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const CarSpotColors(
        success: Color(0xFF7CDB8A),
        successContainer: Color(0xFF123D1B),
        onSuccessContainer: Color(0xFFC9F5CE),
        mapSurface: Color(0xFF14282A),
        mapRoad: Color(0xFF2A4447),
        mapRoadEdge: Color(0xFF0D1D1F),
        mapBlock: Color(0xFF1C3437),
        mapPark: Color(0xFF1F4A35),
        mapWater: Color(0xFF1D3D57),
      );
    }
    return const CarSpotColors(
      success: Color(0xFF2E7D32),
      successContainer: Color(0xFFC6EFCB),
      onSuccessContainer: Color(0xFF08340F),
      mapSurface: Color(0xFFE9F1EC),
      mapRoad: Color(0xFFFFFFFF),
      mapRoadEdge: Color(0xFFD0DDD5),
      mapBlock: Color(0xFFDCE8E1),
      mapPark: Color(0xFFBCE1C4),
      mapWater: Color(0xFFB7D8EC),
    );
  }

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color mapSurface;
  final Color mapRoad;
  final Color mapRoadEdge;
  final Color mapBlock;
  final Color mapPark;
  final Color mapWater;

  static CarSpotColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<CarSpotColors>() ??
        CarSpotColors.fromScheme(theme.brightness);
  }

  @override
  CarSpotColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? mapSurface,
    Color? mapRoad,
    Color? mapRoadEdge,
    Color? mapBlock,
    Color? mapPark,
    Color? mapWater,
  }) {
    return CarSpotColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      mapSurface: mapSurface ?? this.mapSurface,
      mapRoad: mapRoad ?? this.mapRoad,
      mapRoadEdge: mapRoadEdge ?? this.mapRoadEdge,
      mapBlock: mapBlock ?? this.mapBlock,
      mapPark: mapPark ?? this.mapPark,
      mapWater: mapWater ?? this.mapWater,
    );
  }

  @override
  CarSpotColors lerp(covariant CarSpotColors? other, double t) {
    if (other == null) {
      return this;
    }
    return CarSpotColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      mapSurface: Color.lerp(mapSurface, other.mapSurface, t)!,
      mapRoad: Color.lerp(mapRoad, other.mapRoad, t)!,
      mapRoadEdge: Color.lerp(mapRoadEdge, other.mapRoadEdge, t)!,
      mapBlock: Color.lerp(mapBlock, other.mapBlock, t)!,
      mapPark: Color.lerp(mapPark, other.mapPark, t)!,
      mapWater: Color.lerp(mapWater, other.mapWater, t)!,
    );
  }
}

ThemeData buildCarSpotTheme(Brightness brightness) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF006D77),
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.expressive,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
  );
  final textTheme = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.4),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.4),
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: colorScheme.outlineVariant),
  );

  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    extensions: <ThemeExtension<dynamic>>[
      CarSpotColors.fromScheme(brightness),
    ],
    appBarTheme: AppBarThemeData(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle:
          textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colorScheme.secondaryContainer,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return base.textTheme.labelMedium?.copyWith(
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color:
              selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
        );
      }),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: colorScheme.outlineVariant),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onInverseSurface,
      ),
      actionTextColor: colorScheme.inversePrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      modalBackgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.surfaceContainerHighest,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(8),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder.copyWith(borderSide: BorderSide.none),
      enabledBorder: inputBorder.copyWith(borderSide: BorderSide.none),
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(
        color: colorScheme.onInverseSurface,
        fontSize: 12,
      ),
    ),
  );
}
