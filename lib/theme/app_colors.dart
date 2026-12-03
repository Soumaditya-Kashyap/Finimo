import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Canvas & Surfaces
  static const Color canvasBase = Color(0xFF0A0A0C);
  static const Color surface01 = Color(0xFF141418);
  static const Color surface02 = Color(0xFF1C1C22);
  static const Color surface03 = Color(0xFF24242C);
  static const Color purpleSubtle = Color(0xFF1F162B);

  // Accents
  static const Color primaryFixed = Color(0xFFC3F400); // Electric Lime
  static const Color secondary = Color(0xFFE9B3FF); // Vivid Light Purple
  static const Color secondaryContainer = Color(0xFF7D01B1); // Deep Neon Purple
  static const Color tertiaryFixed = Color(0xFF63F7FF); // Cyber Cyan
  static const Color tertiaryFixedDim = Color(0xFF00DCE5);
  static const Color onTertiaryContainer = Color(0xFF007075);
  static const Color dangerCoral = Color(0xFFFF453A); // Coral Outflow

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color ghostBorder = Color(0x14FFFFFF); // rgba(255, 255, 255, 0.08)

  /// Returns the theme-aware [FinimoPalette] for the current [BuildContext].
  static FinimoPalette of(BuildContext context) {
    return Theme.of(context).extension<FinimoPalette>() ??
        (Theme.of(context).brightness == Brightness.light
            ? FinimoPalette.light
            : FinimoPalette.dark);
  }

  /// High-contrast Lime color for text and icons on light or dark surfaces.
  static Color limeText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF4F7300)
        : primaryFixed;
  }
}

/// Theme-aware color tokens for FINIMO supporting both Dark (OLED) and Light (White) modes.
class FinimoPalette extends ThemeExtension<FinimoPalette> {
  final Color canvasBase;
  final Color surface01;
  final Color surface02;
  final Color surface03;
  final Color purpleSubtle;
  final Color primaryFixed;
  final Color onPrimaryFixed;
  final Color secondary;
  final Color secondaryContainer;
  final Color tertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiaryContainer;
  final Color dangerCoral;
  final Color textPrimary;
  final Color textMuted;
  final Color ghostBorder;

  const FinimoPalette({
    required this.canvasBase,
    required this.surface01,
    required this.surface02,
    required this.surface03,
    required this.purpleSubtle,
    required this.primaryFixed,
    required this.onPrimaryFixed,
    required this.secondary,
    required this.secondaryContainer,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryContainer,
    required this.dangerCoral,
    required this.textPrimary,
    required this.textMuted,
    required this.ghostBorder,
  });

  static const FinimoPalette dark = FinimoPalette(
    canvasBase: AppColors.canvasBase,
    surface01: AppColors.surface01,
    surface02: AppColors.surface02,
    surface03: AppColors.surface03,
    purpleSubtle: AppColors.purpleSubtle,
    primaryFixed: AppColors.primaryFixed,
    onPrimaryFixed: Color(0xFF0A0A0C),
    secondary: AppColors.secondary,
    secondaryContainer: AppColors.secondaryContainer,
    tertiaryFixed: AppColors.tertiaryFixed,
    tertiaryFixedDim: AppColors.tertiaryFixedDim,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    dangerCoral: AppColors.dangerCoral,
    textPrimary: AppColors.textPrimary,
    textMuted: AppColors.textMuted,
    ghostBorder: AppColors.ghostBorder,
  );

  static const FinimoPalette light = FinimoPalette(
    canvasBase: Color(0xFFFFFFFF),
    surface01: Color(0xFFF6F7F9),
    surface02: Color(0xFFECEEF2),
    surface03: Color(0xFFE0E3EA),
    purpleSubtle: Color(0xFFF3E8FF),
    primaryFixed: Color(0xFFC3F400),
    onPrimaryFixed: Color(0xFF111114),
    secondary: Color(0xFF7D01B1),
    secondaryContainer: Color(0xFFF3E8FF),
    tertiaryFixed: Color(0xFF63F7FF),
    tertiaryFixedDim: Color(0xFF00DCE5),
    onTertiaryContainer: Color(0xFFE0F7F8),
    dangerCoral: Color(0xFFD93025),
    textPrimary: Color(0xFF111114),
    textMuted: Color(0xFF646873),
    ghostBorder: Color(0x14000000),
  );

  @override
  FinimoPalette copyWith({
    Color? canvasBase,
    Color? surface01,
    Color? surface02,
    Color? surface03,
    Color? purpleSubtle,
    Color? primaryFixed,
    Color? onPrimaryFixed,
    Color? secondary,
    Color? secondaryContainer,
    Color? tertiaryFixed,
    Color? tertiaryFixedDim,
    Color? onTertiaryContainer,
    Color? dangerCoral,
    Color? textPrimary,
    Color? textMuted,
    Color? ghostBorder,
  }) {
    return FinimoPalette(
      canvasBase: canvasBase ?? this.canvasBase,
      surface01: surface01 ?? this.surface01,
      surface02: surface02 ?? this.surface02,
      surface03: surface03 ?? this.surface03,
      purpleSubtle: purpleSubtle ?? this.purpleSubtle,
      primaryFixed: primaryFixed ?? this.primaryFixed,
      onPrimaryFixed: onPrimaryFixed ?? this.onPrimaryFixed,
      secondary: secondary ?? this.secondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      tertiaryFixed: tertiaryFixed ?? this.tertiaryFixed,
      tertiaryFixedDim: tertiaryFixedDim ?? this.tertiaryFixedDim,
      onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
      dangerCoral: dangerCoral ?? this.dangerCoral,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      ghostBorder: ghostBorder ?? this.ghostBorder,
    );
  }

  @override
  FinimoPalette lerp(ThemeExtension<FinimoPalette>? other, double t) {
    if (other is! FinimoPalette) return this;
    return FinimoPalette(
      canvasBase: Color.lerp(canvasBase, other.canvasBase, t)!,
      surface01: Color.lerp(surface01, other.surface01, t)!,
      surface02: Color.lerp(surface02, other.surface02, t)!,
      surface03: Color.lerp(surface03, other.surface03, t)!,
      purpleSubtle: Color.lerp(purpleSubtle, other.purpleSubtle, t)!,
      primaryFixed: Color.lerp(primaryFixed, other.primaryFixed, t)!,
      onPrimaryFixed: Color.lerp(onPrimaryFixed, other.onPrimaryFixed, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      tertiaryFixed: Color.lerp(tertiaryFixed, other.tertiaryFixed, t)!,
      tertiaryFixedDim:
          Color.lerp(tertiaryFixedDim, other.tertiaryFixedDim, t)!,
      onTertiaryContainer:
          Color.lerp(onTertiaryContainer, other.onTertiaryContainer, t)!,
      dangerCoral: Color.lerp(dangerCoral, other.dangerCoral, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      ghostBorder: Color.lerp(ghostBorder, other.ghostBorder, t)!,
    );
  }
}
