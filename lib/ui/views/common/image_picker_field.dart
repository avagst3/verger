import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/core/image_storage.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

/// Picks an image from the gallery and copies it into the app storage.
/// Shows an error snackbar and returns `null` if it fails.
Future<String?> pickAppImage(BuildContext context) async {
  try {
    return await context.read<ImageStorage>().pickFromGallery();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        AppSnackBar.error("Impossible d'importer l'image", context),
      );
    }
    return null;
  }
}

/// Labelled image preview + "Sélectionner un fichier" button (figma: new orchard).
class ImagePickerField extends StatelessWidget {
  final String label;
  final String? imagePath;
  final VoidCallback onPick;

  const ImagePickerField({
    super.key,
    required this.label,
    required this.imagePath,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<VergerColors>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(label, style: TextStyles.h3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 12.w,
          children: [
            GestureDetector(
              onTap: onPick,
              child: Container(
                width: 120.w,
                height: 120.w,
                margin: const EdgeInsets.all(2),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors?.placeholder,
                  border: AppBorders.full,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: AppShadow.xs,
                ),
                child: imagePath != null
                    ? Image.file(
                        File(imagePath!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      )
                    : Center(
                        child: PhosphorIcon(
                          PhosphorIconsBold.uploadSimple,
                          size: 32.r,
                          color: colors?.onPlaceholder,
                        ),
                      ),
              ),
            ),
            Flexible(
              child: AppButton(
                label: imagePath == null
                    ? 'Sélectionner un fichier'
                    : "Changer l'image",
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
                onTap: onPick,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
