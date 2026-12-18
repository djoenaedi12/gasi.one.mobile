import 'package:flutter/material.dart';

/// Reusable trailing action for an obscured password input.
class AppPasswordVisibilityButton extends StatelessWidget {
  const AppPasswordVisibilityButton({
    required this.obscured,
    required this.showLabel,
    required this.hideLabel,
    required this.onPressed,
    super.key,
  });

  final bool obscured;
  final String showLabel;
  final String hideLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: obscured ? showLabel : hideLabel,
    onPressed: onPressed,
    icon: Icon(
      obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
    ),
  );
}
