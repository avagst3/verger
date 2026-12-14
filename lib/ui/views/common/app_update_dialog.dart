import 'dart:io';

import 'package:flutter/material.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/update/app_update_service.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';

/// Prompts the user to download and install [release] from GitHub Releases.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppUpdateService service,
  required UpdateRelease release,
}) {
  return showAppDialog<void>(
    context,
    _AppUpdateDialog(service: service, release: release),
  );
}

enum _Phase { prompt, downloading, permissionRequired, error }

class _AppUpdateDialog extends StatefulWidget {
  final AppUpdateService service;
  final UpdateRelease release;

  const _AppUpdateDialog({required this.service, required this.release});

  @override
  State<_AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<_AppUpdateDialog> {
  _Phase _phase = _Phase.prompt;
  double? _progress;
  String? _error;
  File? _downloadedFile;

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    final mb = bytes / (1024 * 1024);
    return ' (${mb.toStringAsFixed(1)} Mo)';
  }

  Future<void> _downloadAndInstall() async {
    setState(() {
      _phase = _Phase.downloading;
      _progress = null;
      _error = null;
    });
    try {
      final file = await widget.service.downloadApk(
        widget.release,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _progress = (total != null && total > 0)
                ? (received / total).clamp(0.0, 1.0)
                : null;
          });
        },
      );
      _downloadedFile = file;
      await _triggerInstall(file);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _error = e.message;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _error = 'Erreur lors du téléchargement : $e';
      });
    }
  }

  Future<void> _triggerInstall(File file) async {
    try {
      final res = await widget.service.installApk(file);
      if (!mounted) return;
      if (res == InstallResult.started) {
        Navigator.of(context).pop();
      } else {
        setState(() => _phase = _Phase.permissionRequired);
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _error = "Impossible de lancer l'installation : $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizeLabel = _formatSize(widget.release.sizeBytes);
    final pct = _progress == null ? null : '${(_progress! * 100).round()} %';

    return PopScope(
      canPop: _phase != _Phase.downloading,
      child: AppDialog(
        title: switch (_phase) {
          _Phase.prompt => 'Mise à jour disponible',
          _Phase.downloading => 'Téléchargement…',
          _Phase.permissionRequired => 'Autorisation requise',
          _Phase.error => 'Échec de la mise à jour',
        },
        actions: switch (_phase) {
          _Phase.prompt => [
            AppButton(
              label: 'Plus tard',
              variant: AppButtonVariant.outlined,
              size: AppButtonSize.md,
              onTap: () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: 'Mettre à jour',
              variant: AppButtonVariant.primary,
              size: AppButtonSize.md,
              onTap: _downloadAndInstall,
            ),
          ],
          _Phase.downloading => const [],
          _Phase.permissionRequired => [
            AppButton(
              label: 'Fermer',
              variant: AppButtonVariant.outlined,
              size: AppButtonSize.md,
              onTap: () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: 'Installer',
              variant: AppButtonVariant.primary,
              size: AppButtonSize.md,
              onTap: () {
                final file = _downloadedFile;
                if (file != null) _triggerInstall(file);
              },
            ),
          ],
          _Phase.error => [
            AppButton(
              label: 'Fermer',
              variant: AppButtonVariant.outlined,
              size: AppButtonSize.md,
              onTap: () => Navigator.of(context).pop(),
            ),
            AppButton(
              label: 'Réessayer',
              variant: AppButtonVariant.primary,
              size: AppButtonSize.md,
              onTap: _downloadAndInstall,
            ),
          ],
        },
        child: switch (_phase) {
          _Phase.prompt => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  'Version ${widget.release.version.name}$sizeLabel prête à être installée.',
                  style: TextStyles.body.copyWith(fontWeight: FontWeight.w700),
                ),
                if (widget.release.notes.isNotEmpty)
                  Text(widget.release.notes, style: TextStyles.body),
              ],
            ),
          ),
          _Phase.downloading => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                pct == null
                    ? 'Téléchargement de la version ${widget.release.version.name}…'
                    : 'Téléchargement en cours : $pct',
                style: TextStyles.body,
              ),
              LinearProgressIndicator(value: _progress),
            ],
          ),
          _Phase.permissionRequired => Text(
            "Activez « Autoriser depuis cette source » dans les réglages Android "
            "qui viennent de s'ouvrir, puis appuyez sur Installer.",
            style: TextStyles.body,
          ),
          _Phase.error => Text(
            _error ?? 'Une erreur est survenue.',
            style: TextStyles.body,
          ),
        },
      ),
    );
  }
}
