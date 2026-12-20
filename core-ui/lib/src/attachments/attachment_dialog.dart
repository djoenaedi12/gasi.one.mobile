import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../design_system/components/buttons/app_button.dart';
import '../design_system/components/dialogs/app_dialog.dart';
import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_radius.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';
import '../pickers/picker_header.dart';
import 'attachment_files.dart';
import 'attachment_preview_dialog.dart';

/// Opens the image preview or a file action dialog for other attachment types.
Future<void> showAttachmentDialog(
  BuildContext context, {
  required RequestAttachment attachment,
  required Future<Result<List<int>>> Function() load,
}) {
  if (isImageAttachment(attachment)) {
    return showAttachmentPreview(context, attachment: attachment, load: load);
  }
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (_) =>
        _DocumentAttachmentDialog(attachment: attachment, load: load),
  );
}

enum _FileAction { share, download }

class _DocumentAttachmentDialog extends StatefulWidget {
  const _DocumentAttachmentDialog({
    required this.attachment,
    required this.load,
  });

  final RequestAttachment attachment;
  final Future<Result<List<int>>> Function() load;

  @override
  State<_DocumentAttachmentDialog> createState() =>
      _DocumentAttachmentDialogState();
}

class _DocumentAttachmentDialogState extends State<_DocumentAttachmentDialog> {
  List<int>? _bytes;
  _FileAction? _activeAction;
  String? _error;

  Future<void> _perform(BuildContext buttonContext, _FileAction action) async {
    if (_activeAction != null) return;
    final strings = AppLocalizations.of(context);
    final errorMessage = action == _FileAction.share
        ? strings.attachmentShareFailed
        : strings.attachmentDownloadFailed;
    setState(() {
      _activeAction = action;
      _error = null;
    });
    try {
      if (_bytes == null) {
        final result = await widget.load();
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        if (result case Success<List<int>>(:final data)) {
          _bytes = data;
        } else {
          setState(() => _error = errorMessage);
          return;
        }
      }
      if (!mounted || !buttonContext.mounted) return;
      final bytes = _bytes!;
      switch (action) {
        case _FileAction.share:
          await shareAttachment(buttonContext, widget.attachment, bytes);
        case _FileAction.download:
          await saveAttachment(widget.attachment, bytes);
      }
    } catch (_) {
      if (mounted) setState(() => _error = errorMessage);
    } finally {
      if (mounted) setState(() => _activeAction = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AppDialog(
      maxWidth: 520,
      borderRadius: AppRadius.lg,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      header: PickerHeader.dialog(title: strings.attachment),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            AppText(attachmentFileName(widget.attachment)),
            if (widget.attachment.documentType case final type?)
              AppText(
                type,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            if (_error case final message?)
              AppText(message, tone: AppTextTone.error),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(
              child: Builder(
                builder: (context) => AppButton.neutralOutline(
                  label: strings.shareFile,
                  icon: Icons.file_upload_outlined,
                  isLoading: _activeAction == _FileAction.share,
                  onPressed: _activeAction == null
                      ? () => _perform(context, _FileAction.share)
                      : null,
                ),
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) => AppButton.neutralOutline(
                  label: strings.downloadFile,
                  icon: Icons.file_download_outlined,
                  isLoading: _activeAction == _FileAction.download,
                  onPressed: _activeAction == null
                      ? () => _perform(context, _FileAction.download)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
