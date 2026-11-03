import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/state/sync/sync_cubit.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

/// Réglages > Synchronisation: server status and actions.
class SyncSection extends StatelessWidget {
  const SyncSection({super.key});

  Future<void> _connect(BuildContext context) async {
    // A Google account has no password: Google proves it is the same one.
    final google = context.currentUser.authProvider == AuthProvider.google;
    final password = google
        ? null
        : await showAppDialog<String>(context, const _PasswordDialog());
    if ((!google && password == null) || !context.mounted) return;
    try {
      final sync = context.read<SyncCubit>();
      await (google ? sync.connectWithGoogle() : sync.connect(password!));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          AppSnackBar.success('Compte connecté au serveur', context),
        );
      }
    } on AppException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(AppSnackBar.error(e.message, context));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final server = context.read<AppConfig?>()?.apiBaseUrl;
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, state) {
        final colors = Theme.of(context).colorScheme;
        final verger = Theme.of(context).extension<VergerColors>();
        final (icon, iconColor, title) = switch (state.phase) {
          SyncPhase.idle => (
            PhosphorIconsBold.cloudCheck,
            colors.primary,
            'Synchronisé',
          ),
          SyncPhase.syncing => (
            PhosphorIconsBold.cloudArrowUp,
            verger?.info,
            'Synchronisation…',
          ),
          SyncPhase.offline => (
            PhosphorIconsBold.cloudSlash,
            verger?.warning,
            'Hors ligne',
          ),
          SyncPhase.notConnected => (
            PhosphorIconsBold.cloudSlash,
            verger?.onPlaceholder,
            'Non connecté au serveur',
          ),
          SyncPhase.error => (
            PhosphorIconsBold.warning,
            colors.error,
            'Erreur de synchronisation',
          ),
        };
        final last = state.lastSyncAt;
        final details = [
          if (last != null)
            'Dernière synchro : '
                '${DateFormat("dd/MM/yyyy 'à' HH:mm", 'fr_FR').format(last)}',
          if (state.pending > 0)
            '${state.pending} modification${state.pending > 1 ? 's' : ''} '
                'en attente',
          if (state.message != null) state.message!,
          if (state.problems.isNotEmpty)
            '${state.problems.length} élément'
                '${state.problems.length > 1 ? 's' : ''} refusé'
                '${state.problems.length > 1 ? 's' : ''} : '
                '${state.problems.first}',
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8.h,
          children: [
            InfoCard(
              child: Row(
                spacing: 12.w,
                children: [
                  if (state.phase == SyncPhase.syncing)
                    SizedBox.square(
                      dimension: 28.r,
                      child: const CircularProgressIndicator(strokeWidth: 3),
                    )
                  else
                    PhosphorIcon(icon, size: 28.r, color: iconColor),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          title,
                          style: TextStyles.h3.copyWith(fontSize: 14),
                        ),
                        for (final line in details)
                          Text(line, style: TextStyles.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (state.phase == SyncPhase.notConnected)
              AppButton(
                label: 'Connecter au serveur',
                icon: PhosphorIconsBold.plugsConnected,
                variant: AppButtonVariant.primary,
                size: AppButtonSize.md,
                isExpanded: true,
                onTap: () => _connect(context),
              )
            else
              AppButton(
                label: 'Synchroniser maintenant',
                icon: PhosphorIconsBold.arrowsClockwise,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.md,
                isExpanded: true,
                onTap: state.phase == SyncPhase.syncing
                    ? null
                    : context.read<SyncCubit>().syncNow,
              ),
            if (server != null)
              Text('Serveur : $server', style: TextStyles.placeholder),
          ],
        );
      },
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Connecter au serveur',
      actions: [
        AppButton(
          label: 'Annuler',
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.md,
          onTap: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Connecter',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.md,
          onTap: _submit,
        ),
      ],
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                'Confirmez votre mot de passe pour synchroniser vos données '
                'avec le serveur Verger.',
                style: TextStyles.body,
              ),
              AppTextFormField(
                label: 'Mot de passe',
                placeholder: '••••••••',
                controller: _password,
                isPassword: true,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Le mot de passe est requis'
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
