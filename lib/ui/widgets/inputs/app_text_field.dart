import 'package:flutter/material.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

class AppTextField extends StatefulWidget {
  final String placeholder;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  const AppTextField({
    super.key,
    required this.placeholder,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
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

    return AnimatedContainer(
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
      child: TextField(
        focusNode: _focusNode,
        style: TextStyles.body,
        controller: widget.controller,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: widget.textInputAction,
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
    );
  }
}
