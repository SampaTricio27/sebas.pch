import 'package:material_ui/material_ui.dart';

/// Light and dark themes generated from a single seed color.
/// Change [_seed] to change the whole palette of the app.
abstract final class AppTheme {
  static const _seed = Color(0xFF2E7D32);

  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      ),
    );
    return base.copyWith(
      // Big touch targets: easier to use with sweaty hands at the gym.
      // Start from the theme's own text style so the font is kept.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: base.textTheme.labelLarge?.copyWith(fontSize: 18),
        ),
      ),
    );
  }
}
