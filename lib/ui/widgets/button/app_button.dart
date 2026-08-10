import 'package:flutter/material.dart';
import 'package:verger/ui/theme/tokens.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonSize { sm, md, lg }

// 1. Changed to StatefulWidget to keep track of the pressed state
class AppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final VoidCallback onTap;
  final bool isExpanded;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    required this.variant,
    required this.size,
    required this.onTap,
    this.isExpanded = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  // 2. Track whether the button is currently being held down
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
        border: Border.all(
          color: Theme.of(context).colorScheme.onPrimary,
          width: 2.0,
        ),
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
            child: Row(
              mainAxisSize: widget.isExpanded
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      widget.icon,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: iconsSize,
                    ),
                  ),
                Text(widget.label, style: TextStyles.button),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
