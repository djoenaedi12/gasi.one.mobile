import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../typography/app_text.dart';

/// Standard top bar for application pages.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    required this.title,
    this.showDivider = true,
    this.actions = const [],
    super.key,
  });

  final String title;
  final bool showDivider;
  final List<Widget> actions;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (showDivider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      title: AppText(title, variant: AppTextVariant.titleLarge),
      actions: actions,
      backgroundColor: colors.card,
      foregroundColor: colors.foreground,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      bottom: showDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: colors.border),
            )
          : null,
    );
  }
}
