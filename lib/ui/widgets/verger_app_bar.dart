import 'package:flutter/material.dart';
import 'package:verger/ui/theme/const.dart'; // Assuming titleStyle is here

class VergerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onLeadingPressed;
  final bool showBackButton;

  const VergerAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onLeadingPressed,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 80,
      centerTitle: false,
      title: Text(
        title,
        style: titleStyle(context),
        overflow: TextOverflow.ellipsis,
      ),
      leading: showBackButton
          ? IconButton(
              onPressed: onLeadingPressed ?? () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 40,
              ),
            )
          : null,
      actions: actions,
      backgroundColor: Colors.transparent,
      elevation: 0,
      // This replicates the custom bottom border you had
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: Colors.grey[300], height: 1.0),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(81.0);
}
