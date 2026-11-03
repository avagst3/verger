import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

class AppTextFormField extends StatefulWidget {
  final String label;
  final String placeholder;
  final TextEditingController? controller;
  final bool isPassword;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final int minLines;
  final int maxLines;

  const AppTextFormField({
    super.key,
    required this.label,
    required this.placeholder,
    this.controller,
    this.isPassword = false,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofillHints,
    this.minLines = 1,
    this.maxLines = 1,
  });

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late final FocusNode _focusNode;
  bool _isFocused = false;
  bool _obscured = true;
  String? _error;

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

  // The error is drawn under the bordered box (not inside it), so it is kept
  // in the state and the TextFormField's own error text is hidden.
  String? _validate(String? value) {
    final error = widget.validator?.call(value);
    if (error != _error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _error = error);
      });
    }
    return error;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderColor = _error != null
        ? colors.error
        : _isFocused
        ? colors.primary
        : colors.onSurface;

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

            border: Border.all(color: borderColor, width: 2.0),

            boxShadow: _isFocused ? [] : AppShadow.xs,
          ),
          child: TextFormField(
            focusNode: _focusNode,
            style: TextStyles.body,
            controller: widget.controller,
            obscureText: widget.isPassword && _obscured,
            validator: widget.validator == null ? null : _validate,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onFieldSubmitted,
            autofillHints: widget.autofillHints,
            minLines: widget.isPassword ? 1 : widget.minLines,
            maxLines: widget.isPassword ? 1 : widget.maxLines,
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
              focusedErrorBorder: InputBorder.none,
              errorStyle: const TextStyle(height: 0, fontSize: 0),
              suffixIconConstraints: const BoxConstraints(),
              suffixIcon: widget.isPassword
                  ? GestureDetector(
                      onTap: () => setState(() => _obscured = !_obscured),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: PhosphorIcon(
                          _obscured
                              ? PhosphorIconsBold.eye
                              : PhosphorIconsBold.eyeSlash,
                          size: 20,
                          color: colors.onSurface,
                        ),
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 10.0,
              ),
            ),
          ),
        ),
        if (_error != null)
          Text(_error!, style: TextStyles.body.copyWith(color: colors.error)),
      ],
    );
  }
}
