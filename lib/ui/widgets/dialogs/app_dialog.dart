import 'package:flutter/material.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

/// Neo-brutalist popup: 2px border, 16px radius, hard `md` shadow.
class AppDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget> actions;

  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).extension<VergerColors>()?.placeholder,
          border: AppBorders.full,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadow.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(title, style: TextStyles.h3),
            Flexible(child: child),
            if (actions.isNotEmpty)
              Row(
                spacing: 8,
                children: [for (final a in actions) Expanded(child: a)],
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens [dialog] with the app barrier style.
Future<T?> showAppDialog<T>(BuildContext context, Widget dialog) =>
    showDialog<T>(
      context: context,
      barrierColor: const Color(0x990A150F),
      builder: (_) => dialog,
    );

/// Yes / no popup. Resolves to `true` only when confirmed.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  String cancelLabel = 'Annuler',
  bool destructive = false,
}) async {
  final result = await showAppDialog<bool>(
    context,
    Builder(
      builder: (context) => AppDialog(
        title: title,
        actions: [
          AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.md,
            onTap: () => Navigator.of(context).pop(false),
          ),
          AppButton(
            label: confirmLabel,
            variant: destructive
                ? AppButtonVariant.error
                : AppButtonVariant.primary,
            size: AppButtonSize.md,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ],
        child: Text(message, style: TextStyles.body),
      ),
    ),
  );
  return result ?? false;
}
