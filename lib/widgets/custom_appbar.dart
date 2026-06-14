import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CimaxAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showLogo;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;

  const CimaxAppBar({
    super.key,
    this.title,
    this.showLogo = false,
    this.actions,
    this.leading,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.bgMain,
      elevation: 0,
      leading: showBack
          ? IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      )
          : leading,
      title: showLogo
          ? RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'CI',
              style: AppTextStyles.appBarTitle,
            ),
            TextSpan(
              text: 'MAX',
              style: AppTextStyles.appBarTitle.copyWith(
                color: AppColors.primaryLight,
              ),
            ),
          ],
        ),
      )
          : title != null
          ? Text(title!, style: AppTextStyles.headlineSmall)
          : null,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}