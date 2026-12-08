import 'package:flutter/material.dart';

class OomphPalette {
  static const ink = Color(0xFF14181F);
  static const paper = Color(0xFFFBF8F4);
  static const warm = Color(0xFFF2E9DF);
  static const coral = Color(0xFFB42318);
  static const coralSoft = Color(0xFFFFDAD4);
  static const teal = Color(0xFF0F766E);
  static const tealSoft = Color(0xFFCCFBF1);
  static const amber = Color(0xFF8A4B08);
  static const success = Color(0xFF16794C);
  static const darkSurface = Color(0xFF0B1220);
}

class OomphColors extends ThemeExtension<OomphColors> {
  const OomphColors({
    required this.heroGradient,
    required this.heroForeground,
    required this.success,
    required this.warning,
    required this.patternGradients,
  });

  final List<Color> heroGradient;
  final Color heroForeground;
  final Color success;
  final Color warning;
  final Map<String, List<Color>> patternGradients;

  static const light = OomphColors(
    heroGradient: [Color(0xFF1A2233), Color(0xFF8F1D14)],
    heroForeground: Colors.white,
    success: OomphPalette.success,
    warning: OomphPalette.amber,
    patternGradients: {
      'squat': [Color(0xFFFFDAD4), Color(0xFFFFF1E8)],
      'hinge': [Color(0xFFD7F5EE), Color(0xFFF0FBF7)],
      'lunge': [Color(0xFFFFE8C7), Color(0xFFFFF7EA)],
      'horizontal_push': [Color(0xFFDDE7FF), Color(0xFFF3F6FF)],
      'vertical_push': [Color(0xFFE6DBFF), Color(0xFFF7F2FF)],
      'horizontal_pull': [Color(0xFFD9F1E1), Color(0xFFF1FBF4)],
      'vertical_pull': [Color(0xFFCFF0F5), Color(0xFFEFFAFB)],
      'core': [Color(0xFFFFE1ED), Color(0xFFFFF3F7)],
      'carry': [Color(0xFFE9E2D4), Color(0xFFF8F4EC)],
      'cardio': [Color(0xFFFFE3D0), Color(0xFFFFF5ED)],
      'mobility': [Color(0xFFE3E8D3), Color(0xFFF5F8ED)],
    },
  );

  static const dark = OomphColors(
    heroGradient: [Color(0xFF182437), Color(0xFF5E1711)],
    heroForeground: Colors.white,
    success: Color(0xFF6EE7A8),
    warning: Color(0xFFF5C26B),
    patternGradients: {
      'squat': [Color(0xFF4A211D), Color(0xFF2A1917)],
      'hinge': [Color(0xFF123A33), Color(0xFF162624)],
      'lunge': [Color(0xFF402C12), Color(0xFF2A2117)],
      'horizontal_push': [Color(0xFF1B2A4A), Color(0xFF19202E)],
      'vertical_push': [Color(0xFF2D214A), Color(0xFF211C2E)],
      'horizontal_pull': [Color(0xFF173727), Color(0xFF172420)],
      'vertical_pull': [Color(0xFF12353A), Color(0xFF152427)],
      'core': [Color(0xFF452034), Color(0xFF2B1C25)],
      'carry': [Color(0xFF332D23), Color(0xFF24211C)],
      'cardio': [Color(0xFF432618), Color(0xFF2B211B)],
      'mobility': [Color(0xFF2D3320), Color(0xFF22251C)],
    },
  );

  @override
  ThemeExtension<OomphColors> copyWith({
    List<Color>? heroGradient,
    Color? heroForeground,
    Color? success,
    Color? warning,
    Map<String, List<Color>>? patternGradients,
  }) {
    return OomphColors(
      heroGradient: heroGradient ?? this.heroGradient,
      heroForeground: heroForeground ?? this.heroForeground,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      patternGradients: patternGradients ?? this.patternGradients,
    );
  }

  @override
  ThemeExtension<OomphColors> lerp(
    covariant ThemeExtension<OomphColors>? other,
    double t,
  ) {
    if (other is! OomphColors) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: OomphPalette.coral,
  onPrimary: Colors.white,
  primaryContainer: OomphPalette.coralSoft,
  onPrimaryContainer: Color(0xFF410002),
  secondary: OomphPalette.teal,
  onSecondary: Colors.white,
  secondaryContainer: OomphPalette.tealSoft,
  onSecondaryContainer: Color(0xFF00201C),
  tertiary: OomphPalette.amber,
  onTertiary: Colors.white,
  tertiaryContainer: Color(0xFFFFDDBB),
  onTertiaryContainer: Color(0xFF2D1600),
  error: Color(0xFFBA1A1A),
  onError: Colors.white,
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: OomphPalette.paper,
  onSurface: Color(0xFF1B1C1E),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFF5F0E9),
  surfaceContainer: Color(0xFFEFE9E1),
  surfaceContainerHigh: Color(0xFFE9E2D9),
  surfaceContainerHighest: Color(0xFFE2DBD2),
  onSurfaceVariant: Color(0xFF4A4540),
  outline: Color(0xFF7B7570),
  outlineVariant: Color(0xFFCDC5BC),
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: Color(0xFF303032),
  onInverseSurface: Color(0xFFF3F0EC),
  inversePrimary: Color(0xFFFFB4A8),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFFF8A75),
  onPrimary: Color(0xFF3D0A03),
  primaryContainer: Color(0xFF5A130D),
  onPrimaryContainer: Color(0xFFFFDAD4),
  secondary: Color(0xFF5EEAD4),
  onSecondary: Color(0xFF003731),
  secondaryContainer: Color(0xFF134E4A),
  onSecondaryContainer: Color(0xFFCCFBF1),
  tertiary: Color(0xFFF5C26B),
  onTertiary: Color(0xFF3B2600),
  tertiaryContainer: Color(0xFF5C3A00),
  onTertiaryContainer: Color(0xFFFFDDBB),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: OomphPalette.darkSurface,
  onSurface: Color(0xFFF4F1EC),
  surfaceContainerLowest: Color(0xFF070C14),
  surfaceContainerLow: Color(0xFF101826),
  surfaceContainer: Color(0xFF151F2E),
  surfaceContainerHigh: Color(0xFF1B2637),
  surfaceContainerHighest: Color(0xFF223044),
  onSurfaceVariant: Color(0xFFC9C3BB),
  outline: Color(0xFF938E87),
  outlineVariant: Color(0xFF454039),
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: Color(0xFFF4F1EC),
  onInverseSurface: Color(0xFF1B1C1E),
  inversePrimary: Color(0xFFB42318),
);

TextTheme _textTheme(TextTheme base) {
  TextStyle display(double size, FontWeight weight, double spacing) {
    return base.displayLarge!.copyWith(
      fontFamily: 'SpaceGrotesk',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: 1.02,
    );
  }

  return base.copyWith(
    displayLarge: display(46, FontWeight.w700, -1.8),
    displayMedium: display(38, FontWeight.w700, -1.3),
    displaySmall: display(32, FontWeight.w700, -1),
    headlineLarge: display(29, FontWeight.w700, -0.8),
    headlineMedium: display(25, FontWeight.w700, -0.6),
    headlineSmall: display(22, FontWeight.w700, -0.4),
    titleLarge: base.titleLarge!.copyWith(
      fontFamily: 'SpaceGrotesk',
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleMedium: base.titleMedium!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16,
    ),
    titleSmall: base.titleSmall!.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 14,
      letterSpacing: 0.2,
    ),
    bodyLarge: base.bodyLarge!.copyWith(fontSize: 16, height: 1.5),
    bodyMedium: base.bodyMedium!.copyWith(fontSize: 14.5, height: 1.45),
    bodySmall: base.bodySmall!.copyWith(fontSize: 13, height: 1.4),
    labelLarge: base.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
    ),
    labelMedium: base.labelMedium!.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    ),
  );
}

ThemeData buildOomphTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark ? _darkScheme : _lightScheme;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Manrope',
  );
  final textTheme = _textTheme(base.textTheme);

  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.65)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      labelStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.error),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          size: 24,
        );
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.7),
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      iconColor: scheme.onSurfaceVariant,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      showDragHandle: true,
    ),
    extensions: [
      isDark ? OomphColors.dark : OomphColors.light,
    ],
  );
}
