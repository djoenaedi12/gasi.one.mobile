import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';
import '../pickers/picker_definition.dart';

PickerDefinition<RequestAttachmentSelection> attachmentPicker() =>
    PickerDefinition<RequestAttachmentSelection>.dialog(
      key: RequestPickerKeys.attachment,
      shrinkWrap: true,
      contentBuilder: (_, _) => const AttachmentFilePicker(),
    );

enum _AttachmentSource {
  camera(Icons.camera_alt_outlined),
  photoLibrary(Icons.photo_library_outlined),
  files(Icons.folder_outlined);

  const _AttachmentSource(this.icon);

  final IconData icon;

  String label(AppLocalizations strings) => switch (this) {
    _AttachmentSource.camera => strings.attachmentCamera,
    _AttachmentSource.photoLibrary => strings.attachmentPhotoLibrary,
    _AttachmentSource.files => strings.attachmentFiles,
  };
}

/// Chooses one attachment from a native picker inside the shared picker dialog.
class AttachmentFilePicker extends StatefulWidget {
  const AttachmentFilePicker({super.key});

  @override
  State<AttachmentFilePicker> createState() => _AttachmentFilePickerState();
}

class _AttachmentFilePickerState extends State<AttachmentFilePicker> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _pick(_AttachmentSource source) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final file = await _select(source);
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, file);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<RequestAttachmentSelection?> _select(_AttachmentSource source) async {
    if (source == _AttachmentSource.files) {
      final file = await FilePicker.pickFile();
      return file == null ? null : _selection(file.path, file.name);
    }

    final photo = await ImagePicker().pickImage(
      source: source == _AttachmentSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 25,
      requestFullMetadata: false,
    );
    return photo == null ? null : _selection(photo.path, photo.name);
  }

  RequestAttachmentSelection _selection(String? path, String name) {
    if (path == null || path.isEmpty) {
      throw const FormatException('The attachment has no readable local path.');
    }
    return RequestAttachmentSelection(
      path: path,
      name: name,
      contentType: lookupMimeType(name) ?? 'application/octet-stream',
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final source in _AttachmentSource.values)
            ListTile(
              leading: Icon(source.icon, color: colors.primary),
              title: AppText(source.label(strings)),
              enabled: !_busy,
              onTap: _busy ? null : () => _pick(source),
            ),
          if (_failed)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppText(
                strings.attachmentSourceFailed,
                tone: AppTextTone.error,
              ),
            ),
        ],
      ),
    );
  }
}
