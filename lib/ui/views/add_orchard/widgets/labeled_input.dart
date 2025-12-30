import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';

class LabeledInput extends StatelessWidget {
  const LabeledInput({
    super.key,
    required this.label,
    required this.placeholder,
    required this.controller,
  });
  final String label;
  final String placeholder;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        TextField(decoration: fieldStyle(placeholder), controller: controller),
      ],
    );
  }
}
