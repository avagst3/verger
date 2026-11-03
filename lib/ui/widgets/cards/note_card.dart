import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:verger/ui/theme/tokens.dart';

List<Color> cardColors = [
  Color(0xFF14A850),
  Color(0xFFF0CA36),
  Color(0xFFFF80BF),
  Color(0xFF1ABC9C),
  Color(0xFFE67E22),
];

class NoteCard extends StatelessWidget {
  final String title;
  final DateTime date;
  final String content;
  final Color color;
  final VoidCallback? onTap;

  const NoteCard({
    super.key,
    required this.title,
    required this.date,
    required this.content,
    required this.color,
    this.onTap,
  });

  /// Stable color for a note: the same [seed] (e.g. the note id) always gives
  /// the same color, so cards don't change color on every rebuild.
  static Color colorFor(String seed) {
    final hash = seed.codeUnits.fold<int>(
      0,
      (h, c) => (h * 31 + c) & 0x7fffffff,
    );
    return cardColors[hash % cardColors.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12),
        margin: EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: color,
          border: AppBorders.full,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadow.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(title, style: TextStyles.h2),
            Text(
              DateFormat('dd / MM / yyyy').format(date),
              style: TextStyles.body,
            ),
            Text(content, maxLines: 8, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
