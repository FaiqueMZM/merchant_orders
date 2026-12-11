import 'package:material_ui/material_ui.dart';

/// Colours taken from the Figma style sheet.
class AppColors {
  AppColors._();

  static const Color primaryDark = Color(0xFF033D8C);
  static const Color primaryLight = Color(0xFF0598D1);
  static const Color background = Color(0xFFF9FCFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1B1B1F);
  static const Color textMuted = Color(0xFF6B6B70);
  static const Color hint = Color(0xFFB5B0B2);
  static const Color link = Color(0xFF6C8EEF);

  /// Dark blue (bottom-left) to light blue (top-right), as on the buttons.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [primaryDark, primaryLight],
  );
}
