import 'package:flutter/material.dart';

class AppShadow {
  AppShadow._();
  static const List<BoxShadow> xs = [
    BoxShadow(
      blurRadius: 0,
      spreadRadius: 0,
      offset: Offset(1, 2),
      color: Color(0xFF0A150F),
    ),
  ];
  static const List<BoxShadow> sm = [
    BoxShadow(
      blurRadius: 0,
      spreadRadius: 0,
      offset: Offset(2, 2),
      color: Color(0xFF0A150F),
    ),
  ];
  static const List<BoxShadow> md = [
    BoxShadow(
      blurRadius: 0,
      spreadRadius: 0,
      offset: Offset(2, 4),
      color: Color(0xFF0A150F),
    ),
  ];
}

class TextStyles {
  TextStyles._();
  static const TextStyle logo = TextStyle(
    fontSize: 36,
    fontFamily: 'Rubik mono one',
    color: Color(0xFF0A150F),
  );
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontFamily: 'Rubik mono one',
    color: Color(0xFF0A150F),
  );
  static const TextStyle h2 = TextStyle(
    fontSize: 20,
    fontFamily: 'Rubik mono one',
    color: Color(0xFF0A150F),
  );
  static const TextStyle h3 = TextStyle(
    fontSize: 16,
    fontFamily: 'Rubik mono one',
    color: Color(0xFF0A150F),
  );
  static const TextStyle h4 = TextStyle(fontSize: 16);
  static const TextStyle body = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Color(0xFF0A150F),
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Color(0xFF0A150F),
  );
  static const TextStyle placeholder = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Color(0xFF6A7B76),
  );
}

class AppBorders {
  AppBorders._();

  static BoxBorder full = Border.all(width: 2, color: Color(0xFF0A150F));
  static BorderSide side = BorderSide(width: 2, color: Color(0xFF0A150F));
}

class AppRadiusFull {}
