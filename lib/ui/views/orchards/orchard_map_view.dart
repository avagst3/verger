import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/state/common/watch_cubit.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/detail_page.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/views/common/page_header.dart';

/// Orchard map image with pinch-to-zoom and pan.
class OrchardMapView extends StatelessWidget {
  final String orchardId;

  const OrchardMapView({super.key, required this.orchardId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WatchCubit<Orchard>(
        context.read<OrchardRepository>().watchOrchard(orchardId),
      ),
      child: WatchView<Orchard>(
        notFoundText: "Ce verger n'existe plus",
        builder: (context, orchard) => _MapPage(orchard: orchard),
      ),
    );
  }
}

class _MapPage extends StatefulWidget {
  final Orchard orchard;

  const _MapPage({required this.orchard});

  @override
  State<_MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<_MapPage> {
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.orchard.mapPath;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailHeader(
                title: 'Plan · ${widget.orchard.name}',
                actions: [
                  HeaderAction(
                    icon: PhosphorIconsBold.arrowsIn,
                    label: 'Réinitialiser le zoom',
                    onTap: () => _transform.value = Matrix4.identity(),
                  ),
                ],
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(top: 8.h, bottom: 8.h),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4D6D0),
                    border: AppBorders.full,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadow.sm,
                  ),
                  child: path == null
                      ? const EmptyState(
                          icon: PhosphorIconsBold.mapTrifold,
                          text: 'Aucun plan pour ce verger',
                        )
                      : InteractiveViewer(
                          transformationController: _transform,
                          minScale: 1,
                          maxScale: 8,
                          child: SizedBox.expand(
                            child: Image.file(
                              File(path),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const EmptyState(
                                icon: PhosphorIconsBold.imageBroken,
                                text: 'Image du plan introuvable',
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Text(
                  'Pincez pour zoomer, glissez pour vous déplacer',
                  textAlign: TextAlign.center,
                  style: TextStyles.placeholder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
