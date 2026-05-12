import 'package:flutter/material.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/theme/font_theme.dart';

class RegisterFormHeader extends StatelessWidget {
  const RegisterFormHeader({
    super.key,
    required this.title,
    required this.subTitle,
  });

  final String title;
  final String subTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Screen.getSize(16),
      children: [
        Text(title, style: header),
        Text(subTitle, style: subHeader),
      ],
    );
  }
}
