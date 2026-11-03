import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/detail_page.dart';
import 'package:verger/ui/views/common/info_widgets.dart';
import 'package:verger/ui/views/settings/legal_content.dart';

/// Reading page for [legalNotice] or [termsOfUse].
class LegalView extends StatelessWidget {
  final LegalDocument document;

  const LegalView({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    return DetailPage(
      title: document.title,
      children: [
        Text(
          'Dernière mise à jour : ${document.updatedAt}',
          style: TextStyles.placeholder,
        ),
        for (final (heading, body) in document.sections)
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8.h,
              children: [
                Text(heading, style: TextStyles.h3),
                SelectableText(
                  body,
                  style: TextStyles.body.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        SizedBox(height: 16.h),
      ],
    );
  }
}
