import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const palette = FinimoPalette.dark;
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: palette.canvasBase,
      colorScheme: ColorScheme.dark(
        surface: palette.canvasBase,
        onSurface: palette.textPrimary,
        primary: palette.primaryFixed,
        onPrimary: palette.onPrimaryFixed,
        secondary: palette.secondary,
        error: palette.dangerCoral,
      ),
      dividerColor: palette.ghostBorder,
      extensions: const [palette],
    );
  }

  static ThemeData get lightTheme {
    const palette = FinimoPalette.light;
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: palette.canvasBase,
      colorScheme: ColorScheme.light(
        surface: palette.canvasBase,
        onSurface: palette.textPrimary,
        primary: palette.primaryFixed,
        onPrimary: palette.onPrimaryFixed,
        secondary: palette.secondary,
        error: palette.dangerCoral,
      ),
      dividerColor: palette.ghostBorder,
      extensions: const [palette],
    );
  }
}
