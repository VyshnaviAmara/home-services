import 'package:flutter/material.dart';

/// Theme-aware semantic colors for light and dark mode.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.textPrimary,
    required this.textSecondary,
    required this.surface,
    required this.background,
    required this.border,
    required this.primaryLight,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Color surface;
  final Color background;
  final Color border;
  final Color primaryLight;

  static const light = AppSemanticColors(
    textPrimary: Color(0xFF1A1A2E),
    textSecondary: Color(0xFF6B7280),
    surface: Colors.white,
    background: Color(0xFFF8F9FC),
    border: Color(0xFFE5E7EB),
    primaryLight: Color(0xFFEDE7F8),
  );

  static const dark = AppSemanticColors(
    textPrimary: Colors.white,
    textSecondary: Color(0xFF9CA3AF),
    surface: Color(0xFF1E1E2E),
    background: Color(0xFF121218),
    border: Color(0xFF374151),
    primaryLight: Color(0xFF2A2045),
  );

  @override
  AppSemanticColors copyWith({
    Color? textPrimary,
    Color? textSecondary,
    Color? surface,
    Color? background,
    Color? border,
    Color? primaryLight,
  }) {
    return AppSemanticColors(
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      surface: surface ?? this.surface,
      background: background ?? this.background,
      border: border ?? this.border,
      primaryLight: primaryLight ?? this.primaryLight,
    );
  }

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      background: Color.lerp(background, other.background, t)!,
      border: Color.lerp(border, other.border, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
    );
  }
}

extension SemanticTheme on BuildContext {
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
