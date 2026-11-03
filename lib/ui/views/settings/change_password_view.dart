import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:verger/core/validators.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/state/common/form_submit_cubit.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/form_page.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FormSubmitCubit(),
    child: const _ChangePasswordForm(),
  );
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final repository = context.read<AuthRepository>();
    final userId = context.currentUser.id;
    final current = _current.text;
    final next = _new.text;
    context.read<FormSubmitCubit>().submit(
      () => repository.changePassword(userId, current, next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Mot de passe',
      submitLabel: 'Changer le mot de passe',
      successMessage: 'Mot de passe modifié',
      onSubmit: _submit,
      children: [
        Form(
          key: _formKey,
          child: Column(
            spacing: 20,
            children: [
              AppTextFormField(
                label: 'Mot de passe actuel',
                placeholder: '••••••••',
                controller: _current,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    Validators.required(v, field: 'Le mot de passe actuel'),
              ),
              AppTextFormField(
                label: 'Nouveau mot de passe',
                placeholder: '••••••••',
                controller: _new,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
              AppTextFormField(
                label: 'Confirmer le nouveau mot de passe',
                placeholder: '••••••••',
                controller: _confirm,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: Validators.confirm(() => _new.text),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
