import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Light and dark themes built from the palette in [AppColors].
///
/// Mapping to Material roles:
/// - primary = dark blue (text buttons, icons, calendar, active tab).
/// - FilledButton / FAB / progress = orange with dark-blue text: the
///   approved "botón principal" (white on orange fails contrast).
/// - tertiary = orange that is safe as text/icon (records, highlights).
/// - tertiaryContainer = lime, for records (dark-blue text on top).
abstract final class AppTheme {
  static final light = _build(_lightScheme);
  static final dark = _build(_darkScheme);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.azulOscuro,
    onPrimary: AppColors.blanco,
    primaryContainer: AppColors.grisAzulado,
    onPrimaryContainer: AppColors.azulOscuro,
    secondary: AppColors.azulOscuro,
    onSecondary: AppColors.blanco,
    // Selected tab, segmented buttons, selected chips.
    secondaryContainer: AppColors.azulOscuro,
    onSecondaryContainer: AppColors.blanco,
    tertiary: AppColors.naranjaTexto,
    onTertiary: AppColors.blanco,
    tertiaryContainer: AppColors.lima,
    onTertiaryContainer: AppColors.azulOscuro,
    error: Color(0xFFBA1A1A),
    onError: AppColors.blanco,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: AppColors.blanco,
    onSurface: AppColors.azulOscuro,
    onSurfaceVariant: AppColors.textoSecundario,
    surfaceContainerLowest: AppColors.blanco,
    surfaceContainerLow: AppColors.grisAzulado,
    surfaceContainer: AppColors.grisAzulado,
    surfaceContainerHigh: AppColors.grisAzulado,
    surfaceContainerHighest: AppColors.grisAzulado,
    outline: AppColors.textoSecundario,
    outlineVariant: Color(0xFFD5DBE6),
    inverseSurface: AppColors.azulOscuro,
    onInverseSurface: AppColors.blanco,
    inversePrimary: AppColors.naranja,
    surfaceTint: Colors.transparent,
  );

  /// Dark mode (the app follows the system): dark-blue background,
  /// #1A2B52 surfaces, white text.
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.blanco,
    onPrimary: AppColors.azulOscuro,
    primaryContainer: AppColors.superficieOscura,
    onPrimaryContainer: AppColors.blanco,
    secondary: AppColors.blanco,
    onSecondary: AppColors.azulOscuro,
    secondaryContainer: AppColors.naranja,
    onSecondaryContainer: AppColors.azulOscuro,
    // Orange on dark blue meets contrast (5.3:1).
    tertiary: AppColors.naranja,
    onTertiary: AppColors.azulOscuro,
    tertiaryContainer: AppColors.lima,
    onTertiaryContainer: AppColors.azulOscuro,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.azulOscuro,
    onSurface: AppColors.blanco,
    onSurfaceVariant: Color(0xFFB9C2D6),
    surfaceContainerLowest: AppColors.azulOscuro,
    surfaceContainerLow: AppColors.superficieOscura,
    surfaceContainer: AppColors.superficieOscura,
    surfaceContainerHigh: AppColors.superficieOscura,
    surfaceContainerHighest: AppColors.superficieOscura,
    outline: Color(0xFF8D97AD),
    outlineVariant: Color(0xFF34446B),
    inverseSurface: AppColors.blanco,
    onInverseSurface: AppColors.azulOscuro,
    inversePrimary: AppColors.azulOscuro,
    surfaceTint: Colors.transparent,
  );

  /// "Botón terciario": light grey-blue with dark-blue text. For tonal
  /// buttons (the theme above paints every FilledButton orange).
  static ButtonStyle tertiaryButton(ColorScheme scheme) =>
      FilledButton.styleFrom(
        backgroundColor: scheme.surfaceContainerHighest,
        foregroundColor: scheme.onSurface,
        iconColor: scheme.onSurface,
      );

  /// "Botón secundario": dark blue with white text (white with dark blue in
  /// dark mode). For buttons on a grey-blue card.
  static ButtonStyle secondaryButton(ColorScheme scheme) =>
      FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        iconColor: scheme.onPrimary,
      );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme);

    /// Orange with dark-blue text when enabled; disabled keeps the theme's
    /// grey look (null = default).
    WidgetStateProperty<Color?> accent(Color color) =>
        WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? null : color,
        );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      // Big touch targets: easier to use with sweaty hands at the gym.
      // Start from the theme's own text style so the font is kept.
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: base.textTheme.labelLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ).copyWith(
              backgroundColor: accent(AppColors.naranja),
              foregroundColor: accent(AppColors.azulOscuro),
              iconColor: accent(AppColors.azulOscuro),
            ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.naranja,
        foregroundColor: AppColors.azulOscuro,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.naranja,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
      ),
    );
  }
}
