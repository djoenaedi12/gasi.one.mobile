import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../design_system/components/dialogs/app_dialog.dart';
import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';
import 'attachment_dialog.dart';
import 'attachments_view.dart';

/// Opens a single attachment directly, or the shared list for multiple files.
class AttachmentButton extends StatelessWidget {
  const AttachmentButton({
    super.key,
    required this.attachments,
    required this.download,
  });

  final List<RequestAttachment> attachments;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    final strings = AppLocalizations.of(context);
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              child: AppText(strings.attachment, tone: AppTextTone.muted),
            ),
            Expanded(
              child: AppText(
                strings.viewAttachment(attachments.length),
                variant: AppTextVariant.label,
                tone: AppTextTone.primary,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    if (attachments.length == 1) {
      final attachment = attachments.single;
      await showAttachmentDialog(
        context,
        attachment: attachment,
        load: () => download(attachment),
      );
      return;
    }

    final strings = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (_) => AppDialog(
        header: AppDialogHeader(title: strings.attachment),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AttachmentsView(
            title: strings.attachment,
            attachments: attachments,
            download: download,
            showTitle: false,
          ),
        ),
      ),
    );
  }
}
