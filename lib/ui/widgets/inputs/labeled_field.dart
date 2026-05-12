import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    required this.spacing,
    this.width,
  });

  final String label;
  final Widget child;
  final double spacing;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        spacing: spacing,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          child,
        ],
      ),
    );
  }
}
