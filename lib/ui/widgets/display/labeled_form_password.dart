import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';

class LabeledFormPassword extends StatefulWidget {
  const LabeledFormPassword({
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
  State<LabeledFormPassword> createState() => _LabeledFormPasswordState();
}

class _LabeledFormPasswordState extends State<LabeledFormPassword> {
  bool _obscuretText = true;
  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: widget.label,
      spacing: widget.spacing,
      child: TextFormField(
        decoration: passwordFieldStyle(widget.hintText, () {
          setState(() {
            _obscuretText = !_obscuretText;
          });
        }, _obscuretText),
        validator: widget.validator,
        obscureText: _obscuretText,
      ),
    );
  }
}
