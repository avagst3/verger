import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';

/// Formatting bar of the note editor (iPhone Notes "Aa" panel equivalent):
/// paragraph styles, inline styles, lists, checklist and undo / redo.
class NoteFormatToolbar extends StatelessWidget {
  final QuillController controller;

  const NoteFormatToolbar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final attrs = controller.getSelectionStyle().attributes;
        final header = attrs[Attribute.header.key]?.value as int?;
        final list = attrs[Attribute.list.key]?.value as String?;

        void toggle(Attribute attribute, bool active) {
          controller.formatSelection(
            active ? Attribute.clone(attribute, null) : attribute,
          );
        }

        Widget style(String label, Attribute attribute, bool active) =>
            _ToolbarChip(
              label: label,
              active: active,
              onTap: () => controller.formatSelection(attribute),
            );

        Widget inline(IconData icon, String label, Attribute attribute) {
          final active = attrs.containsKey(attribute.key);
          return _ToolbarIcon(
            icon: icon,
            label: label,
            active: active,
            onTap: () => toggle(attribute, active),
          );
        }

        Widget block(IconData icon, String label, Attribute attribute) {
          final active =
              list == attribute.value ||
              (attribute == Attribute.unchecked && list == 'checked');
          return _ToolbarIcon(
            icon: icon,
            label: label,
            active: active,
            // Lists are exclusive: same button removes, another one replaces.
            onTap: () => toggle(active ? Attribute.list : attribute, active),
          );
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(2, 8, 2, 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            border: AppBorders.full,
            borderRadius: BorderRadius.circular(8),
            boxShadow: AppShadow.md,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              spacing: 4,
              children: [
                style('Titre', Attribute.h1, header == 1),
                style('Sous-titre', Attribute.h2, header == 2),
                style('Corps', Attribute.header, header == null),
                const _Separator(),
                inline(PhosphorIconsBold.textB, 'Gras', Attribute.bold),
                inline(
                  PhosphorIconsBold.textItalic,
                  'Italique',
                  Attribute.italic,
                ),
                inline(
                  PhosphorIconsBold.textUnderline,
                  'Souligné',
                  Attribute.underline,
                ),
                inline(
                  PhosphorIconsBold.textStrikethrough,
                  'Barré',
                  Attribute.strikeThrough,
                ),
                const _Separator(),
                block(
                  PhosphorIconsBold.listBullets,
                  'Liste à puces',
                  Attribute.ul,
                ),
                block(
                  PhosphorIconsBold.listNumbers,
                  'Liste numérotée',
                  Attribute.ol,
                ),
                block(
                  PhosphorIconsBold.listChecks,
                  'Checklist',
                  Attribute.unchecked,
                ),
                const _Separator(),
                _ToolbarIcon(
                  icon: PhosphorIconsBold.arrowCounterClockwise,
                  label: 'Annuler',
                  enabled: controller.hasUndo,
                  onTap: controller.undo,
                ),
                _ToolbarIcon(
                  icon: PhosphorIconsBold.arrowClockwise,
                  label: 'Rétablir',
                  enabled: controller.hasRedo,
                  onTap: controller.redo,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) => Container(
    width: 2,
    height: 24,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: const Color(0xFF0A150F),
  );
}

BoxDecoration _activeDecoration(BuildContext context, bool active) =>
    BoxDecoration(
      color: active
          ? Theme.of(context).colorScheme.primary
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      border: active ? AppBorders.full : null,
      boxShadow: active ? AppShadow.xs : null,
    );

class _ToolbarIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const _ToolbarIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.all(6),
          decoration: _activeDecoration(context, active),
          child: Opacity(
            opacity: enabled ? 1 : 0.35,
            child: PhosphorIcon(icon, size: 22),
          ),
        ),
      ),
    );
  }
}

class _ToolbarChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToolbarChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: _activeDecoration(context, active),
          child: ExcludeSemantics(
            child: Text(
              label,
              style: TextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
