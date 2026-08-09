import 'package:flutter/material.dart';

ThemeData themeData = ThemeData(
  fontFamily: 'Roboto mono',
  primaryColor: Color(0xFF3F7D58),
  colorScheme: ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3F7D58),
    onPrimary: Color(0xFFF7F7F7),
    secondary: Color(0xFFEC5228),
    onSecondary: Color(0xFFF7F7F7),
    error: Color(0xFFBF3A16),
    onError: Color(0xFFF7F7F7),
    surface: Color(0xFFEFEFEF),
    onSurface: Color(0xFF0A150F),
  ),
  scaffoldBackgroundColor: Color(0xFFEFEFEF),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: Color(0xFFEF9651),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: Color(0xFF3F7D58),
      padding: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(12),
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      side: BorderSide(color: Color(0xFF3F7D58), width: 2),
      padding: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Color(0xFF3F7D58), width: 2),
        borderRadius: BorderRadiusGeometry.circular(12),
      ),
    ),
  ),
);
