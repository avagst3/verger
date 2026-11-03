import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

class OrchardCard extends StatelessWidget {
  final String title;
  final String location;
  final int treeCount;
  final String? imagePath;
  final VoidCallback? onOpen;

  const OrchardCard({
    super.key,
    this.title = "Verger n°1",
    this.location = "Localisation non définie",
    this.treeCount = 0,
    this.imagePath,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        color: Theme.of(context).extension<VergerColors>()?.placeholder,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.sm,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        border: AppBorders.full,
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(color: Color(0xFFD4D6D0)),
                  child: imagePath != null
                      ? Image.file(File(imagePath!), fit: BoxFit.cover)
                      : Center(
                          child: PhosphorIcon(
                            PhosphorIconsBold.image,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).extension<VergerColors>()?.onPlaceholder,
                          ),
                        ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border(
                        top: AppBorders.side,
                        left: AppBorders.side,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                      ),
                      color: Theme.of(
                        context,
                      ).extension<VergerColors>()?.placeholder,
                    ),
                    child: Text(
                      "$treeCount arbres",
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            width: double.maxFinite,
            decoration: BoxDecoration(border: Border(top: AppBorders.side)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyles.h3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Flexible(
                      child: Row(
                        spacing: 4,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(PhosphorIconsFill.mapPin),
                          Flexible(
                            child: Text(
                              location,
                              style: TextStyles.body,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: "Ouvrir",
                      variant: AppButtonVariant.primary,
                      size: AppButtonSize.md,
                      onTap: onOpen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
