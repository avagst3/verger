import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/state/common/watch_cubit.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/widgets/display/app_bar_text.dart';

/// `[ title ]` that always fits on one line: scaled down to show the full
/// text instead of wrapping or being cut (same rendering as tab titles).
class FitTitle extends StatelessWidget {
  final String text;

  const FitTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => AppBarText(text: text);
}

/// Back arrow + [FitTitle] + optional action icons.
class DetailHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;

  const DetailHeader({super.key, required this.title, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
      child: Row(
        spacing: 12.w,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: Semantics(
              button: true,
              label: 'Retour',
              child: PhosphorIcon(PhosphorIconsBold.arrowLeft, size: 28.r),
            ),
          ),
          Expanded(child: FitTitle(title)),
          ...actions,
        ],
      ),
    );
  }
}

/// Full page (no navigation bar): [DetailHeader] above a full-width rule,
/// a scrollable body and an optional floating button (bottom right).
class DetailPage extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? floatingAction;

  const DetailPage({
    super.key,
    required this.title,
    this.actions = const [],
    required this.children,
    this.floatingAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    border: Border(bottom: AppBorders.side),
                  ),
                  child: DetailHeader(title: title, actions: actions),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      16.h,
                      16.w,
                      floatingAction == null ? 24.h : 96.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16.h,
                      children: children,
                    ),
                  ),
                ),
              ],
            ),
            if (floatingAction != null)
              Positioned(right: 16.w, bottom: 16.h, child: floatingAction!),
          ],
        ),
      ),
    );
  }
}

/// Builds a detail page from a [WatchCubit]; shows loading / not found pages.
class WatchView<T extends Object> extends StatelessWidget {
  final String notFoundText;
  final Widget Function(BuildContext context, T data) builder;

  const WatchView({
    super.key,
    required this.notFoundText,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchCubit<T>, WatchState<T>>(
      builder: (context, state) => switch (state) {
        WatchData(:final data) => builder(context, data),
        WatchLoading() => const DetailPage(
          title: '…',
          children: [
            Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
        WatchNotFound() => DetailPage(
          title: 'Introuvable',
          children: [
            EmptyState(icon: PhosphorIconsBold.question, text: notFoundText),
          ],
        ),
        WatchError() => const DetailPage(
          title: 'Erreur',
          children: [
            EmptyState(
              icon: PhosphorIconsBold.warning,
              text: 'Impossible de charger les données',
            ),
          ],
        ),
      },
    );
  }
}
