import 'package:flutter/material.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

class AppTextFormField extends StatefulWidget {
  final String label;
  final String placeholder;

  const AppTextFormField({
    super.key,
    required this.label,
    required this.placeholder,
  });

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shadowDx = AppShadow.xs.isNotEmpty
        ? AppShadow.xs.first.offset.dx
        : 0.0;
    final shadowDy = AppShadow.xs.isNotEmpty
        ? AppShadow.xs.first.offset.dy
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      spacing: 8,
      children: [
        Text(widget.label, style: TextStyles.h3),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
          transform: Matrix4.translationValues(
            _isFocused ? shadowDx : 0.0,
            _isFocused ? shadowDy : 0.0,
            0.0,
          ),

          decoration: BoxDecoration(
            color: Theme.of(context).extension<VergerColors>()?.placeholder,

            borderRadius: BorderRadius.circular(8),

            border: Border.all(
              color: _isFocused
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
              width: 2.0,
            ),

            boxShadow: _isFocused ? [] : AppShadow.xs,
          ),
          child: TextFormField(
            focusNode: _focusNode,
            style: TextStyles.body,
            onTapOutside: (event) {
              _focusNode.unfocus();
            },

            decoration: InputDecoration(
              isDense: true,
              hintText: widget.placeholder,
              hintStyle: TextStyles.placeholder,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 10.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
