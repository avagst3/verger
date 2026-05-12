import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:verger/ui/theme/font_theme.dart';
import 'package:verger/ui/views/login/login.dart';
import 'package:verger/ui/views/landing/widgets/landing_header.dart';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/theme/font_theme.dart';
import 'package:verger/ui/views/login/login.dart';
import 'package:verger/ui/views/landing/widgets/landing_header.dart';

class Landing extends StatelessWidget {
  const Landing({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: Screen.getMarginOrPadding(
            left: 26,
            right: 26,
            top: 34,
            bottom: 34,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                spacing: Screen.getVerticalSize(24),
                children: [
                  SvgPicture.asset(
                    "assets/images/landing.svg",
                    height: Screen.getVerticalSize(300),
                    fit: BoxFit.contain,
                  ),
                  Column(
                    children: [
                      Text("Bienvenue sur", style: title),
                      Text("Verger", style: logo),
                    ],
                  ),
                  Text(
                    "Un inventaire de vos arbres en permanence à portée de main",
                    textAlign: TextAlign.center,
                    style: normal,
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: Screen.getVerticalSize(24),
                children: [
                  FilledButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (context) => Login()));
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(
                        Screen.getHorizontalSize(355),
                        Screen.getVerticalSize(54),
                      ),
                    ),
                    child: AutoSizeText(
                      "Se connecter",
                      style: button,
                      maxLines: 1,
                    ),
                  ),

                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        Screen.getHorizontalSize(355),
                        Screen.getVerticalSize(54),
                      ),
                    ),
                    child: AutoSizeText(
                      "Créer un compte",
                      style: button,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
