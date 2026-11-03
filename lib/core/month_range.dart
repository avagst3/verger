import 'package:verger/core/fruit_types.dart';

/// Short French month labels, index 0 = janvier.
const List<String> kShortMonths = [
  'Janv.',
  'Févr.',
  'Mars',
  'Avr.',
  'Mai',
  'Juin',
  'Juil.',
  'Août',
  'Sept.',
  'Oct.',
  'Nov.',
  'Déc.',
];

/// Approximate period such as "between May and June". Months are 1-12;
/// [to] may be before [from] for periods across the new year (Nov → Feb).
class MonthRange {
  final int from;
  final int to;

  const MonthRange(this.from, this.to)
    : assert(from >= 1 && from <= 12),
      assert(to >= 1 && to <= 12);

  const MonthRange.single(int month) : this(month, month);

  /// `null` unless both bounds are set.
  static MonthRange? tryOf(int? from, int? to) =>
      (from == null || to == null) ? null : MonthRange(from, to);

  bool contains(int month) =>
      from <= to ? month >= from && month <= to : month >= from || month <= to;

  /// Number of months covered (1-12).
  int get length => (to - from) % 12 + 1;

  /// "Mai" or "Mai – juin".
  String get label => from == to
      ? kMonths[from - 1]
      : '${kMonths[from - 1]} – ${kMonths[to - 1].toLowerCase()}';

  @override
  bool operator ==(Object other) =>
      other is MonthRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'MonthRange($from, $to)';
}
