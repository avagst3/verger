import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/inputs/app_text_field.dart';

/// Search field + "Rechercher" button. Filters live while typing.
class SearchRow extends StatefulWidget {
  final String placeholder;
  final ValueChanged<String> onSearch;

  const SearchRow({
    super.key,
    required this.placeholder,
    required this.onSearch,
  });

  @override
  State<SearchRow> createState() => _SearchRowState();
}

class _SearchRowState extends State<SearchRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        spacing: 8.w,
        children: [
          Expanded(
            child: AppTextField(
              placeholder: widget.placeholder,
              controller: _controller,
              onChanged: widget.onSearch,
              onSubmitted: widget.onSearch,
              textInputAction: TextInputAction.search,
            ),
          ),
          AppButton(
            label: 'Rechercher',
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.md,
            onTap: () {
              FocusScope.of(context).unfocus();
              widget.onSearch(_controller.text);
            },
          ),
        ],
      ),
    );
  }
}
