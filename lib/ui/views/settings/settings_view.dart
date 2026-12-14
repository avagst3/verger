import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/migration/legacy_migration_service.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/update/app_update_service.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/state/sync/sync_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/app_update_dialog.dart';
import 'package:verger/ui/views/common/choice_tile.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/legacy_migration_dialog.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/home/home_shell.dart';
import 'package:verger/ui/views/settings/sync_section.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Vos données restent enregistrées sur ce téléphone.',
      confirmLabel: 'Se déconnecter',
    );
    if (confirmed && context.mounted) context.read<AuthCubit>().logout();
  }

  Future<void> _linkGoogle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await context.read<AuthCubit>().linkGoogle() && context.mounted) {
        messenger.showSnackBar(
          AppSnackBar.success('Compte Google lié', context),
        );
      }
    } on AppException catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(AppSnackBar.error(e.message, context));
      }
    }
  }

  /// Password change and Google link, as direct list items (each keeps its
  /// own accessibility node).
  List<Widget> _security(BuildContext context, User user) {
    final hasPassword = user.authProvider == AuthProvider.password;
    final googleLinked = user.googleId != null;
    final canLink =
        !googleLinked && context.read<AuthRepository>().canUseGoogle;
    if (!hasPassword && !googleLinked && !canLink) return const [];
    return [
      const SectionTitle('Sécurité'),
      SizedBox(height: 8.h),
      if (hasPassword) ...[
        LinkTile(
          icon: PhosphorIconsBold.lockKey,
          label: 'Changer le mot de passe',
          onTap: () => context.push(Routes.changePassword),
        ),
        SizedBox(height: 8.h),
      ],
      if (canLink)
        LinkTile(
          icon: PhosphorIconsBold.googleLogo,
          label: 'Lier un compte Google',
          onTap: () => _linkGoogle(context),
        )
      else if (googleLinked)
        Row(
          spacing: 8.w,
          children: [
            PhosphorIcon(PhosphorIconsBold.googleLogo, size: 18.r),
            Text('Compte Google lié', style: TextStyles.body),
          ],
        ),
      SizedBox(height: 20.h),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the account changes (e.g. once Google is linked).
    final state = context.watch<AuthCubit>().state;
    // Logging out: the router leaves this page on the next frame.
    if (state is! Authenticated) return const SizedBox.shrink();
    final user = state.user;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Réglages'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: 8.h,
                bottom: kFloatingNavBarClearance.h,
              ),
              children: [
                InfoCard(
                  child: Row(
                    spacing: 12.w,
                    children: [
                      PhosphorIcon(PhosphorIconsFill.userCircle, size: 48.r),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(user.username, style: TextStyles.h3),
                            Text(user.email, style: TextStyles.body),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                // Only when the server sync is enabled (app_config.yaml).
                if (context.read<SyncCubit?>() != null) ...[
                  const SectionTitle('Synchronisation'),
                  SizedBox(height: 8.h),
                  const SyncSection(),
                  SizedBox(height: 20.h),
                ],
                ..._security(context, user),
                if (context.read<LegacyMigrationService?>() != null)
                  _LegacyMigrationSection(userId: user.id),
                const SectionTitle('Informations'),
                SizedBox(height: 8.h),
                LinkTile(
                  icon: PhosphorIconsBold.scales,
                  label: 'Mentions légales',
                  onTap: () => context.push(Routes.legal),
                ),
                SizedBox(height: 8.h),
                LinkTile(
                  icon: PhosphorIconsBold.fileText,
                  label: "Conditions générales d'utilisation",
                  onTap: () => context.push(Routes.terms),
                ),
                if (context.read<AppUpdateService?>()?.isSupported ??
                    false) ...[
                  SizedBox(height: 8.h),
                  const _UpdateCheckTile(),
                ],
                SizedBox(height: 24.h),
                AppButton(
                  label: 'Se déconnecter',
                  icon: PhosphorIconsBold.signOut,
                  variant: AppButtonVariant.error,
                  size: AppButtonSize.md,
                  isExpanded: true,
                  onTap: () => _logout(context),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Verger · une application CroustyLab',
                  textAlign: TextAlign.center,
                  style: TextStyles.placeholder,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegacyMigrationSection extends StatefulWidget {
  final String userId;

  const _LegacyMigrationSection({required this.userId});

  @override
  State<_LegacyMigrationSection> createState() =>
      _LegacyMigrationSectionState();
}

class _LegacyMigrationSectionState extends State<_LegacyMigrationSection> {
  LegacyDbSummary? _summary;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final service = context.read<LegacyMigrationService?>();
    if (service == null) return;
    final found = await service.detectLegacyDatabase();
    if (mounted) setState(() => _summary = found);
  }

  Future<void> _run() async {
    final service = context.read<LegacyMigrationService?>();
    if (service == null) return;
    final migrated = await showLegacyMigrationFlow(
      context,
      service: service,
      userId: widget.userId,
      summary: _summary,
    );
    if (migrated) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_summary == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Données'),
        SizedBox(height: 8.h),
        LinkTile(
          icon: PhosphorIconsBold.database,
          label: "Migrer l'ancienne base de données",
          onTap: _run,
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}

class _UpdateCheckTile extends StatefulWidget {
  const _UpdateCheckTile();

  @override
  State<_UpdateCheckTile> createState() => _UpdateCheckTileState();
}

class _UpdateCheckTileState extends State<_UpdateCheckTile> {
  bool _checking = false;

  Future<void> _check() async {
    if (_checking) return;
    final service = context.read<AppUpdateService?>();
    if (service == null) return;
    setState(() => _checking = true);
    try {
      final release = await service.checkForUpdate(throwOnError: true);
      if (!mounted) return;
      if (release != null) {
        await showAppUpdateDialog(context, service: service, release: release);
      } else {
        final current = await service.currentVersion();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            AppSnackBar.info(
              'Application à jour${current == null ? '' : ' (v${current.name})'}',
              context,
            ),
          );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(AppSnackBar.error(e.message, context));
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LinkTile(
      icon: PhosphorIconsBold.arrowCircleUp,
      label: _checking
          ? 'Recherche de mise à jour…'
          : 'Vérifier les mises à jour',
      onTap: _check,
    );
  }
}
