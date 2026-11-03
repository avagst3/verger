import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:verger/state/common/form_submit_cubit.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';

/// Full-page creation form: back + `[ title ]`, scrollable fields and the
/// submit button pinned at the bottom. Expects a [FormSubmitCubit] above it;
/// shows [successMessage] and pops on success, shows the error otherwise.
class FormPage extends StatelessWidget {
  final String title;
  final String submitLabel;
  final String successMessage;
  final VoidCallback onSubmit;
  final List<Widget> children;

  /// Value returned to the pushing page when the form succeeds.
  final Object? Function()? result;

  const FormPage({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.successMessage,
    required this.onSubmit,
    required this.children,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FormSubmitCubit, FormSubmitState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
        if (state.status == FormStatus.success) {
          messenger.showSnackBar(AppSnackBar.success(successMessage, context));
          Navigator.of(context).pop(result?.call());
        } else if (state.status == FormStatus.failure) {
          messenger.showSnackBar(
            AppSnackBar.error(state.error ?? 'Erreur', context),
          );
        }
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(title: title, showBack: true),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 20.h,
                      children: children,
                    ),
                  ),
                ),
                AppButton(
                  label: submitLabel,
                  variant: AppButtonVariant.primary,
                  size: AppButtonSize.lg,
                  isExpanded: true,
                  onTap: state.status == FormStatus.submitting
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          onSubmit();
                        },
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
