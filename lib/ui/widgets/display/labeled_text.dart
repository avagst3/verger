import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';

class LabeledText extends StatelessWidget {
  const LabeledText({
    super.key,
    required this.title,
    required this.text,
    required this.height,
  });
  final String title;
  final String text;
  final double height;
  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            color: orange,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(text, style: TextStyle(fontSize: 14)),
      ],
    );
  }
}
