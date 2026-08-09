import 'package:flutter/material.dart';

class VergerColors extends ThemeExtension<VergerColors> {
  final Color info;
  final Color placeholder;
  final Color onPlaceholder;
  final Color success;
  final Color warning;

  const VergerColors({
    required this.info,
    required this.success,
    required this.warning,
    required this.placeholder,
    required this.onPlaceholder,
  });

  @override
  ThemeExtension<VergerColors> copyWith() {
    return VergerColors(
      info: info,
      success: success,
      warning: warning,
      placeholder: placeholder,
      onPlaceholder: onPlaceholder,
    );
  }

  @override
  ThemeExtension<VergerColors> lerp(
    covariant ThemeExtension<VergerColors>? other,
    double t,
  ) {
    if (other is! VergerColors) return this;
    return VergerColors(
      info: Color.lerp(info, other.info, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      onPlaceholder: Color.lerp(onPlaceholder, other.onPlaceholder, t)!,
    );
  }
}
