import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';

/// Applies the design-system checkbox style to a standalone control or form tile.
class AppCheckboxTheme extends StatelessWidget {
  const AppCheckboxTheme({
    required this.child,
    this.hasError = false,
    super.key,
  });

  final Widget child;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return CheckboxTheme(
      data: CheckboxTheme.of(context).copyWith(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xs)),
        ),
        checkColor: WidgetStatePropertyAll(colors.primaryForeground),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) return Colors.transparent;
          if (states.contains(WidgetState.disabled)) return colors.muted;
          return hasError ? colors.destructive : colors.primary;
        }),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? Colors.transparent
                : hasError
                ? colors.destructiveText
                : colors.input,
          ),
        ),
      ),
      child: child,
    );
  }
}
