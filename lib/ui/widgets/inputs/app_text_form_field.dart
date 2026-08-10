import 'package:flutter/material.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

class AppTextFormField extends StatelessWidget {
  final String label;
  final String placeholder;
  const AppTextFormField({
    super.key,
    required this.label,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.h2),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: Theme.of(context).extension<VergerColors>()?.placeholder,
            boxShadow: AppShadow.xs,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface,
              width: 2.0,
            ),
          ),
          child: TextFormField(
            decoration: InputDecoration(
              hintText: placeholder,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 16.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
