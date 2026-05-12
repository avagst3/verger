import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/widgets/inputs/labeled_field.dart';

class LabeledFormField extends StatelessWidget {
  const LabeledFormField({
    super.key,
    required this.label,
    required this.hintText,
    required this.width,
    required this.spacing,
    this.validator,
  });
  final String label;
  final String hintText;
  final double width;
  final double spacing;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      spacing: spacing,
      child: TextFormField(
        scrollPadding: EdgeInsets.only(bottom: 200),
        decoration: fieldStyle(hintText),
        validator: validator,
      ),
    );
  }
}
