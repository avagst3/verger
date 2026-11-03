import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

final _dateFormat = DateFormat('dd / MM / yyyy', 'fr_FR');

/// [path] if the file is on the phone. An image synced from another device
/// can be referenced before it is downloaded: show the placeholder until then.
String? existingImagePath(String? path) =>
    (path != null && File(path).existsSync()) ? path : null;

String formatDate(DateTime? date, {String empty = 'Non renseignée'}) =>
    date == null ? empty : _dateFormat.format(date);

/// Bordered, shadowed container used for every block of the detail pages.
class InfoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const InfoCard({super.key, required this.child, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(2),
      padding: padding ?? EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color:
            color ?? Theme.of(context).extension<VergerColors>()?.placeholder,
        border: AppBorders.full,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.sm,
      ),
      child: child,
    );
  }
}

/// Icon + label + value line inside an [InfoCard].
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        spacing: 8.w,
        children: [
          PhosphorIcon(
            icon,
            size: 22.r,
            color: Theme.of(context).colorScheme.secondaryContainer,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(label, style: TextStyles.placeholder),
                Text(
                  value,
                  style: TextStyles.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Section title with an optional action on the right.
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? action;

  const SectionTitle(this.text, {super.key, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text, style: TextStyles.h3)),
        ?action,
      ],
    );
  }
}

/// Bordered image (local file) or a placeholder icon when [path] is null.
class FramedImage extends StatelessWidget {
  final String? path;
  final double height;
  final IconData placeholderIcon;

  const FramedImage({
    super.key,
    required this.path,
    required this.height,
    this.placeholderIcon = PhosphorIconsBold.image,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<VergerColors>();
    final file = path;
    return Container(
      height: height,
      margin: const EdgeInsets.all(2),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFD4D6D0),
        border: AppBorders.full,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.sm,
      ),
      child: file != null
          ? Image.file(
              File(file),
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, _, _) => _placeholder(colors),
            )
          : _placeholder(colors),
    );
  }

  Widget _placeholder(VergerColors? colors) => Center(
    child: PhosphorIcon(
      placeholderIcon,
      size: 48.r,
      color: colors?.onPlaceholder,
    ),
  );
}

/// Value text of the detail pages (mockups: 14px mono).
TextStyle get kFieldValueStyle => TextStyles.body.copyWith(fontSize: 14);

/// Formated title
class FieldLabel extends StatelessWidget {
  final String text;
  final Widget? action;

  const FieldLabel(this.text, {super.key, this.action});

  @override
  Widget build(BuildContext context) {
    final bracket = TextStyle(color: Theme.of(context).colorScheme.primary);
    final label = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          style: TextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
          children: [
            TextSpan(text: "[ ", style: bracket),
            TextSpan(text: text),
            TextSpan(text: " ]", style: bracket),
          ],
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
    if (action == null) return label;
    return Row(
      children: [
        Expanded(child: label),
        action!,
      ],
    );
  }
}

/// [FieldLabel] + value, with an optional green icon before the value.
class LabeledValue extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  const LabeledValue({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6.h,
      children: [
        FieldLabel(label),
        Row(
          spacing: 10.w,
          children: [
            if (icon != null)
              PhosphorIcon(
                icon!,
                size: 24.r,
                color: iconColor ?? Theme.of(context).colorScheme.primary,
              ),
            Flexible(child: Text(value, style: kFieldValueStyle)),
          ],
        ),
      ],
    );
  }
}

/// Small green bordered tag (fruit type).
class TypeChip extends StatelessWidget {
  final String text;

  const TypeChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(right: 2, bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          border: AppBorders.full,
          borderRadius: BorderRadius.circular(6),
          boxShadow: AppShadow.xs,
        ),
        child: Text(
          text,
          style: TextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
