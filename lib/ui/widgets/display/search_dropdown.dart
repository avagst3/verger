import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/widgets/display/labeled_field.dart';

class SearchDropdown extends StatelessWidget {
  const SearchDropdown({
    super.key,
    required this.futureRequest,
    required this.onChanged,
    required this.hintText,
    required this.validatorText,
    required this.width,
    required this.spacing,
    required this.label,
  });
  final Future<List<dynamic>> Function(String) futureRequest;
  final dynamic Function(dynamic) onChanged;
  final String hintText;
  final String validatorText;
  final double width;
  final double spacing;
  final String label;
  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      spacing: spacing,
      width: width,
      child: CustomDropdown.searchRequest(
        futureRequest: futureRequest,
        onChanged: onChanged,
        decoration: dropdownDecoration,
        hintText: hintText,
        searchHintText: "Rechercher...",
        validateOnChange: false,
        validator: (value) {
          if (value == null || value.isEmpty) return validatorText;
          return null;
        },
      ),
    );
  }
}
