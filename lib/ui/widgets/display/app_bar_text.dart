import 'package:flutter/material.dart';
import 'package:verger/ui/theme/tokens.dart';

/// `[ text ]` title on one line. Long titles are scaled down to fit the
/// available width instead of being cut.
class AppBarText extends StatelessWidget {
  final String text;
  const AppBarText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final bracket = TextStyle(color: Theme.of(context).colorScheme.primary);
    // FittedBox scales the whole line (font size set on the span itself,
    // which AutoSizeText could not shrink).
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          style: TextStyles.h2,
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
  }
}
