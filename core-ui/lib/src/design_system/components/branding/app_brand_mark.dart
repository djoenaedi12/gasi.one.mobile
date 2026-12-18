import 'package:flutter/material.dart';

/// Shared asset logo used by the splash and authentication pages.
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/branding/logo.png',
    package: 'gasione_core_ui',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'GASI:One',
  );
}
