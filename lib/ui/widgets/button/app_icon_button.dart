import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

class AppIconButton extends StatefulWidget {
  final IconData icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final VoidCallback onTap;
  final bool isExpanded;
  const AppIconButton({
    super.key,
    required this.icon,
    required this.variant,
    required this.size,
    required this.onTap,
    this.isExpanded = false,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    // Note: Since this is now a StatefulWidget, we access properties using 'widget.'
    final iconsSize = widget.size == AppButtonSize.lg ? 32.0 : 24.0;

    final bgColor = widget.variant == AppButtonVariant.primary
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.secondary;

    final shadow = widget.size == AppButtonSize.lg
        ? AppShadow.md
        : AppShadow.xs;

    final radius = switch (widget.size) {
      AppButtonSize.sm => 8.0,
      AppButtonSize.md => 12.0,
      AppButtonSize.lg => 16.0,
    };

    final padding = switch (widget.size) {
      AppButtonSize.sm => 4.0,
      AppButtonSize.md => 8.0,
      AppButtonSize.lg => 12.0,
    };

    final shadowDx = shadow.isNotEmpty ? shadow.first.offset.dx : 0.0;
    final shadowDy = shadow.isNotEmpty ? shadow.first.offset.dy : 0.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: widget.isExpanded ? double.infinity : null,
      margin: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0),

      transform: Matrix4.translationValues(
        _isPressed ? shadowDx : 0.0,
        _isPressed ? shadowDy : 0.0,
        0.0,
      ),

      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        border: AppBorders.full,
        boxShadow: _isPressed ? [] : shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (isHighlighted) {
            setState(() {
              _isPressed = isHighlighted;
            });
          },

          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: PhosphorIcon(
              widget.icon,
              color: Theme.of(context).colorScheme.onPrimary,
              size: iconsSize,
            ),
          ),
        ),
      ),
    );
  }
}
