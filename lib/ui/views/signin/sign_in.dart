import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/views/signin/widgets/sign_in_footer.dart';
import 'package:verger/ui/views/signin/widgets/sign_in_form.dart';
import 'package:verger/ui/widgets/display/register_form_header.dart';

class SignIn extends StatelessWidget {
  const SignIn({super.key});

  @override
  Widget build(BuildContext context) {
    final Key _formKey = Key("SignIn_form");
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        toolbarHeight: Screen.getVerticalSize(42),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Symbols.arrow_back_rounded, size: Screen.getSize(40)),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: Screen.getPadding(all: 16),
          child: SingleChildScrollView(
            reverse: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  spacing: Screen.getSize(40),
                  children: [
                    RegisterFormHeader(
                      title: 'Créer un compte',
                      subTitle:
                          'Pour commencer, renseigner quelques informations',
                    ),
                    SignInForm(formKey: _formKey),
                  ],
                ),
                SignInFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
