import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/migration/legacy_migration_service.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/update/app_update_service.dart';
import 'package:verger/state/lists.dart';
import 'package:verger/ui/views/common/app_update_dialog.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/legacy_migration_dialog.dart';
import 'package:verger/ui/widgets/navigation/floating_navigation_bar.dart';

/// Bottom padding for scrollable tab content so it isn't hidden by the
/// floating navigation bar.
const double kFloatingNavBarClearance = 110;

const _items = [
  NavigationItem(
    icon: PhosphorIconsBold.farm,
    selectedIcon: PhosphorIconsFill.farm,
    label: 'Vergers',
  ),
  NavigationItem(
    icon: PhosphorIconsBold.orange,
    selectedIcon: PhosphorIconsFill.orange,
    label: 'Fiches',
  ),
  NavigationItem(
    icon: PhosphorIconsBold.notePencil,
    selectedIcon: PhosphorIconsFill.notePencil,
    label: 'Notes',
  ),
  NavigationItem(
    icon: PhosphorIconsBold.gear,
    selectedIcon: PhosphorIconsFill.gear,
    label: 'Réglages',
  ),
];

/// Logged-in area: hosts the tab branches, the floating navigation bar and
/// the list cubits of the current user.
class HomeShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const HomeShell({super.key, required this.navigationShell});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _checkedStartup = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkStartupFlows());
  }

  Future<void> _checkStartupFlows() async {
    if (_checkedStartup || !mounted) return;
    _checkedStartup = true;

    final migration = context.read<LegacyMigrationService?>();
    if (migration != null) {
      final summary = await migration.detectLegacyDatabase();
      if (summary != null && mounted) {
        await showLegacyMigrationFlow(
          context,
          service: migration,
          userId: context.currentUser.id,
          summary: summary,
        );
      }
    }

    if (!mounted) return;
    final updater = context.read<AppUpdateService?>();
    if (updater != null && updater.isSupported) {
      final release = await updater.checkForUpdate();
      if (release != null && mounted) {
        await showAppUpdateDialog(context, service: updater, release: release);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.currentUser.id;
    return MultiBlocProvider(
      key: ValueKey(userId),
      providers: [
        BlocProvider(
          create: (context) =>
              OrchardsCubit(context.read<OrchardRepository>(), userId),
        ),
        BlocProvider(
          create: (context) =>
              FruitsCubit(context.read<FruitRepository>(), userId),
        ),
        BlocProvider(
          create: (context) =>
              NotesCubit(context.read<NoteRepository>(), userId),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              widget.navigationShell,
              FloatingNavigationBar(
                items: _items,
                currentIndex: widget.navigationShell.currentIndex,
                onTap: (index) => widget.navigationShell.goBranch(
                  index,
                  initialLocation: index == widget.navigationShell.currentIndex,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
