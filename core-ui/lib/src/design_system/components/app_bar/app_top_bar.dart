import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../typography/app_text.dart';

/// Standard top bar for application pages.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({required this.title, super.key});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      title: AppText(title, variant: AppTextVariant.titleLarge),
      backgroundColor: colors.card,
      foregroundColor: colors.foreground,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: colors.border),
      ),
    );
  }
}
