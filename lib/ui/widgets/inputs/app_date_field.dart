import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/inputs/app_date_picker.dart';

/// Labelled read-only field styled like `AppTextFormField` that opens the
/// neo-brutalist [showAppDatePicker].
class AppDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String placeholder;

  /// Shows a clear (×) button when a date is set.
  final bool clearable;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String pattern;

  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Choisir une date',
    this.clearable = false,
    this.firstDate,
    this.lastDate,
    this.pattern = 'dd / MM / yyyy',
  });

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showAppDatePicker(
      context,
      title: label,
      initialDate: value,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = value;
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
                      date == null
                          ? placeholder
                          : DateFormat(pattern, 'fr_FR').format(date),
                      style: date == null
                          ? TextStyles.placeholder
                          : TextStyles.body,
                    ),
                  ),
                  if (clearable && date != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(null),
                      child: Semantics(
                        button: true,
                        label: 'Effacer la date',
                        child: const PhosphorIcon(
                          PhosphorIconsBold.x,
                          size: 20,
                        ),
                      ),
                    ),
                  const PhosphorIcon(PhosphorIconsBold.calendarBlank, size: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
