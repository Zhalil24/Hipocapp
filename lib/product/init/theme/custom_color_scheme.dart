import 'package:flutter/material.dart';

/// Project colors. Text and icon colors keep at least 4.5:1 contrast on the surface they are used on.
final class CustomColorScheme {
  CustomColorScheme._();

  /// Violet to navy, for panels with white text. The same in both themes.
  static const brandGradient = [Color(0xFF6613F7), Color(0xFF2B4560)];

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,

    // Buttons, links, selected items
    primary: Color(0xFF6613F7),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFEDE4FF),
    onPrimaryContainer: Color(0xFF2A0A66),

    secondary: Color(0xFF2B4560),
    onSecondary: Colors.white,
    // Tonal buttons, selected segments
    secondaryContainer: Color(0xFFE9E2FA),
    onSecondaryContainer: Color(0xFF2A0A66),

    // Warnings
    tertiary: Color(0xFFFFD700),
    onTertiary: Colors.black,
    tertiaryContainer: Color(0xFFFFE57F),
    onTertiaryContainer: Colors.black,

    error: Color(0xFFC62828),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF5C0A0A),

    // Pages and cards; the containers get darker step by step
    surface: Colors.white,
    onSurface: Color(0xFF17151C),
    onSurfaceVariant: Color(0xFF625F6B),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFAF9FC),
    surfaceContainer: Color(0xFFF6F4FA),
    surfaceContainerHigh: Color(0xFFF1EEF7),
    surfaceContainerHighest: Color(0xFFEAE7F1),

    outline: Color(0xFFBDBAC6),
    outlineVariant: Color(0xFFE2DFE9),
    shadow: Colors.black45,
    scrim: Colors.black54,

    // Snack bars
    inverseSurface: Color(0xFF2B2833),
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFFB9A2FF),
    surfaceTint: Colors.transparent,
  );

  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,

    // Light violet: readable as text on the dark pages and as a button with dark text
    primary: Color(0xFFB9A2FF),
    onPrimary: Color(0xFF1B0B45),
    primaryContainer: Color(0xFF3B2A6B),
    onPrimaryContainer: Color(0xFFE9DFFF),

    secondary: Color(0xFF9FB3C8),
    onSecondary: Color(0xFF0F1B28),
    secondaryContainer: Color(0xFF3A3352),
    onSecondaryContainer: Color(0xFFE9DFFF),

    tertiary: Color(0xFFFFD54F),
    onTertiary: Colors.black,
    tertiaryContainer: Color(0xFF4A3B00),
    onTertiaryContainer: Color(0xFFFFE08A),

    error: Color(0xFFFF8A80),
    onError: Color(0xFF3B0000),
    errorContainer: Color(0xFF5C1A1A),
    onErrorContainer: Color(0xFFFFDAD6),

    // Pages are the darkest; cards and menus get lighter step by step
    surface: Color(0xFF111016),
    onSurface: Color(0xFFF2F0F7),
    onSurfaceVariant: Color(0xFFB8B5C4),
    surfaceContainerLowest: Color(0xFF0C0B10),
    surfaceContainerLow: Color(0xFF17161D),
    surfaceContainer: Color(0xFF1C1A23),
    surfaceContainerHigh: Color(0xFF23212B),
    surfaceContainerHighest: Color(0xFF2C2A36),

    outline: Color(0xFF6F6C7B),
    outlineVariant: Color(0xFF35323F),
    shadow: Colors.black,
    scrim: Colors.black87,

    inverseSurface: Color(0xFFE8E5F0),
    onInverseSurface: Color(0xFF1C1A23),
    inversePrimary: Color(0xFF6613F7),
    surfaceTint: Colors.transparent,
  );
}
