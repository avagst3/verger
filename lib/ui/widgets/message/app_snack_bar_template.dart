import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';

// 1. Changed from a StatelessWidget to a helper function that returns a SnackBar
SnackBar createAppSnackBar({
  required String message,
  required Color? bgColor,
  required IconData icon,
}) {
  return SnackBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    // 2. Added a Builder so the IconButton has a valid context to close the SnackBar
    content: Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            border: AppBorders.full,
            borderRadius: BorderRadius.circular(8),
            boxShadow: AppShadow.sm,
            color: bgColor,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  spacing: 16,
                  children: [
                    PhosphorIcon(icon),
                    Expanded(child: Text(message, style: TextStyles.body)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                style: const ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  // 3. This context comes from the Builder just above!
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
                icon: PhosphorIcon(PhosphorIconsBold.x),
              ),
            ],
          ),
        );
      },
    ),
  );
}
