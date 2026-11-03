import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/state/lists.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/common/tab_page.dart';
import 'package:verger/ui/views/home/home_shell.dart';
import 'package:verger/ui/widgets/cards/orchard_card.dart';

class OrchardsView extends StatelessWidget {
  const OrchardsView({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Mes vergers',
      action: HeaderAction(
        icon: PhosphorIconsBold.plus,
        label: 'Nouveau verger',
        onTap: () => context.push(Routes.orchardCreate),
      ),
      searchPlaceholder: 'Rechercher un verger...',
      onSearch: context.read<OrchardsCubit>().search,
      child: BlocBuilder<OrchardsCubit, ListState<OrchardSummary>>(
        builder: (context, state) {
          final placeholder = listPlaceholder(
            state,
            emptyText:
                'Aucun verger pour le moment.\nAppuyez sur + pour en créer un.',
          );
          if (placeholder != null) return placeholder;
          return ListView.separated(
            padding: EdgeInsets.only(bottom: kFloatingNavBarClearance.h),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final summary = state.items[index];
              return OrchardCard(
                title: summary.orchard.name,
                location: summary.orchard.place,
                treeCount: summary.treeCount,
                imagePath: existingImagePath(summary.orchard.illustrationPath),
                onOpen: () => context.push(Routes.orchard(summary.orchard.id)),
              );
            },
          );
        },
      ),
    );
  }
}
