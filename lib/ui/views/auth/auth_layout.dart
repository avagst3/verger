import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

/// Shared layout of the login / register pages: header, scrollable form and
/// a footer (switch link + main button) pinned to the bottom.
class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  final String switchText;
  final String switchAction;
  final VoidCallback onSwitch;
  final String submitLabel;
  final VoidCallback? onSubmit;

  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.switchText,
    required this.switchAction,
    required this.onSwitch,
    required this.submitLabel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(title: title, showBack: true),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16.h,
                    children: [
                      Text(subtitle, style: TextStyles.body),
                      SizedBox(height: 8.h),
                      ...children,
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSwitch,
                child: Text.rich(
                  TextSpan(
                    style: TextStyles.body,
                    children: [
                      TextSpan(text: '$switchText '),
                      TextSpan(
                        text: switchAction,
                        style: TextStyle(color: primary),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              AppButton(
                label: submitLabel,
                variant: AppButtonVariant.primary,
                size: AppButtonSize.lg,
                isExpanded: true,
                onTap: onSubmit,
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
