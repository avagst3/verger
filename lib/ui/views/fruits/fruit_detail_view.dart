import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/state/common/watch_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/detail_page.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';

/// Fruit sheet: image, dates, description and the orchards growing it.
class FruitDetailView extends StatelessWidget {
  final String fruitId;

  const FruitDetailView({super.key, required this.fruitId});

  @override
  Widget build(BuildContext context) {
    final repository = context.read<FruitRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => WatchCubit<Fruit>(repository.watchFruit(fruitId)),
        ),
        BlocProvider(
          create: (_) =>
              WatchCubit<List<Orchard>>(repository.watchOrchardsUsing(fruitId)),
        ),
      ],
      child: WatchView<Fruit>(
        notFoundText: "Cette fiche n'existe plus",
        builder: (context, fruit) => _FruitPage(fruit: fruit),
      ),
    );
  }
}

class _FruitPage extends StatelessWidget {
  final Fruit fruit;

  const _FruitPage({required this.fruit});

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Supprimer la fiche ?',
      message:
          '« ${fruit.name} » sera supprimée. Les arbres de ce fruit resteront '
          'dans vos vergers, sans fiche associée.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<FruitRepository>().deleteFruit(fruit.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(AppSnackBar.success('Fiche supprimée', context));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final orchardsState = context.watch<WatchCubit<List<Orchard>>>().state;
    final orchards = switch (orchardsState) {
      WatchData(:final data) => data,
      _ => const <Orchard>[],
    };
    final colors = Theme.of(context).colorScheme;

    return DetailPage(
      title: fruit.name,
      actions: [
        HeaderAction.edit(
          label: 'Modifier la fiche',
          circled: false,
          onTap: () => context.push(Routes.fruitEdit(fruit.id)),
        ),
        HeaderAction.delete(
          label: 'Supprimer la fiche',
          circled: false,
          onTap: () => _delete(context),
        ),
      ],
      children: [
        if (fruit.type != null) TypeChip(fruit.type!),
        FramedImage(
          path: fruit.illustrationPath,
          height: 180.h,
          placeholderIcon: PhosphorIconsBold.image,
        ),
        LabeledValue(label: 'Nom du fruit', value: fruit.name),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            Expanded(
              child: LabeledValue(
                label: 'Période de floraison',
                value: fruit.flowering?.label ?? 'Non renseignée',
                icon: PhosphorIconsBold.flowerTulip,
                iconColor: Theme.of(context).colorScheme.tertiaryContainer,
              ),
            ),
            Expanded(
              child: LabeledValue(
                label: 'Période de cueillette',
                value: fruit.harvest?.label ?? 'Non renseignée',
                icon: PhosphorIconsBold.cherries,
                iconColor: Theme.of(context).colorScheme.secondaryContainer,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6.h,
          children: [
            const FieldLabel('Description'),
            Text(
              fruit.description ?? 'Aucune description.',
              style: fruit.description == null
                  ? TextStyles.placeholder
                  : kFieldValueStyle.copyWith(height: 1.45),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Vergers avec ce fruit'),
            SizedBox(height: 4.h),
            if (orchards.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Text(
                  "Ce fruit n'est planté dans aucun verger.",
                  style: TextStyles.placeholder,
                ),
              )
            else
              for (final orchard in orchards)
                Semantics(
                  button: true,
                  label: orchard.name,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push(Routes.orchard(orchard.id)),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      decoration: BoxDecoration(
                        border: Border(bottom: AppBorders.side),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ExcludeSemantics(
                              child: Text(
                                orchard.name,
                                style: kFieldValueStyle,
                              ),
                            ),
                          ),
                          PhosphorIcon(
                            PhosphorIconsBold.caretRight,
                            size: 20.r,
                            color: colors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
