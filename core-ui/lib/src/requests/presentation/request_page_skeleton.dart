import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../localization/l10n/app_localizations.dart';

/// Loading content that follows the normal request page section layout.
class RequestPageSkeleton extends StatelessWidget {
  const RequestPageSkeleton({
    super.key,
    required this.sections,
    this.showMetadata = false,
  });

  final List<Widget> sections;
  final bool showMetadata;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).loading,
    excludeSemantics: true,
    child: AppSkeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (showMetadata)
            const ListTile(
              title: Bone.text(width: 144),
              subtitle: Bone.text(width: 104),
              trailing: Bone(width: 72, height: 24, uniRadius: AppRadius.lg),
            ),
          ...sections,
        ],
      ),
    ),
  );
}
