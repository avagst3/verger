import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';

class FloatingNavigationBar extends StatelessWidget {
  const FloatingNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 32),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          border: AppBorders.full,
          borderRadius: BorderRadius.circular(8),
          boxShadow: AppShadow.md,
        ),
        margin: EdgeInsets.symmetric(vertical: 20, horizontal: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: 32,
          children: [
            PhosphorIcon(PhosphorIconsFill.farm, size: 32),
            PhosphorIcon(PhosphorIconsBold.farm, size: 32),
            PhosphorIcon(PhosphorIconsBold.farm, size: 32),
            PhosphorIcon(PhosphorIconsBold.farm, size: 32),
          ],
        ),
      ),
    );
  }
}
