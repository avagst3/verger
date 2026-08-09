import 'package:flutter/material.dart';
import 'package:verger/ui/theme/tokens.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final VoidCallback onTap;
  final bool isExpanded; // 1. Added the property

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    required this.variant,
    required this.size,
    required this.onTap,
    this.isExpanded =
        false, // 2. Default to false so it doesn't break existing buttons
  });

  @override
  Widget build(BuildContext context) {
    final iconsSize = size == AppButtonSize.lg ? 32.0 : 24.0;

    final bgColor = variant == AppButtonVariant.primary
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.secondary;

    final shadow = size == AppButtonSize.lg ? AppShadow.md : AppShadow.xs;

    final radius = switch (size) {
      AppButtonSize.sm => 8.0,
      AppButtonSize.md => 12.0,
      AppButtonSize.lg => 16.0,
    };

    final padding = switch (size) {
      AppButtonSize.sm => 4.0,
      AppButtonSize.md => 8.0,
      AppButtonSize.lg => 12.0,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isExpanded
          ? double.infinity
          : null, // 3. Force full width if expanded
      margin: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: Theme.of(context).colorScheme.onPrimary,
          width: 2.0,
        ),
        boxShadow: shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Row(
              // 4. Adjust the Row to center its contents when expanded
              mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      icon,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: iconsSize,
                    ),
                  ),
                Text(label, style: TextStyles.button),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
