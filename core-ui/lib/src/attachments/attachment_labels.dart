import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../design_system/components/surfaces/app_badge.dart';
import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';

/// Shows the configured document type alongside the uploaded file name.
class AttachmentLabel extends StatelessWidget {
  const AttachmentLabel({super.key, required this.attachment});

  final RequestAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final documentType = attachment.documentType;
    if (documentType == null) return Text(attachment.name);
    final colors = context.appColors;
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Flexible(
          child: AppBadge(
            label: documentType,
            backgroundColor: colors.muted,
            foregroundColor: colors.mutedForeground,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            attachment.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class AttachmentRequirementsLabel extends StatelessWidget {
  const AttachmentRequirementsLabel({super.key, required this.requirements});

  final List<RequestAttachmentRequirement> requirements;

  @override
  Widget build(BuildContext context) {
    final labels = requirements.map(
      (item) => item.mandatory ? '${item.document} *' : item.document,
    );
    return AppText(
      '${AppLocalizations.of(context).attachmentRequirements}: ${labels.join('; ')}',
      variant: AppTextVariant.bodySmall,
      tone: AppTextTone.muted,
    );
  }
}
