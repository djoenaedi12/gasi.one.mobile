import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_spacing.dart';
import '../design_system/foundations/app_typography.dart';
import '../localization/l10n/app_localizations.dart';
import 'attachment_dialog.dart';
import 'attachment_labels.dart';

class AttachmentsView extends StatelessWidget {
  const AttachmentsView({
    super.key,
    required this.title,
    required this.attachments,
    required this.download,
    this.showTitle = true,
    this.requirements = const [],
  });

  final String title;
  final List<RequestAttachment> attachments;
  final bool showTitle;
  final List<RequestAttachmentRequirement> requirements;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (showTitle)
          AppText(
            title,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        if (requirements.isNotEmpty)
          AttachmentRequirementsLabel(requirements: requirements),
        if (attachments.isEmpty)
          AppText(
            AppLocalizations.of(context).noAttachments,
            tone: AppTextTone.muted,
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              for (final attachment in attachments)
                InkWell(
                  onTap: () => showAttachmentDialog(
                    context,
                    attachment: attachment,
                    load: () => download(attachment),
                  ),
                  child: DefaultTextStyle.merge(
                    style: AppTypography.of(context).bodyMedium!
                        .copyWith(color: colors.primary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: AttachmentLabel(attachment: attachment),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
