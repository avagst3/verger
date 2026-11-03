import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/fruit_types.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';

/// Neo-brutalist popup to pick an approximate period ("Mai – Juin"):
/// tap the first month, then the last one. Resolves to `null` if cancelled.
Future<MonthRange?> showAppMonthRangePicker(
  BuildContext context, {
  MonthRange? initial,
  String title = 'Choisir une période',
}) => showAppDialog<MonthRange>(
  context,
  _MonthRangeDialog(title: title, initial: initial),
);

class _MonthRangeDialog extends StatefulWidget {
  final String title;
  final MonthRange? initial;

  const _MonthRangeDialog({required this.title, this.initial});

  @override
  State<_MonthRangeDialog> createState() => _MonthRangeDialogState();
}

class _MonthRangeDialogState extends State<_MonthRangeDialog> {
  late int? _from = widget.initial?.from;
  late int? _to = widget.initial?.to;

  /// True after the first tap, until the end month is chosen.
  bool _pickingEnd = false;

  MonthRange? get _range => MonthRange.tryOf(_from, _to);

  void _tap(int month) => setState(() {
    if (_pickingEnd) {
      _to = month;
      _pickingEnd = false;
    } else {
      _from = month;
      _to = month;
      _pickingEnd = true;
    }
  });

  @override
  Widget build(BuildContext context) {
    final range = _range;
    return AppDialog(
      title: widget.title,
      actions: [
        AppButton(
          label: 'Annuler',
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.md,
          onTap: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Valider',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.md,
          onTap: range == null ? null : () => Navigator.of(context).pop(range),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            _pickingEnd
                ? 'Touchez le dernier mois de la période'
                : 'Touchez le premier mois de la période',
            style: TextStyles.placeholder,
          ),
          for (var row = 0; row < 4; row++)
            Row(
              children: [
                for (var col = 0; col < 3; col++)
                  Expanded(
                    child: _MonthCell(
                      month: row * 3 + col + 1,
                      range: range,
                      onTap: _tap,
                    ),
                  ),
              ],
            ),
          Text(
            range == null ? 'Aucune période' : range.label,
            textAlign: TextAlign.center,
            style: TextStyles.button.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  final int month;
  final MonthRange? range;
  final ValueChanged<int> onTap;

  const _MonthCell({
    required this.month,
    required this.range,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final r = range;
    final isEdge = r != null && (month == r.from || month == r.to);
    final inRange = r != null && r.contains(month);
    return Semantics(
      button: true,
      selected: inRange,
      label: kMonths[month - 1],
      child: GestureDetector(
        onTap: () => onTap(month),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          height: 44,
          margin: const EdgeInsets.all(3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isEdge
                ? colors.primary
                : inRange
                ? colors.secondary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 2,
              color: inRange
                  ? colors.onSurface
                  : colors.onSurface.withValues(alpha: 0.2),
            ),
            boxShadow: isEdge ? AppShadow.xs : null,
          ),
          child: ExcludeSemantics(
            child: Text(
              kShortMonths[month - 1],
              style: TextStyles.body.copyWith(
                fontWeight: inRange ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Labelled read-only field (same look as `AppDateField`) opening
/// [showAppMonthRangePicker].
class AppMonthRangeField extends StatelessWidget {
  final String label;
  final MonthRange? value;
  final ValueChanged<MonthRange?> onChanged;
  final String placeholder;

  const AppMonthRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Choisir une période',
  });

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showAppMonthRangePicker(
      context,
      title: label,
      initial: value,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final range = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(label, style: TextStyles.h3),
        Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: () => _pick(context),
            child: Container(
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).extension<VergerColors>()?.placeholder,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 2,
                ),
                boxShadow: AppShadow.xs,
              ),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      range?.label ?? placeholder,
                      style: range == null
                          ? TextStyles.placeholder
                          : TextStyles.body,
                    ),
                  ),
                  if (range != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(null),
                      child: Semantics(
                        button: true,
                        label: 'Effacer la période',
                        child: const PhosphorIcon(
                          PhosphorIconsBold.x,
                          size: 20,
                        ),
                      ),
                    ),
                  const PhosphorIcon(PhosphorIconsBold.calendarDots, size: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
