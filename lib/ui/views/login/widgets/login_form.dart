import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:verger/core/regex.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/widgets/display/labeled_form_field.dart';
import 'package:verger/ui/widgets/display/labeled_form_password.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key, required Key formKey}) : _formKey = formKey;

  final Key _formKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Screen.getSize(32),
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
                spacing: 12,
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
              LabeledFormPassword(
                label: "Mot de passe",
                hintText: "Mot de passe",
                width: double.minPositive,
                spacing: 12,
              ),
            ],
          ),
        ),
        Divider(),
        FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            minimumSize: Size(
              Screen.getHorizontalSize(350),
              Screen.getVerticalSize(54),
            ),
            backgroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              SvgPicture.string(google_svg),
              Text(
                "Se Loginer avec google",
                style: TextStyle(
                  fontSize: Screen.getFontSize(20),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const google_svg =
    '<svg width="32" height="32" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M4.08566 10.0134C5.19549 7.80473 6.89742 5.94809 9.00139 4.65077C11.1054 3.35345 13.5285 2.66652 16.0003 2.66669C19.5937 2.66669 22.6123 3.98802 24.9203 6.14002L21.0977 9.96402C19.715 8.64269 17.9577 7.96935 16.0003 7.96935C12.527 7.96935 9.58699 10.316 8.54033 13.4667C8.27366 14.2667 8.12166 15.12 8.12166 16C8.12166 16.88 8.27366 17.7334 8.54033 18.5334C9.58833 21.6854 12.527 24.0307 16.0003 24.0307C17.7937 24.0307 19.3203 23.5574 20.515 22.7574C21.2076 22.3014 21.8005 21.7097 22.2579 21.018C22.7154 20.3264 23.0278 19.5492 23.1763 18.7334H16.0003V13.576H28.5577C28.715 14.448 28.8003 15.3574 28.8003 16.3027C28.8003 20.364 27.347 23.7827 24.8243 26.1027C22.619 28.14 19.6003 29.3334 16.0003 29.3334C14.2492 29.3341 12.515 28.9897 10.8971 28.3198C9.27906 27.65 7.80893 26.6679 6.57067 25.4297C5.33242 24.1914 4.35032 22.7213 3.68051 21.1033C3.01069 19.4853 2.66629 17.7512 2.66699 16C2.66699 13.848 3.18166 11.8134 4.08566 10.0134Z" fill="#EFEFEF"/></svg>';
