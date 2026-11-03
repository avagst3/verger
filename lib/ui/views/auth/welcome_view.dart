import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: SvgPicture.asset('assets/images/landing.svg'),
                ),
              ),
              Text.rich(
                TextSpan(
                  style: TextStyles.h2,
                  children: [
                    const TextSpan(text: 'Bienvenue sur\n'),
                    TextSpan(
                      text: '{Verger}',
                      style: TextStyle(color: primary),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              Text(
                "L'inventaire de vos arbres et parcelles\nà portée de main.",
                textAlign: TextAlign.center,
                style: TextStyles.body,
              ),
              SizedBox(height: 48.h),
              AppButton(
                label: 'Se connecter',
                variant: AppButtonVariant.primary,
                size: AppButtonSize.lg,
                isExpanded: true,
                onTap: () => context.push(Routes.login),
              ),
              SizedBox(height: 12.h),
              AppButton(
                label: 'Créer un compte',
                variant: AppButtonVariant.outlined,
                size: AppButtonSize.lg,
                isExpanded: true,
                onTap: () => context.push(Routes.register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
