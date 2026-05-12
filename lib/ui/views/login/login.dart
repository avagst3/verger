import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/views/login/widgets/login_footer.dart';
import 'package:verger/ui/views/login/widgets/login_form.dart';
import 'package:verger/ui/widgets/display/register_form_header.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    final Key _formKey = Key("Login_form");
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: Screen.getVerticalSize(42),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Symbols.arrow_back_rounded, size: Screen.getSize(40)),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: Screen.getPadding(all: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                spacing: Screen.getSize(76),
                children: [
                  RegisterFormHeader(
                    title: 'Se connecter',
                    subTitle: 'Bon retour parmis nous !',
                  ),
                  LoginForm(formKey: _formKey),
                ],
              ),
              LoginFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
