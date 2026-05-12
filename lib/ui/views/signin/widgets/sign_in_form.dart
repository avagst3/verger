import 'package:flutter/material.dart';
import 'package:verger/core/regex.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/widgets/inputs/labeled_form_field.dart';
import 'package:verger/ui/widgets/inputs/labeled_form_password.dart';

class SignInForm extends StatelessWidget {
  const SignInForm({super.key, required Key formKey}) : _formKey = formKey;

  final Key _formKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Screen.getSize(0),
      children: [
        Form(
          key: _formKey,
          child: Column(
            spacing: Screen.getSize(16),
            children: [
              LabeledFormField(
                label: "Email",
                hintText: "myemail@email.com",
                width: double.minPositive,
                spacing: Screen.getSize(12),
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      !emailRegex.hasMatch(value)) {
                    return "Merci de renseigner un addresse mail correcte";
                  } else {
                    return null;
                  }
                },
              ),
              LabeledFormField(
                label: "Nom d'utilisateur",
                hintText: "martin",
                width: double.minPositive,
                spacing: 12,
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      !emailRegex.hasMatch(value)) {
                    return "Merci de renseigner un nom d'utilisateur correct";
                  } else {
                    return null;
                  }
                },
              ),
              LabeledFormPassword(
                label: "Mot de passe",
                hintText: "Mot de passe",
                width: double.minPositive,
                spacing: 12,
              ),
              LabeledFormPassword(
                label: "Confirmer le mot de passe",
                hintText: "Mot de passe",
                width: double.minPositive,
                spacing: 12,
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Checkbox(value: false, onChanged: (value) {}),
            Row(
              children: [
                Text(
                  "J'ai lu et accepté les",
                  style: TextStyle(fontSize: Screen.getFontSize(14)),
                ),
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.all(4)),
                  onPressed: () {},
                  child: Text(
                    "Conditions d'utilisation",
                    style: TextStyle(fontSize: Screen.getFontSize(14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
