import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/state/common/searchable_list_cubit.dart';

/// Loading / error / empty placeholder for list pages. Returns `null` when
/// the list has items to show.
Widget? listPlaceholder<T>(
  ListState<T> state, {
  required String emptyText,
  bool filtered = false,
}) {
  if (state.status == ListStatus.loading) {
    return const Center(child: CircularProgressIndicator());
  }
  if (state.status == ListStatus.error) {
    return EmptyState(
      icon: PhosphorIconsBold.warning,
      text: state.error ?? 'Erreur',
    );
  }
  if (state.items.isEmpty) {
    return EmptyState(
      icon: PhosphorIconsBold.magnifyingGlass,
      text: state.query.trim().isEmpty && !filtered
          ? emptyText
          : 'Aucun résultat',
    );
  }
  return null;
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).extension<VergerColors>()?.onPlaceholder;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            PhosphorIcon(icon, size: 40.r, color: color),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyles.body.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
