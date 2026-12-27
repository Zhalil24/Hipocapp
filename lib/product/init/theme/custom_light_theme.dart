import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hipocapp/product/init/theme/custom_color_scheme.dart';
import 'package:hipocapp/product/init/theme/custom_page_transitions_theme.dart';
import 'package:hipocapp/product/init/theme/custom_theme.dart';

final class CustomLightTheme implements CustomTheme {
  static const _colors = CustomColorScheme.lightColorScheme;

  @override
  ThemeData get themedata => ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.roboto().fontFamily,
        listTileTheme: ListTileThemeData(textColor: _colors.onSurface),
        colorScheme: _colors,
        pageTransitionsTheme: CustomPageTransitionsTheme.data,
        scaffoldBackgroundColor: _colors.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: _colors.primary,
          foregroundColor: _colors.onPrimary,
          titleTextStyle: TextStyle(color: _colors.onPrimary, fontSize: 20),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: _colors.primary,
          foregroundColor: _colors.onPrimary,
        ),
        drawerTheme: DrawerThemeData(backgroundColor: _colors.surface),
        cardTheme: CardThemeData(color: _colors.surface),
        textTheme: GoogleFonts.robotoTextTheme().apply(
          bodyColor: _colors.onSurface,
          displayColor: _colors.onSurface,
          decorationColor: _colors.onSurface,
        ),
      );

  @override
  final FloatingActionButtonThemeData floatingActionButtonThemeData = const FloatingActionButtonThemeData();
}
