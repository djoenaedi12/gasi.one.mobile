import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';

/// Placeholder for a labeled input or read-only value inside AppSkeleton.
class AppFieldSkeleton extends StatelessWidget {
  const AppFieldSkeleton.input({super.key, this.inputHeight = 48});

  const AppFieldSkeleton.detail({super.key}) : inputHeight = null;

  final double? inputHeight;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.xs,
    children: [
      const Bone.text(width: 96, fontSize: 14),
      if (inputHeight case final height?)
        Bone(width: double.infinity, height: height, uniRadius: AppRadius.md)
      else
        const Bone.text(width: 160, fontSize: 16),
    ],
  );
}
