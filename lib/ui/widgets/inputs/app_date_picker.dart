import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/button/app_icon_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';

/// Neo-brutalist replacement for `showDatePicker` (Monday first, French).
/// Tap the month title to pick a year. Resolves to `null` when cancelled.
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String title = 'Choisir une date',
}) {
  final first = DateUtils.dateOnly(firstDate ?? DateTime(1950));
  final last = DateUtils.dateOnly(lastDate ?? DateTime(2100, 12, 31));
  var initial = DateUtils.dateOnly(initialDate ?? DateTime.now());
  if (initial.isBefore(first)) initial = first;
  if (initial.isAfter(last)) initial = last;

  return showAppDialog<DateTime>(
    context,
    _AppDatePickerDialog(
      title: title,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    ),
  );
}

class _AppDatePickerDialog extends StatefulWidget {
  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _AppDatePickerDialog({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_AppDatePickerDialog> createState() => _AppDatePickerDialogState();
}

class _AppDatePickerDialogState extends State<_AppDatePickerDialog> {
  late DateTime _selected = widget.initialDate;
  late DateTime _month = DateTime(_selected.year, _selected.month);
  bool _pickingYear = false;

  bool get _canGoBack =>
      _month.isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));
  bool get _canGoForward =>
      _month.isBefore(DateTime(widget.lastDate.year, widget.lastDate.month));

  void _shiftMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  void _pickYear(int year) => setState(() {
    var month = DateTime(year, _month.month);
    final first = DateTime(widget.firstDate.year, widget.firstDate.month);
    final last = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (month.isBefore(first)) month = first;
    if (month.isAfter(last)) month = last;
    _month = month;
    _pickingYear = false;
  });

  @override
  Widget build(BuildContext context) {
    final monthLabel = toBeginningOfSentenceCase(
      DateFormat.yMMMM('fr_FR').format(_month),
    );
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
          onTap: () => Navigator.of(context).pop(_selected),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Row(
            children: [
              Opacity(
                opacity: _pickingYear ? 0 : 1,
                child: AppIconButton(
                  icon: PhosphorIconsBold.caretLeft,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onTap: () {
                    if (!_pickingYear && _canGoBack) _shiftMonth(-1);
                  },
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _pickingYear = !_pickingYear),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      Flexible(
                        child: Text(
                          monthLabel,
                          style: TextStyles.button,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      PhosphorIcon(
                        _pickingYear
                            ? PhosphorIconsBold.caretUp
                            : PhosphorIconsBold.caretDown,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              Opacity(
                opacity: _pickingYear ? 0 : 1,
                child: AppIconButton(
                  icon: PhosphorIconsBold.caretRight,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onTap: () {
                    if (!_pickingYear && _canGoForward) _shiftMonth(1);
                  },
                ),
              ),
            ],
          ),
          if (_pickingYear)
            _YearGrid(
              first: widget.firstDate.year,
              last: widget.lastDate.year,
              selected: _month.year,
              onTap: _pickYear,
            )
          else
            _MonthGrid(
              month: _month,
              selected: _selected,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              onTap: (day) => setState(() => _selected = day),
            ),
        ],
      ),
    );
  }
}

const _weekdays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onTap;

  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.firstDate,
    required this.lastDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leading = month.weekday - 1; // Monday = 0
    final today = DateUtils.dateOnly(DateTime.now());
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Row(
          children: [
            for (final d in _weekdays)
              Expanded(
                child: Center(child: Text(d, style: TextStyles.placeholder)),
              ),
          ],
        ),
        for (var row = 0; row < cells.length; row += 7)
          Row(
            children: [
              for (final day in cells.sublist(row, row + 7))
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: day == null
                        ? const SizedBox.shrink()
                        : _DayCell(
                            day: day,
                            isSelected: DateUtils.isSameDay(day, selected),
                            isToday: DateUtils.isSameDay(day, today),
                            enabled:
                                !day.isBefore(firstDate) &&
                                !day.isAfter(lastDate),
                            onTap: () => onTap(day),
                          ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool enabled;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Semantics(
        button: enabled,
        selected: isSelected,
        label: DateFormat.yMMMMd('fr_FR').format(day),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: (isSelected || isToday)
                ? Border.all(width: 2, color: colors.onSurface)
                : null,
            boxShadow: isSelected ? AppShadow.xs : null,
          ),
          alignment: Alignment.center,
          child: ExcludeSemantics(
            child: Text(
              '${day.day}',
              style: TextStyles.body.copyWith(
                fontWeight: isSelected || isToday
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: enabled ? null : colors.onSurface.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YearGrid extends StatefulWidget {
  final int first;
  final int last;
  final int selected;
  final ValueChanged<int> onTap;

  const _YearGrid({
    required this.first,
    required this.last,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<_YearGrid> {
  static const _rowHeight = 44.0;
  late final ScrollController _controller = ScrollController(
    initialScrollOffset:
        ((widget.selected - widget.first) ~/ 4 - 1).clamp(0, 1 << 20) *
        _rowHeight,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: _rowHeight * 5,
      child: GridView.builder(
        controller: _controller,
        itemCount: widget.last - widget.first + 1,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: _rowHeight,
        ),
        itemBuilder: (context, index) {
          final year = widget.first + index;
          final isSelected = year == widget.selected;
          return GestureDetector(
            onTap: () => widget.onTap(year),
            child: Container(
              margin: const EdgeInsets.all(3),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isSelected ? AppBorders.full : null,
                boxShadow: isSelected ? AppShadow.xs : null,
              ),
              child: Text('$year', style: TextStyles.body),
            ),
          );
        },
      ),
    );
  }
}
