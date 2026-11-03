import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

/// Radio-like bordered option (e.g. "at the end" / "before…").
/// [child] is shown under the title only while selected.
class ChoiceTile extends StatelessWidget {
  final bool selected;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? child;

  const ChoiceTile({
    super.key,
    required this.selected,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).extension<VergerColors>()?.placeholder,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              width: 2,
              color: selected ? colors.primary : colors.onSurface,
            ),
            boxShadow: selected ? AppShadow.xs : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 8,
                children: [
                  PhosphorIcon(
                    selected
                        ? PhosphorIconsFill.radioButton
                        : PhosphorIconsBold.circle,
                    size: 20,
                    color: selected ? colors.primary : colors.onSurface,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            title,
                            style: TextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: TextStyles.placeholder),
                      ],
                    ),
                  ),
                ],
              ),
              if (selected && child != null) child!,
            ],
          ),
        ),
      ),
    );
  }
}

/// Bordered row with icon, label and a caret (settings, links…).
class LinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const LinkTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).extension<VergerColors>()?.placeholder,
            border: AppBorders.full,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppShadow.xs,
          ),
          child: Row(
            spacing: 12,
            children: [
              PhosphorIcon(icon, size: 22),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(label, style: TextStyles.button),
                ),
              ),
              const PhosphorIcon(PhosphorIconsBold.caretRight, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label above an [AppSearchDropdown]-like field, with an optional action
/// aligned on the right of the label.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget? action;
  final Widget child;

  const LabeledField({
    super.key,
    required this.label,
    this.action,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(child: Text(label, style: TextStyles.h3)),
            ?action,
          ],
        ),
        child,
      ],
    );
  }
}
