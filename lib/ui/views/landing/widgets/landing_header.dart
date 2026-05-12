import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:verger/ui/theme/font_theme.dart';

class LandingHeader extends StatelessWidget {
  const LandingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          "assets/images/landing.svg",
          height: MediaQuery.of(context).size.height * 0.35,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        Column(
          spacing: 12,
          children: [
            Text("Bienvenue sur", style: title),
            Text("Verger", style: logo),
          ],
        ),
        SizedBox(height: 46),
        const Text(
          "Un inventaire de vos arbres en permanence à portée de main",
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
