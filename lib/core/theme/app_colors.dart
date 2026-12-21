import 'package:material_ui/material_ui.dart';

/// The app's palette (Biggie guide, section 3): white and dark blue, with
/// Biggie's orange as the ONLY accent, kept for what is tapped or
/// celebrated. Screens should use the theme (`Theme.of(context)`); these
/// constants are for the theme itself and for the few places that need a
/// specific token (e.g. the chart line).
abstract final class AppColors {
  /// Main background of every screen.
  static const blanco = Color(0xFFFFFFFF);

  /// Main color: text, titles, active navigation, featured cards.
  static const azulOscuro = Color(0xFF0F1E3D);

  /// Cards, sections and text fields.
  static const grisAzulado = Color(0xFFF1F4F9);

  /// Subtitles, labels and supporting text.
  static const textoSecundario = Color(0xFF55607A);

  /// Accent: main button, streak, progress. NEVER as text on white.
  static const naranja = Color(0xFFFF5A1F);

  /// Orange text or icon on white (meets contrast).
  static const naranjaTexto = Color(0xFFC2410C);

  /// Optional detail for records and achievements, always with dark-blue
  /// text on top.
  static const lima = Color(0xFFB8F04A);

  /// Dark mode surfaces (cards, sheets) on the dark-blue background.
  static const superficieOscura = Color(0xFF1A2B52);
}
