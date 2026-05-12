import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';

class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.label,
    required this.hintText,
    required this.width,
    required this.spacing,
    required this.controller,
    required this.minLines,
    required this.maxLines,
  });
  final String label;
  final String hintText;
  final double width;
  final double spacing;
  final TextEditingController controller;
  final int minLines;
  final int maxLines;
  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      width: width,
      spacing: spacing,
      child: TextField(
        decoration: fieldStyle(hintText),
        minLines: minLines,
        maxLines: maxLines,
        controller: controller,
      ),
    );
  }
}
