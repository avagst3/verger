import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:verger/ui/widgets/button/app_button.dart';
import 'package:verger/ui/widgets/cards/fruit_card.dart';
import 'package:verger/ui/widgets/cards/orchard_card.dart';
import 'package:verger/ui/widgets/inputs/app_search_dropdown.dart';
import 'package:verger/ui/widgets/inputs/app_text_field.dart';
import 'package:verger/ui/widgets/inputs/app_text_form_field.dart';
import 'package:verger/ui/widgets/message/app_snack_bar.dart';
import 'package:verger/ui/widgets/navigation/floating_navigation_bar.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/theme/tokens.dart';

class Demo extends StatelessWidget {
  const Demo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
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
                  FruitCard(),
                  AppSearchDropdown(
                    hint: "Hello wordl",
                    items: ["item a", "item b", 'item c', "item d", "item e"],
                    onChanged: (a) {},
                  ),

                  AppButton(
                    label: "Info",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(AppSnackBar.info("Info message", context));
                    },
                  ),
                  AppButton(
                    label: "Success",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        AppSnackBar.success("Success message", context),
                      );
                    },
                  ),
                  AppButton(
                    label: "Error",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        AppSnackBar.error("Error message", context),
                      );
                    },
                  ),
                  AppButton(
                    label: "Warning",
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.lg,
                    isExpanded: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        AppSnackBar.warning("Warning message", context),
                      );
                    },
                  ),
                  SizedBox(height: 58),
                ],
              ),
            ),
          ),
          FloatingNavigationBar(),
        ],
      ),
    );
  }
}
