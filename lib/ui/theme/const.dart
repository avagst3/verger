import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:verger/ui/helpers/screen.dart';

TextStyle titleStyle(BuildContext context) => TextStyle(
  fontSize: Screen.getFontSize(32),
  color: Theme.of(context).colorScheme.primary,
  fontWeight: FontWeight.w600,
);

TextStyle labelStyle = TextStyle(
  fontSize: Screen.getFontSize(16),
  fontWeight: FontWeight.w600,
);

InputDecoration fieldStyle(String hintText) {
  return InputDecoration(
    contentPadding: EdgeInsets.symmetric(horizontal: 12),
    filled: true,
    fillColor: Color(0xFFE2E2E2),
    hintText: hintText,
    hintStyle: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xFF929292),
    ),
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(16),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFAFAFAF)),
      borderRadius: BorderRadius.circular(16),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF3F7D58), width: 2),
      borderRadius: BorderRadius.circular(16),
    ),
  );
}

InputDecoration passwordFieldStyle(
  String hintText,
  void Function()? onPressed,
  bool obscureText,
) {
  return InputDecoration(
    contentPadding: EdgeInsets.symmetric(
      horizontal: Screen.getVerticalSize(12),
    ),
    filled: true,
    fillColor: Color(0xFFE2E2E2),
    hintText: hintText,
    hintStyle: TextStyle(
      fontSize: Screen.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: Color(0xFF929292),
    ),
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(16),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFAFAFAF)),
      borderRadius: BorderRadius.circular(16),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF3F7D58), width: 2),
      borderRadius: BorderRadius.circular(16),
    ),
    suffixIcon: IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
      ),
    ),
  );
}

Color orange = Color(0xFFEF9651);
Color stroke = Color(0xFFAFAFAF);
CustomDropdownDecoration dropdownDecoration = CustomDropdownDecoration(
  expandedFillColor: Color(0xFFE2E2E2),

  expandedBorder: Border.all(color: Color(0xFFAFAFAF)),
  closedFillColor: Color(0xFFE2E2E2),
  closedBorder: Border.all(color: Color(0xFFAFAFAF)),
  searchFieldDecoration: SearchFieldDecoration(fillColor: Color(0xFFBFBFBF)),
  hintStyle: TextStyle(
    fontSize: Screen.getFontSize(12),
    fontWeight: FontWeight.w600,
    color: Color(0xFF929292),
  ),
);
