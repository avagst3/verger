import 'package:flutter/material.dart';
import 'package:verger/data/migration/legacy_migration_service.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

/// Prompts the user to migrate a detected v1 database (`db.sqlite`), backs it
/// up as `db.old`, runs the migration, and reports the result.
///
/// Returns `true` if the migration ran and succeeded.
Future<bool> showLegacyMigrationFlow(
  BuildContext context, {
  required LegacyMigrationService service,
  required String userId,
  LegacyDbSummary? summary,
}) async {
  final detected = summary ?? await service.detectLegacyDatabase();
  if (detected == null || !context.mounted) return false;

  final confirm = await showAppDialog<bool>(
    context,
    AppDialog(
      title: 'Anciennes données détectées',
      actions: [
        AppButton(
          label: 'Plus tard',
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.md,
          onTap: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Migrer',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.md,
          onTap: () => Navigator.of(context).pop(true),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            'Une base de données de la version précédente a été trouvée :',
            style: TextStyles.body,
          ),
          Text(
            '• ${detected.orchards} verger${detected.orchards > 1 ? 's' : ''}\n'
            '• ${detected.fruits} fiche${detected.fruits > 1 ? 's' : ''} fruit\n'
            '• ${detected.trees} arbre${detected.trees > 1 ? 's' : ''}\n'
            '• ${detected.comments} commentaire${detected.comments > 1 ? 's' : ''}',
            style: TextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Une sauvegarde complète sera enregistrée dans « db.old » avant '
            'la migration afin de pouvoir récupérer vos données en cas de '
            'problème.',
            style: TextStyles.placeholder,
          ),
        ],
      ),
    ),
  );

  if (confirm != true || !context.mounted) return false;

  // Show non-dismissible progress dialog while migrating.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x990A150F),
    builder: (_) => const PopScope(
      canPop: false,
      child: AppDialog(
        title: 'Migration en cours',
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Row(
            spacing: 16,
            children: [
              CircularProgressIndicator(),
              Expanded(
                child: Text(
                  'Sauvegarde dans db.old et transfert des données…',
                  style: TextStyles.body,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  try {
    final report = await service.migrate(userId);
    if (!context.mounted) return true;
    Navigator.of(context, rootNavigator: true).pop();
    final msg =
        'Migration réussie : ${report.orchards} verger(s), '
        '${report.fruits} fruit(s), ${report.trees} arbre(s) '
        '(sauvegarde : db.old)';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(AppSnackBar.success(msg, context));
    return true;
  } on Object catch (e) {
    if (!context.mounted) return false;
    Navigator.of(context, rootNavigator: true).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        AppSnackBar.error(
          'Échec de la migration ($e). Vos données sont conservées dans db.old.',
          context,
        ),
      );
    return false;
  }
}
