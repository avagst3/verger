import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/views/auth/auth_layout.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(_identifier.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(AppSnackBar.error(state.message, context));
        }
      },
      builder: (context, state) {
        final busy = state is Authenticating;
        return AuthLayout(
          title: 'Se connecter',
          subtitle: 'Bon retour parmi nous !',
          switchText: "Vous n'avez pas de compte ?",
          switchAction: 'Créer un compte',
          onSwitch: () => context.pushReplacement(Routes.register),
          submitLabel: 'Se connecter',
          onSubmit: busy ? null : _submit,
          children: [
            Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  spacing: 16,
                  children: [
                    AppTextFormField(
                      label: 'Email',
                      placeholder: "email ou nom d'utilisateur",
                      controller: _identifier,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.email,
                        AutofillHints.username,
                      ],
                      validator: (v) =>
                          Validators.required(v, field: "L'identifiant"),
                    ),
                    AppTextFormField(
                      label: 'Mot de passe',
                      placeholder: '••••••••',
                      controller: _password,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) =>
                          Validators.required(v, field: 'Le mot de passe'),
                    ),
                  ],
                ),
              ),
            ),
            // Only with Google ids at build time (config/google.json).
            if (context.read<AuthRepository>().canUseGoogle) ...[
              const SizedBox(height: 8),
              AppButton(
                label: 'Se connecter avec Google',
                icon: PhosphorIconsBold.googleLogo,
                variant: AppButtonVariant.outlined,
                size: AppButtonSize.md,
                isExpanded: true,
                onTap: busy
                    ? null
                    : () => context.read<AuthCubit>().signInWithGoogle(),
              ),
            ],
          ],
        );
      },
    );
  }
}
