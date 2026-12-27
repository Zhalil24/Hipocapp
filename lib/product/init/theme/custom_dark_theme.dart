import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hipocapp/product/init/theme/custom_color_scheme.dart';
import 'package:hipocapp/product/init/theme/custom_page_transitions_theme.dart';
import 'package:hipocapp/product/init/theme/custom_theme.dart';

final class CustomDarkTheme implements CustomTheme {
  static const _colors = CustomColorScheme.darkColorScheme;

  @override
  ThemeData get themedata => ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.roboto().fontFamily,
        scaffoldBackgroundColor: _colors.surface,
        colorScheme: _colors,
        pageTransitionsTheme: CustomPageTransitionsTheme.data,
        appBarTheme: AppBarTheme(
          backgroundColor: _colors.surfaceContainer,
          foregroundColor: _colors.onSurface,
          titleTextStyle: TextStyle(color: _colors.onSurface, fontSize: 20),
        ),
        listTileTheme: ListTileThemeData(
          textColor: _colors.onSurface,
          iconColor: _colors.onSurfaceVariant,
        ),
        textTheme: GoogleFonts.robotoTextTheme().apply(
          bodyColor: _colors.onSurface,
          displayColor: _colors.onSurface,
          decorationColor: _colors.onSurface,
        ),
        cardTheme: CardThemeData(color: _colors.surfaceContainer),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: _colors.primary,
          foregroundColor: _colors.onPrimary,
        ),
        drawerTheme: DrawerThemeData(backgroundColor: _colors.surfaceContainerLow),
      );

  @override
  final FloatingActionButtonThemeData floatingActionButtonThemeData = const FloatingActionButtonThemeData();
}
