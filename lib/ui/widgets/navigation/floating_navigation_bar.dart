import 'package:flutter/material.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/navigation/navigation_button.dart';

export 'package:verger/ui/widgets/navigation/navigation_button.dart'
    show NavigationItem;

class FloatingNavigationBar extends StatelessWidget {
  final List<NavigationItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingNavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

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
            for (var i = 0; i < items.length; i++)
              NavigationButton(
                item: items[i],
                isSelected: i == currentIndex,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}
