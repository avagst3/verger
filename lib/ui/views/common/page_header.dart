import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/display/app_bar_text.dart';

/// Top of a page: optional back arrow, `[ title ]` and an optional action.
class PageHeader extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? action;

  const PageHeader({
    super.key,
    required this.title,
    this.showBack = false,
    this.onBack,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
      child: Row(
        spacing: 12.w,
        children: [
          if (showBack)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              child: Semantics(
                button: true,
                label: 'Retour',
                child: PhosphorIcon(PhosphorIconsBold.arrowLeft, size: 28.r),
              ),
            ),
          Expanded(child: AppBarText(text: title)),
          ?action,
        ],
      ),
    );
  }
}

enum HeaderActionTone { neutral, info, error }

/// Plain bold icon used as a header action (+, filter, edit, delete…).
class HeaderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final HeaderActionTone tone;

  /// Round bordered button with a hard shadow instead of a bare icon.
  final bool circled;

  const HeaderAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = HeaderActionTone.neutral,
    this.circled = false,
  });

  /// Pencil icon in the theme `info` color.
  const HeaderAction.edit({
    super.key,
    required this.label,
    required this.onTap,
    this.circled = false,
  }) : icon = PhosphorIconsBold.pencilSimple,
       tone = HeaderActionTone.info;

  /// Trash icon in the theme `error` color.
  const HeaderAction.delete({
    super.key,
    required this.label,
    required this.onTap,
    this.circled = false,
  }) : icon = PhosphorIconsBold.trash,
       tone = HeaderActionTone.error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (tone) {
      HeaderActionTone.neutral => null,
      HeaderActionTone.info => theme.extension<VergerColors>()?.info,
      HeaderActionTone.error => theme.colorScheme.error,
    };
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: circled
            ? Container(
                width: 40.r,
                height: 40.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.extension<VergerColors>()?.placeholder,
                  shape: BoxShape.circle,
                  border: AppBorders.full,
                  boxShadow: AppShadow.sm,
                ),
                child: PhosphorIcon(icon, size: 22.r, color: color),
              )
            : SizedBox(
                width: 40.r,
                height: 40.r,
                child: PhosphorIcon(icon, size: 22.r, color: color),
              ),
      ),
    );
  }
}
