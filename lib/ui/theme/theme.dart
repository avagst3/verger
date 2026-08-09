import 'package:flutter/material.dart';
import 'package:verger/ui/theme/color_extention.dart';

ThemeData themeData = ThemeData(
  fontFamily: 'Roboto mono',
  primaryColor: Color(0xFF14A850),
  colorScheme: ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF14A850),
    onPrimary: Color(0xFF0A150F),
    secondary: Color(0xFFF0CA36),
    secondaryContainer: Color(0xFFE67E22),
    onSecondary: Color(0xFF0A150F),
    error: Color(0xFFC75C70),
    tertiary: Color(0xFFFF80BF),
    tertiaryContainer: Color(0xFF1ABC9C),
    onError: Color(0xFF0A150F),
    surface: Color(0xFFEDEDE8),
    onSurface: Color(0xFF0A150F),
  ),
  extensions: <ThemeExtension<dynamic>>[
    VergerColors(
      info: Color(0xFF45A6C4),
      success: Color(0xFFA4D17A),
      warning: Color(0xFFD6B23B),
      placeholder: Color(0xFFF8F8F6),
      onPlaceholder: Color(0xFF6A7B76),
    ),
  ],
  scaffoldBackgroundColor: Color(0xFFEDEDE8),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: Color(0xFFF0CA36),
  ),
);
