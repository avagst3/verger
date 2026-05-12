import 'package:flutter/material.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/theme/const.dart';
import 'package:verger/ui/theme/font_theme.dart';
import 'package:verger/ui/views/login/login.dart';

class SignInFooter extends StatelessWidget {
  const SignInFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              "Vous n'avez déjà un compte ?",
              style: TextStyle(fontSize: Screen.getFontSize(14)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => Login()));
              },
              child: Text(
                "Se connecter",
                style: TextStyle(
                  fontSize: Screen.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: orange,
                ),
              ),
            ),
          ],
        ),
        FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            minimumSize: Size(
              Screen.getHorizontalSize(350),
              Screen.getVerticalSize(54),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text("Créer le compte", style: button)],
          ),
        ),
      ],
    );
  }
}
