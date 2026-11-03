import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/line_codes.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/state/common/watch_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/choice_tile.dart';
import 'package:verger/ui/views/common/detail_page.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/button/app_icon_button.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';
import 'package:verger/ui/widgets/inputs/app_search_dropdown.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

class OrchardDetailView extends StatelessWidget {
  final String orchardId;

  const OrchardDetailView({super.key, required this.orchardId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<OrchardRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              WatchCubit<Orchard>(repository.watchOrchard(orchardId)),
        ),
        BlocProvider(
          create: (_) =>
              WatchCubit<List<LineWithTrees>>(repository.watchLines(orchardId)),
        ),
      ],
      child: WatchView<Orchard>(
        notFoundText: "Ce verger n'existe plus",
        builder: (context, orchard) => _OrchardPage(orchard: orchard),
      ),
    );
  }
}

class _OrchardPage extends StatelessWidget {
  final Orchard orchard;

  const _OrchardPage({required this.orchard});

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Supprimer le verger ?',
      message:
          '« ${orchard.name} », ses rangées et ses arbres ne seront plus '
          'visibles. Cette action est définitive.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<OrchardRepository>().deleteOrchard(orchard.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(AppSnackBar.success('Verger supprimé', context));
    context.pop();
  }

  void _openMap(BuildContext context) {
    if (orchard.mapPath == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          AppSnackBar.info(
            'Aucun plan : modifiez le verger pour en ajouter un',
            context,
          ),
        );
      return;
    }
    context.push(Routes.orchardMap(orchard.id));
  }

  void _addTree(BuildContext context, List<LineWithTrees> lines) {
    if (lines.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          AppSnackBar.warning("Ajoutez d'abord une rangée", context),
        );
      return;
    }
    context.push(Routes.treeCreate(orchard.id));
  }

  Future<void> _addLine(BuildContext context, List<LineWithTrees> lines) async {
    final position = await showAppDialog<InsertPosition>(
      context,
      _AddLineDialog(lines: [for (final l in lines) l.line]),
    );
    if (position == null || !context.mounted) return;
    final line = await context.read<OrchardRepository>().addLine(
      orchard.id,
      position,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        AppSnackBar.success('Rangée ${line.code} ajoutée', context),
      );
  }

  @override
  Widget build(BuildContext context) {
    final linesState = context.watch<WatchCubit<List<LineWithTrees>>>().state;
    final lines = switch (linesState) {
      WatchData(:final data) => data,
      _ => const <LineWithTrees>[],
    };

    return DetailPage(
      title: orchard.name,
      actions: [
        HeaderAction.edit(
          label: 'Modifier le verger',
          onTap: () => context.push(Routes.orchardEdit(orchard.id)),
        ),
        HeaderAction.delete(
          label: 'Supprimer le verger',
          onTap: () => _delete(context),
        ),
      ],
      floatingAction: Semantics(
        button: true,
        label: 'Plan du verger',
        child: AppIconButton(
          icon: PhosphorIconsBold.mapTrifold,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.lg,
          onTap: () => _openMap(context),
        ),
      ),
      children: [
        AppButton(
          label: 'Ajouter un arbre',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.md,
          isExpanded: true,
          onTap: () => _addTree(context, lines),
        ),
        AppButton(
          label: 'Ajouter une rangée',
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.md,
          isExpanded: true,
          onTap: () => _addLine(context, lines),
        ),
        SizedBox(height: 4.h),
        Text('RANGÉES', style: TextStyles.h3),
        if (linesState is WatchLoading)
          const Center(child: CircularProgressIndicator())
        else if (lines.isEmpty)
          Text(
            'Aucune rangée. Ajoutez-en une pour planter vos arbres.',
            style: TextStyles.placeholder,
          )
        else
          _LinesList(orchardId: orchard.id, lines: lines),
      ],
    );
  }
}

/// Foldable list of lines; unfolded lines show their trees.
class _LinesList extends StatefulWidget {
  final String orchardId;
  final List<LineWithTrees> lines;

  const _LinesList({required this.orchardId, required this.lines});

  @override
  State<_LinesList> createState() => _LinesListState();
}

class _LinesListState extends State<_LinesList> {
  final _unfolded = <String>{};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10.h,
      children: [
        for (final entry in widget.lines)
          _LineTile(
            entry: entry,
            unfolded: _unfolded.contains(entry.line.id),
            onToggle: () => setState(() {
              if (!_unfolded.remove(entry.line.id)) {
                _unfolded.add(entry.line.id);
              }
            }),
            onAddTree: () => context.push(
              Routes.treeCreate(widget.orchardId, lineId: entry.line.id),
            ),
          ),
      ],
    );
  }
}

class _LineTile extends StatelessWidget {
  final LineWithTrees entry;
  final bool unfolded;
  final VoidCallback onToggle;
  final VoidCallback onAddTree;

  const _LineTile({
    required this.entry,
    required this.unfolded,
    required this.onToggle,
    required this.onAddTree,
  });

  @override
  Widget build(BuildContext context) {
    final count = entry.trees.length;
    return InfoCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: unfolded,
            label: 'Rangée ${entry.line.code}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  spacing: 8.w,
                  children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          'RANGÉE ${entry.line.code}',
                          style: TextStyles.h3.copyWith(fontSize: 14),
                        ),
                      ),
                    ),
                    Text(
                      '$count arbre${count > 1 ? 's' : ''}',
                      style: TextStyles.body,
                    ),
                    PhosphorIcon(
                      unfolded
                          ? PhosphorIconsBold.caretUp
                          : PhosphorIconsBold.caretDown,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (unfolded)
            Container(
              decoration: BoxDecoration(border: Border(top: AppBorders.side)),
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8.h,
                children: [
                  for (final tree in entry.trees)
                    _TreeRow(code: entry.line.code, tree: tree),
                  if (entry.trees.isEmpty)
                    Text('Aucun arbre', style: TextStyles.placeholder),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppButton(
                      label: 'Ajouter un arbre ici',
                      icon: PhosphorIconsBold.plus,
                      variant: AppButtonVariant.outlined,
                      size: AppButtonSize.sm,
                      onTap: onAddTree,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TreeRow extends StatelessWidget {
  final String code;
  final Tree tree;

  const _TreeRow({required this.code, required this.tree});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: [
        Container(
          constraints: BoxConstraints(minWidth: 40.w),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            border: AppBorders.full,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$code-${tree.position}',
            textAlign: TextAlign.center,
            style: TextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Text(
            tree.name,
            style: TextStyles.body.copyWith(fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AppButton(
          label: 'Voir la fiche',
          variant: AppButtonVariant.primary,
          size: AppButtonSize.sm,
          onTap: () => context.push(Routes.tree(tree.id)),
        ),
      ],
    );
  }
}

/// Popup to choose where the new line goes. Pops an [InsertPosition].
class _AddLineDialog extends StatefulWidget {
  final List<Line> lines;

  const _AddLineDialog({required this.lines});

  @override
  State<_AddLineDialog> createState() => _AddLineDialogState();
}

class _AddLineDialogState extends State<_AddLineDialog> {
  bool _atEnd = true;
  late Line? _before = widget.lines.firstOrNull;

  String _label(Line line) => 'Rangée ${line.code}';

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines;
    final nextCode = lines.isEmpty
        ? lineCodeFromIndex(0)
        : nextLineCode(lines.last.code);
    return AppDialog(
      title: 'Ajouter une rangée',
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
          onTap: () => Navigator.of(context).pop<InsertPosition>(
            _atEnd || _before == null
                ? const InsertAtEnd()
                : InsertBefore(_before!.id),
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ChoiceTile(
            selected: _atEnd,
            title: 'Après la dernière',
            subtitle: 'Nouvelle rangée $nextCode',
            onTap: () => setState(() => _atEnd = true),
          ),
          if (lines.isNotEmpty)
            ChoiceTile(
              selected: !_atEnd,
              title: 'Entre deux rangées',
              subtitle: 'Les rangées suivantes sont décalées d\'une lettre',
              onTap: () => setState(() => _atEnd = false),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  Text('Insérer avant :', style: TextStyles.body),
                  AppSearchDropdown(
                    hint: 'Choisir une rangée',
                    items: [for (final l in lines) _label(l)],
                    selectedItem: _before == null ? null : _label(_before!),
                    onChanged: (label) => setState(
                      () =>
                          _before = lines.firstWhere((l) => _label(l) == label),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
