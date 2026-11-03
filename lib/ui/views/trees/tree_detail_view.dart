import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/state/common/watch_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/detail_page.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

class TreeDetailView extends StatelessWidget {
  final String treeId;

  const TreeDetailView({super.key, required this.treeId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<TreeRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => WatchCubit<TreeDetail>(repository.watchTree(treeId)),
        ),
        BlocProvider(
          create: (_) =>
              WatchCubit<List<Comment>>(repository.watchComments(treeId)),
        ),
      ],
      child: WatchView<TreeDetail>(
        notFoundText: "Cet arbre n'existe plus",
        builder: (context, detail) => _TreePage(detail: detail),
      ),
    );
  }
}

class _TreePage extends StatelessWidget {
  final TreeDetail detail;

  const _TreePage({required this.detail});

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: "Supprimer l'arbre ?",
      message:
          '« ${detail.tree.name} » (${detail.label}) sera supprimé. Les arbres '
          'suivants de la rangée ${detail.line.code} seront renumérotés.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<TreeRepository>().deleteTree(detail.tree.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(AppSnackBar.success('Arbre supprimé', context));
    context.pop();
  }

  Future<void> _addComment(BuildContext context) async {
    final text = await showAppDialog<String>(context, const _CommentDialog());
    if (text == null || !context.mounted) return;
    try {
      await context.read<TreeRepository>().addComment(detail.tree.id, text);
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
    final tree = detail.tree;
    final fruit = detail.fruit;
    final commentsState = context.watch<WatchCubit<List<Comment>>>().state;
    final comments = switch (commentsState) {
      WatchData(:final data) => data,
      _ => const <Comment>[],
    };

    return DetailPage(
      title: fruit?.name ?? tree.name,
      actions: [
        HeaderAction.edit(
          label: "Modifier l'arbre",
          onTap: () => context.push(Routes.treeEdit(tree.id)),
        ),
        HeaderAction.delete(
          label: "Supprimer l'arbre",
          onTap: () => _delete(context),
        ),
      ],
      children: [
        FramedImage(
          path: fruit?.illustrationPath,
          height: 180.h,
          placeholderIcon: PhosphorIconsBold.image,
        ),
        LabeledValue(label: "Nom de l'arbre", value: tree.name),
        LabeledValue(
          label: 'Position',
          value: '${detail.label} · ${detail.orchard.name}',
          icon: PhosphorIconsBold.mapPin,
        ),
        LabeledValue(
          label: "Variété de l'arbre",
          value: fruit?.name ?? 'Aucune fiche associée',
        ),
        if (fruit != null)
          AppButton(
            label: 'Voir la fiche',
            variant: AppButtonVariant.primary,
            size: AppButtonSize.lg,
            isExpanded: true,
            onTap: () => context.push(Routes.fruit(fruit.id)),
          ),
        LabeledValue(
          label: 'Date de plantation',
          value: tree.plantedAt == null
              ? 'Non renseignée'
              : DateFormat('d/M/yyyy').format(tree.plantedAt!),
          icon: PhosphorIconsBold.calendarDots,
        ),
        LabeledValue(
          label: 'Période de cueillette',
          value: fruit?.harvest?.label ?? 'Non renseignée',
          icon: PhosphorIconsBold.basket,
          iconColor: Theme.of(context).colorScheme.secondaryContainer,
        ),
        if (tree.description != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6.h,
            children: [
              const FieldLabel('Description'),
              Text(
                tree.description!,
                style: kFieldValueStyle.copyWith(height: 1.45),
              ),
            ],
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10.h,
          children: [
            FieldLabel(
              'Commentaires',
              action: AppButton(
                label: 'Ajouter',
                icon: PhosphorIconsBold.plus,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
                onTap: () => _addComment(context),
              ),
            ),
            if (comments.isEmpty)
              Text(
                'Aucun commentaire pour le moment.',
                style: TextStyles.placeholder,
              )
            else
              for (final comment in comments) _CommentCard(comment: comment),
          ],
        ),
      ],
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;

  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    // Mockup: pale yellow note card (secondary tinted on the surface).
    final paper = Color.alphaBlend(
      Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5),
      Theme.of(context).scaffoldBackgroundColor,
    );
    return Container(
      margin: const EdgeInsets.only(right: 2, bottom: 2),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: paper,
        border: AppBorders.full,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadow.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            DateFormat('dd/MM/yyyy', 'fr_FR').format(comment.date),
            style: TextStyles.body.copyWith(fontSize: 10),
          ),
          Text(comment.content, style: TextStyles.body),
        ],
      ),
    );
  }
}

/// Popup with a multi-line field. Pops the entered text.
class _CommentDialog extends StatefulWidget {
  const _CommentDialog();

  @override
  State<_CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<_CommentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_text.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Nouveau commentaire',
      actions: [
        AppButton(
          label: 'Annuler',
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.md,
          onTap: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Ajouter',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.md,
          onTap: _submit,
        ),
      ],
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: AppTextFormField(
            label: 'Commentaire',
            placeholder: 'Taille, traitement, observation…',
            controller: _text,
            keyboardType: TextInputType.multiline,
            minLines: 4,
            maxLines: 8,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Le commentaire est vide'
                : null,
          ),
        ),
      ),
    );
  }
}
