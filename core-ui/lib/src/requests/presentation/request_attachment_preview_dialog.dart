import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../../pickers/picker_header.dart';
import '../localization/request_localizations.dart';
import 'request_attachment_files.dart';

Future<void> showRequestAttachmentPreview(
  BuildContext context, {
  required RequestAttachment attachment,
  required Future<Result<List<int>>> Function() load,
}) => showDialog<void>(
  context: context,
  barrierColor: AppColors.scrim,
  builder: (_) =>
      _RequestAttachmentPreviewDialog(attachment: attachment, load: load),
);

class _RequestAttachmentPreviewDialog extends StatefulWidget {
  const _RequestAttachmentPreviewDialog({
    required this.attachment,
    required this.load,
  });

  final RequestAttachment attachment;
  final Future<Result<List<int>>> Function() load;

  @override
  State<_RequestAttachmentPreviewDialog> createState() =>
      _RequestAttachmentPreviewDialogState();
}

class _RequestAttachmentPreviewDialogState
    extends State<_RequestAttachmentPreviewDialog> {
  final _viewer = GlobalKey();
  final _transformation = TransformationController();
  Uint8List? _bytes;
  Failure? _failure;
  String? _actionError;
  int _quarterTurns = 0;
  bool _acting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _bytes = null;
      _failure = null;
    });
    Result<List<int>> result;
    try {
      result = await widget.load();
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (!mounted) return;
    setState(() {
      switch (result) {
        case Success<List<int>>(:final data) when data.isNotEmpty:
          _bytes = Uint8List.fromList(data);
        case Success<List<int>>():
          _failure = const InvalidResponseFailure();
        case FailureResult<List<int>>(:final failure):
          _failure = failure;
      }
    });
  }

  void _toggleZoom() {
    final size = _viewer.currentContext?.size;
    if (size == null) return;
    final zoom = _transformation.value.getMaxScaleOnAxis() > 1 ? 1.0 : 2.0;
    _transformation.value = Matrix4.diagonal3Values(zoom, zoom, 1)
      ..setTranslationRaw(
        (1 - zoom) * size.width / 2,
        (1 - zoom) * size.height / 2,
        0,
      );
  }

  void _rotate() {
    _transformation.value = Matrix4.identity();
    setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  }

  Future<void> _perform(
    Future<void> Function(Uint8List) action,
    String errorMessage,
  ) async {
    final bytes = _bytes;
    if (bytes == null || _acting) return;
    setState(() {
      _acting = true;
      _actionError = null;
    });
    try {
      await action(bytes);
    } catch (_) {
      if (mounted) setState(() => _actionError = errorMessage);
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _share(BuildContext buttonContext, Uint8List bytes) async {
    final box = buttonContext.findRenderObject();
    final origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final name = requestAttachmentFileName(widget.attachment);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            mimeType: requestAttachmentMimeType(widget.attachment),
            name: name,
          ),
        ],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final colors = context.appColors;
    final canAct = _bytes != null && !_acting;
    return AppDialog(
      maxWidth: 520,
      borderRadius: AppRadius.lg,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      header: PickerHeader.dialog(title: strings.attachment),
      body: AspectRatio(aspectRatio: 3 / 4, child: _image(context, strings)),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_actionError case final message?)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppText(message, tone: AppTextTone.error),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ValueListenableBuilder<Matrix4>(
                  valueListenable: _transformation,
                  builder: (context, matrix, _) {
                    final zoomed = matrix.getMaxScaleOnAxis() > 1;
                    return IconButton(
                      icon: Icon(
                        zoomed ? Icons.zoom_out_rounded : Icons.zoom_in_rounded,
                      ),
                      color: colors.mutedForeground,
                      tooltip: zoomed
                          ? strings.attachmentZoomOut
                          : strings.attachmentZoomIn,
                      onPressed: canAct ? _toggleZoom : null,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.rotate_right_rounded),
                  color: colors.mutedForeground,
                  tooltip: strings.rotateAttachment,
                  onPressed: canAct ? _rotate : null,
                ),
                Builder(
                  builder: (buttonContext) => IconButton(
                    icon: const Icon(Icons.file_upload_outlined),
                    color: colors.mutedForeground,
                    tooltip: strings.shareAttachment,
                    onPressed: canAct
                        ? () => _perform(
                            (bytes) => _share(buttonContext, bytes),
                            strings.attachmentShareFailed,
                          )
                        : null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.file_download_outlined),
                  color: colors.mutedForeground,
                  tooltip: strings.downloadAttachment,
                  onPressed: canAct
                      ? () => _perform(
                          (bytes) =>
                              saveRequestAttachment(widget.attachment, bytes),
                          strings.attachmentDownloadFailed,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(BuildContext context, RequestLocalizations strings) {
    if (_failure case final failure?) {
      return Center(
        child: SingleChildScrollView(
          child: AppErrorView(
            message: failure.localizedMessage(AppLocalizations.of(context)),
            actionLabel: strings.retry,
            onAction: _load,
          ),
        ),
      );
    }
    final bytes = _bytes;
    return ColoredBox(
      color: context.appColors.surface,
      child: bytes == null
          ? const AppSkeleton(
              child: Center(child: Icon(Icons.image_outlined, size: 64)),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                InteractiveViewer(
                  key: _viewer,
                  transformationController: _transformation,
                  maxScale: 4,
                  child: RotatedBox(
                    quarterTurns: _quarterTurns,
                    child: Image.memory(
                      bytes,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Center(
                        child: AppText(strings.attachmentPreviewFailed),
                      ),
                    ),
                  ),
                ),
                if (widget.attachment.metadata case final metadata?)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _metadataOverlay(context, metadata),
                  ),
              ],
            ),
    );
  }

  Widget _metadataOverlay(
    BuildContext context,
    RequestAttachmentMetadata metadata,
  ) {
    final lines = [
      if (metadata.latitude != null && metadata.longitude != null)
        '${metadata.latitude}, ${metadata.longitude}',
      ?metadata.address,
      if (metadata.createdAt case final createdAt?)
        DateFormat(
          'd MMM y, HH:mm',
          Localizations.localeOf(context).toLanguageTag(),
        ).format(createdAt.toLocal()),
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: ColoredBox(
        color: AppColors.scrim,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in lines)
                Text(
                  line,
                  style: AppTypography.of(context).bodySmall
                      ?.copyWith(color: AppColors.light.primaryForeground),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
