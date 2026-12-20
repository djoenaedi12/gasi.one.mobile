import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../design_system/components/buttons/app_button.dart';
import '../design_system/components/inputs/app_field_error.dart';
import '../design_system/components/typography/app_text.dart';
import '../design_system/foundations/app_colors.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';
import '../pickers/app_picker_dialog.dart';
import '../pickers/picker_definition.dart';
import 'attachment_dialog.dart';
import 'attachment_labels.dart';

/// Multiple attachments with optional configured document classifications.
/// Mandatory document types participate in the enclosing Form validation.
class AttachmentsField extends StatefulWidget {
  const AttachmentsField({
    super.key,
    required this.repository,
    required this.pickers,
    required this.attachments,
    required this.onChanged,
    this.onUploadingChanged,
    this.requirements = const [],
    this.uploadParameters = const {},
  });

  final AttachmentRepository repository;
  final PickerLauncher pickers;
  final List<RequestAttachment> attachments;
  final ValueChanged<List<RequestAttachment>> onChanged;
  final ValueChanged<bool>? onUploadingChanged;
  final List<RequestAttachmentRequirement> requirements;
  final Map<String, String> uploadParameters;

  @override
  State<AttachmentsField> createState() => _AttachmentsFieldState();
}

class _AttachmentsFieldState extends State<AttachmentsField> {
  final _formKey = GlobalKey<FormFieldState<List<RequestAttachment>>>();
  bool _busy = false;
  bool _failed = false;

  Future<RequestAttachmentRequirement?> _pickDocumentType() {
    final strings = AppLocalizations.of(context);
    return AppPickerDialog.show<RequestAttachmentRequirement>(
      context,
      title: strings.attachmentDocumentType,
      shrinkWrap: true,
      builder: (dialogContext) => ListView(
        shrinkWrap: true,
        children: [
          for (final requirement in widget.requirements)
            _documentTypeTile(dialogContext, requirement),
        ],
      ),
    );
  }

  Widget _documentTypeTile(
    BuildContext context,
    RequestAttachmentRequirement requirement,
  ) {
    final count = requirement.uploadedCount(widget.attachments);
    final colors = context.appColors;
    return ListTile(
      leading: Icon(
        count > 0 ? Icons.check_circle : Icons.description_outlined,
        color: count > 0 ? colors.successText : colors.mutedForeground,
      ),
      title: Text(
        requirement.mandatory
            ? '${requirement.document} *'
            : requirement.document,
      ),
      trailing: count > 0 ? Text('$count') : null,
      onTap: () => Navigator.pop(context, requirement),
    );
  }

  void _changeAttachments(List<RequestAttachment> attachments) {
    _formKey.currentState?.didChange(attachments);
    widget.onChanged(attachments);
  }

  Future<void> _add() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    widget.onUploadingChanged?.call(true);
    try {
      RequestAttachmentRequirement? requirement;
      if (widget.requirements.isNotEmpty) {
        requirement = await _pickDocumentType();
        if (!mounted || requirement == null) return;
      }
      final file = await widget.pickers.open<RequestAttachmentSelection>(
        context,
        RequestPickerKeys.attachment,
        request: PickerRequest(
          title: AppLocalizations.of(context).attachmentSource,
        ),
      );
      if (!mounted || file == null) return;
      final result = await widget.repository.upload(
        path: file.path,
        name: file.name,
        contentType: file.contentType,
        documentType: requirement?.document,
        parameters: widget.uploadParameters,
      );
      if (!mounted) return;
      if (result case Success<RequestAttachment>(:final data)) {
        _changeAttachments([
          ...widget.attachments.where((item) => item.id != data.id),
          data,
        ]);
      } else {
        _failed = true;
      }
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onUploadingChanged?.call(false);
      }
    }
  }

  String? _validate() {
    final missing = RequestAttachmentRequirement.missingRequired(
      widget.requirements,
      widget.attachments,
    );
    if (missing.isEmpty) return null;
    return AppLocalizations.of(context).missingRequiredAttachments(
      missing.map((requirement) => requirement.document).join(', '),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.requirements.isEmpty) return _buildContent(context);
    return FormField<List<RequestAttachment>>(
      key: _formKey,
      initialValue: widget.attachments,
      validator: (_) => _validate(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) => _buildContent(context, errorText: field.errorText),
    );
  }

  Widget _buildContent(BuildContext context, {String? errorText}) => Column(
    children: [
      if (widget.requirements.isNotEmpty) ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AttachmentRequirementsLabel(requirements: widget.requirements),
        ),
        const SizedBox(height: AppSpacing.xs),
      ],
      AppButton.outline(
        label: AppLocalizations.of(context).addAttachment,
        icon: Icons.add,
        expand: true,
        isLoading: _busy,
        onPressed: _add,
      ),
      for (final attachment in widget.attachments)
        ListTile(
          contentPadding: const EdgeInsetsDirectional.only(
            start: AppSpacing.md,
          ),
          title: AttachmentLabel(attachment: attachment),
          onTap: !_busy
              ? () => showAttachmentDialog(
                  context,
                  attachment: attachment,
                  load: () => widget.repository.download(attachment.name),
                )
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            color: context.appColors.destructiveText,
            tooltip: AppLocalizations.of(context).removeAttachment,
            padding: EdgeInsets.zero,
            alignment: AlignmentDirectional.centerEnd,
            onPressed: _busy
                ? null
                : () => _changeAttachments(
                    widget.attachments
                        .where((item) => item.id != attachment.id)
                        .toList(),
                  ),
          ),
        ),
      if (_failed)
        AppText(
          AppLocalizations.of(context).attachmentUploadFailed,
          tone: AppTextTone.error,
        ),
      if (errorText != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppFieldError(errorText),
        ),
    ],
  );
}
