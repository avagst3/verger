import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/ui/theme/color_extention.dart';
import 'package:verger/ui/widgets/message/app_snack_bar_template.dart';

class AppSnackBar {
  AppSnackBar._();
  static SnackBar info(String message, BuildContext context) =>
      createAppSnackBar(
        message: message,
        icon: PhosphorIconsBold.info,
        bgColor: Theme.of(context).extension<VergerColors>()?.info,
      );
  static SnackBar error(String message, BuildContext context) =>
      createAppSnackBar(
        message: message,
        icon: PhosphorIconsBold.xCircle,
        bgColor: Theme.of(context).colorScheme.error,
      );
  static SnackBar success(String message, BuildContext context) =>
      createAppSnackBar(
        message: message,
        icon: PhosphorIconsBold.checkCircle,
        bgColor: Theme.of(context).extension<VergerColors>()?.success,
      );
  static SnackBar warning(String message, BuildContext context) =>
      createAppSnackBar(
        message: message,
        icon: PhosphorIconsBold.warning,
        bgColor: Theme.of(context).extension<VergerColors>()?.warning,
      );
}
