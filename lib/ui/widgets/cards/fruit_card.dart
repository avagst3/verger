import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/button/app_icon_button.dart';

class FruitCard extends StatelessWidget {
  final String title;
  final String description;
  final String? imagePath;
  final VoidCallback? onTap;

  const FruitCard({
    super.key,
    required this.title,
    this.description = "",
    this.imagePath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).extension<VergerColors>()?.placeholder,
        border: AppBorders.full,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.sm,
      ),
      height: 104,
      // FIX 1: Removed the redundant outer Row
      child: Row(
        spacing: 8,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              height: double.maxFinite,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFD4D6D0),
                border: AppBorders.full,
                borderRadius: BorderRadius.circular(8),
              ),
              child: imagePath != null
                  ? Image.file(File(imagePath!), fit: BoxFit.cover)
                  : Center(
                      child: PhosphorIcon(
                        PhosphorIconsBold.image,
                        size: 32,
                        color: Theme.of(
                          context,
                        ).extension<VergerColors>()?.onPlaceholder,
                      ),
                    ),
            ),
          ),
          // FIX 2: Use Expanded so the Column takes up all the remaining horizontal space
          Expanded(
            child: Column(
              spacing: 12,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FIX 3: Removed Flexible. A Column naturally constrains its children's width.
                Text(
                  title,
                  style: TextStyles.h3,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  spacing: 4,
                  children: [
                    PhosphorIcon(
                      PhosphorIconsFill.tree,
                      size: 24,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                    ),
                    Flexible(
                      child: Text(
                        description,
                        style: TextStyles.body,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: PhosphorIconsBold.arrowRight,
            variant: AppButtonVariant.primary,
            size: AppButtonSize.md,
            onTap: onTap ?? () {},
          ),
        ],
      ),
    );
  }
}
