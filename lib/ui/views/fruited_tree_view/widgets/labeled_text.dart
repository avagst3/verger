import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';

class LabeledText extends StatelessWidget {
  const LabeledText({super.key, required this.label, required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: orange,
          ),
        ),
        child,
      ],
    );
  }
}
