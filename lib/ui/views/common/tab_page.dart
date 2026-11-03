import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/common/search_row.dart';

/// Layout of a tab page: `[ title ]` header, search row and the content.
class TabPage extends StatelessWidget {
  final String title;
  final Widget? action;
  final String searchPlaceholder;
  final ValueChanged<String> onSearch;
  final Widget child;

  const TabPage({
    super.key,
    required this.title,
    this.action,
    required this.searchPlaceholder,
    required this.onSearch,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(title: title, action: action),
          SearchRow(placeholder: searchPlaceholder, onSearch: onSearch),
          SizedBox(height: 8.h),
          Expanded(child: child),
        ],
      ),
    );
  }
}
