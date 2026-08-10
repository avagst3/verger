import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/cards/orchard_card.dart';
import 'package:verger/ui/widgets/inputs/app_text_field.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaterialApp(
        theme: themeData,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en', 'US'), // English
          Locale('fr', 'FR'), // French
        ],
        // If you want the whole app to default to French:
        locale: const Locale('fr', 'FR'),
        home: Scaffold(
          body: Container(
            width: double.maxFinite,
            padding: EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 12,
                children: [
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.md,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.sm,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.lg,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.md,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    onTap: () {},
                  ),

                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.md,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.sm,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.md,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  AppButton(
                    label: "Button",
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    isExpanded: true,
                    onTap: () {},
                  ),
                  Text("LOGO text", style: TextStyles.logo),
                  Text("H1 text", style: TextStyles.h1),
                  Text("H2 text", style: TextStyles.h2),
                  Text("H3 text", style: TextStyles.h3),
                  Text("Buton text", style: TextStyles.button),
                  Text("H4 text", style: TextStyles.h4),
                  Text("Body text", style: TextStyles.body),
                  AppTextFormField(
                    label: "Text form field",
                    placeholder: "a text form field",
                  ),
                  OrchardCard(),
                  AppTextField(placeholder: "A single text field"),
                ],
              ),
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
