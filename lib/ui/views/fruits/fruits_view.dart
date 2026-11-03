import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/fruit_types.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/state/lists.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/common/tab_page.dart';
import 'package:verger/ui/views/home/home_shell.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/cards/fruit_card.dart';
import 'package:verger/ui/widgets/inputs/app_search_dropdown.dart';

class FruitsView extends StatefulWidget {
  const FruitsView({super.key});

  @override
  State<FruitsView> createState() => _FruitsViewState();
}

class _FruitsViewState extends State<FruitsView> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FruitsCubit>();
    return TabPage(
      title: 'Mes fiches',
      action: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12.w,
        children: [
          BlocBuilder<FruitsCubit, ListState<Fruit>>(
            builder: (context, _) => _FilterAction(
              active: _showFilters,
              count: cubit.filters.count,
              onTap: () => setState(() => _showFilters = !_showFilters),
            ),
          ),
          HeaderAction(
            icon: PhosphorIconsBold.plus,
            label: 'Nouvelle fiche',
            onTap: () => context.push(Routes.fruitCreate),
          ),
        ],
      ),
      searchPlaceholder: 'Rechercher une fiche...',
      onSearch: cubit.search,
      child: BlocBuilder<FruitsCubit, ListState<Fruit>>(
        builder: (context, state) {
          final placeholder = listPlaceholder(
            state,
            emptyText: 'Aucune fiche fruit pour le moment.',
            filtered: !cubit.filters.isEmpty,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_showFilters) ...[
                _FiltersPanel(
                  filters: cubit.filters,
                  onChanged: cubit.setFilters,
                  onClear: cubit.clearFilters,
                ),
                SizedBox(height: 12.h),
              ],
              Expanded(
                child:
                    placeholder ??
                    ListView.separated(
                      padding: EdgeInsets.only(
                        bottom: kFloatingNavBarClearance.h,
                      ),
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final fruit = state.items[index];
                        return FruitCard(
                          title: fruit.name,
                          description: fruit.type ?? fruit.description ?? '',
                          imagePath: existingImagePath(fruit.illustrationPath),
                          onTap: () => context.push(Routes.fruit(fruit.id)),
                        );
                      },
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Funnel icon with a badge showing the number of active filters.
class _FilterAction extends StatelessWidget {
  final bool active;
  final int count;
  final VoidCallback onTap;

  const _FilterAction({
    required this.active,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        HeaderAction(
          icon: active || count > 0
              ? PhosphorIconsFill.funnel
              : PhosphorIconsBold.funnel,
          label: 'Filtrer',
          onTap: onTap,
        ),
        if (count > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                border: AppBorders.full,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyles.body.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

const _anyType = 'Tous les types';
const _anyMonth = 'Tous les mois';

class _FiltersPanel extends StatelessWidget {
  final FruitFilters filters;
  final ValueChanged<FruitFilters> onChanged;
  final VoidCallback onClear;

  const _FiltersPanel({
    required this.filters,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final month = filters.floweringMonth;
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          Text('Type de fruit', style: TextStyles.body),
          AppSearchDropdown(
            hint: _anyType,
            items: const [_anyType, ...kFruitTypes],
            selectedItem: filters.type,
            onChanged: (type) => onChanged(
              FruitFilters(
                type: type == _anyType ? null : type,
                floweringMonth: filters.floweringMonth,
              ),
            ),
          ),
          Text('Mois de floraison', style: TextStyles.body),
          AppSearchDropdown(
            hint: _anyMonth,
            items: const [_anyMonth, ...kMonths],
            selectedItem: month == null ? null : kMonths[month - 1],
            onChanged: (label) => onChanged(
              FruitFilters(
                type: filters.type,
                floweringMonth: label == _anyMonth
                    ? null
                    : kMonths.indexOf(label) + 1,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          AppButton(
            label: 'Effacer les filtres',
            icon: PhosphorIconsBold.x,
            variant: AppButtonVariant.outlined,
            size: AppButtonSize.sm,
            isExpanded: true,
            onTap: filters.isEmpty ? null : onClear,
          ),
        ],
      ),
    );
  }
}
