import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/feedback/app_snackbar.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';
import 'request_attachment_files.dart';
import 'request_attachment_preview_dialog.dart';

class RequestAttachmentsView extends StatefulWidget {
  const RequestAttachmentsView({
    super.key,
    required this.title,
    required this.attachments,
    required this.download,
  });

  final String title;
  final List<RequestAttachment> attachments;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  State<RequestAttachmentsView> createState() => _RequestAttachmentsViewState();
}

class _RequestAttachmentsViewState extends State<RequestAttachmentsView> {
  RequestAttachment? _downloading;

  Future<void> _download(RequestAttachment attachment) async {
    if (_downloading != null) return;
    setState(() => _downloading = attachment);
    try {
      final result = await widget.download(attachment);
      if (!mounted) return;
      switch (result) {
        case Success<List<int>>(:final data):
          await saveRequestAttachment(attachment, data);
        case FailureResult<List<int>>():
          _showError();
      }
    } catch (_) {
      if (mounted) _showError();
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  void _showError() => AppSnackbar.error(
    context,
    RequestLocalizations.of(context).attachmentDownloadFailed,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.attachments.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          AppText(
            widget.title,
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
          AppText(
            RequestLocalizations.of(context).noAttachments,
            tone: AppTextTone.muted,
          ),
        ],
      );
    }
    return ExpansionTile(
      title: Text(widget.title),
      children: [
        for (final attachment in widget.attachments)
          ListTile(
            leading: const Icon(Icons.attach_file),
            title: Text(attachment.name),
            onTap: _downloading == null && isImageAttachment(attachment)
                ? () => showRequestAttachmentPreview(
                    context,
                    attachment: attachment,
                    load: () => widget.download(attachment),
                  )
                : null,
            trailing: identical(_downloading, attachment)
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    tooltip: RequestLocalizations.of(context)
                        .downloadAttachment,
                    icon: const Icon(Icons.file_download_outlined),
                    onPressed: _downloading == null
                        ? () => _download(attachment)
                        : null,
                  ),
          ),
      ],
    );
  }
}
