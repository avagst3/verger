import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/auth/auth_layout.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        AppSnackBar.warning(
          "Vous devez accepter les conditions d'utilisation",
          context,
        ),
      );
      return;
    }
    context.read<AuthCubit>().register(
      RegisterInput(
        username: _username.text,
        email: _email.text,
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(AppSnackBar.error(state.message, context));
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Créer un compte',
          subtitle: 'Pour commencer, renseignez quelques informations',
          switchText: 'Vous avez déjà un compte ?',
          switchAction: 'Se connecter',
          onSwitch: () => context.pushReplacement(Routes.login),
          submitLabel: 'Créer mon compte',
          onSubmit: state is Authenticating ? null : _submit,
          children: [
            Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  spacing: 16,
                  children: [
                    AppTextFormField(
                      label: 'Email',
                      placeholder: 'exemple@mail.com',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                    ),
                    AppTextFormField(
                      label: "Nom d'utilisateur",
                      placeholder: 'jardinier42',
                      controller: _username,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newUsername],
                      validator: Validators.username,
                    ),
                    AppTextFormField(
                      label: 'Mot de passe',
                      placeholder: '••••••••',
                      controller: _password,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: Validators.password,
                    ),
                    AppTextFormField(
                      label: 'Confirmer le mot de passe',
                      placeholder: '••••••••',
                      controller: _confirm,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: Validators.confirm(() => _password.text),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: _acceptedTerms,
                  onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                  activeColor: primary,
                  side: const BorderSide(width: 2),
                ),
                Expanded(
                  child: Wrap(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            setState(() => _acceptedTerms = !_acceptedTerms),
                        child: Text("J'accepte les ", style: TextStyles.body),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.push(Routes.terms),
                        child: Text(
                          "conditions d'utilisation",
                          style: TextStyles.body.copyWith(
                            color: primary,
                            decoration: TextDecoration.underline,
                            decorationColor: primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
