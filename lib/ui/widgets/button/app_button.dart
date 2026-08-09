import 'package:flutter/material.dart';
import 'package:verger/ui/theme/tokens.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  const AppButton({
    super.key,
    required this.label,
    this.icon,
    required this.variant,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final iconsSize = size == AppButtonSize.lg ? 32.0 : 24.0;
    final bgColor = variant == AppButtonVariant.primary
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.secondary;
    final shadow = size == AppButtonSize.lg ? AppShadow.xs : AppShadow.md;
    final radius = switch (size) {
      AppButtonSize.sm => 8.0,
      AppButtonSize.md => 12.0,
      AppButtonSize.lg => 16.0,
    };
    return Container(
      decoration: BoxDecoration(
        boxShadow: shadow,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: bgColor,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
        child: Row(
          spacing: icon != null ? 12 : 0,
          children: [
            if (icon != null) ...[Icon(icon, size: iconsSize)],
            Text(label, style: TextStyles.button),
          ],
        ),
      ),
    );
  }
}
