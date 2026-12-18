import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/surfaces/app_card.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../pickers/picker_definition.dart';
import '../localization/request_localizations.dart';
import 'request_attachment_files.dart';
import 'request_attachment_preview_dialog.dart';

class RequestFormSection extends StatelessWidget {
  const RequestFormSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppText(title, variant: AppTextVariant.title),
        ...children,
      ],
    ),
  );
}

/// A labeled value for read-only request details.
class RequestDetailValue extends StatelessWidget {
  const RequestDetailValue(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        AppText(
          label,
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
        ),
        AppText(value == null || value.trim().isEmpty ? '—' : value),
      ],
    );
  }
}

/// Custom fields keep their installed string wire values. The feature owns the
/// draft map, so errors and rebuilds do not discard entered values.
class RequestCustomFieldsSection extends StatelessWidget {
  const RequestCustomFieldsSection({
    super.key,
    required this.fields,
    required this.values,
    required void Function(int, String?) this.onChanged,
    this.editing = false,
  }) : savedLabels = const {};

  const RequestCustomFieldsSection.readOnly({
    super.key,
    required this.fields,
    required this.values,
    this.savedLabels = const {},
  }) : editing = false,
       onChanged = null;

  final List<CustomFieldDefinition> fields;
  final Map<int, String?> values;
  final void Function(int, String?)? onChanged;
  final bool editing;
  final Map<int, String> savedLabels;
  String? _validate(
    BuildContext context,
    CustomFieldDefinition field,
    String? value,
  ) {
    final strings = RequestLocalizations.of(context);
    if (value == null || value.isEmpty) {
      return field.required ? strings.requiredField : null;
    }
    if (field.minLength != null && value.length < field.minLength! ||
        field.maxLength != null && value.length > field.maxLength!) {
      return strings.invalidValue;
    }
    if (field.type == 'INT' && int.tryParse(value) == null ||
        field.type == 'DOUBLE' && double.tryParse(value) == null) {
      return strings.invalidValue;
    }
    if (field.type == 'DATE') {
      final parsed = DateTime.tryParse(value);
      if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
          parsed == null ||
          parsed.toIso8601String().substring(0, 10) != value) {
        return strings.invalidValue;
      }
    }
    if (field.type == 'TIME' &&
        !RegExp(r'^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$').hasMatch(value)) {
      return strings.invalidValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (onChanged == null) {
      final fieldsById = {for (final field in fields) field.id: field};
      return Column(
        children: [
          for (final entry in values.entries)
            ListTile(
              title: Text(
                fieldsById[entry.key]?.name ??
                    savedLabels[entry.key] ??
                    '#${entry.key}',
              ),
              subtitle: Text(
                _displayValue(context, fieldsById[entry.key], entry.value),
              ),
            ),
        ],
      );
    }
    return Column(
      children: [
        for (final field in fields)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _field(context, field, onChanged!),
          ),
      ],
    );
  }

  String _displayValue(
    BuildContext context,
    CustomFieldDefinition? field,
    String? value,
  ) {
    if (value == null || value.isEmpty) return '—';
    if (field != null) {
      for (final option in _options(context, field)) {
        if (option.value == value) return option.label;
      }
    }
    return value;
  }

  List<CustomFieldOption> _options(
    BuildContext context,
    CustomFieldDefinition field,
  ) => field.type == 'BOOL'
      ? [
          CustomFieldOption('1', RequestLocalizations.of(context).yes),
          CustomFieldOption('0', RequestLocalizations.of(context).no),
        ]
      : field.options;

  Widget _field(
    BuildContext context,
    CustomFieldDefinition field,
    void Function(int, String?) onChanged,
  ) {
    final value = values.containsKey(field.id)
        ? values[field.id]
        : field.defaultValue;
    final enabled = !editing || field.editable;
    if (const ['BOOL', 'LIST', 'ENUMERATION'].contains(field.type)) {
      final options = {
        for (final option in _options(context, field))
          option.value: option.label,
      };
      if (value != null) options.putIfAbsent(value, () => value);
      return DropdownButtonFormField<String>(
        key: ValueKey(field.id),
        initialValue: value,
        decoration: InputDecoration(labelText: field.name),
        items: [
          for (final option in options.entries)
            DropdownMenuItem(value: option.key, child: Text(option.value)),
        ],
        onChanged: enabled ? (v) => onChanged(field.id, v) : null,
        validator: enabled ? (v) => _validate(context, field, v) : null,
        onSaved: enabled ? (v) => onChanged(field.id, v) : null,
      );
    }
    return TextFormField(
      key: ValueKey(field.id),
      initialValue: value,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: field.name,
        hintText: field.type == 'DATE'
            ? 'yyyy-MM-dd'
            : field.type == 'TIME'
            ? 'HH:mm'
            : null,
      ),
      maxLines: field.type == 'TEXT_AREA' ? 4 : 1,
      keyboardType: const ['INT', 'DOUBLE'].contains(field.type)
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : TextInputType.text,
      onChanged: (v) => onChanged(field.id, v),
      onSaved: enabled ? (v) => onChanged(field.id, v) : null,
      validator: enabled ? (v) => _validate(context, field, v) : null,
    );
  }
}

class RequestAttachmentsField extends StatefulWidget {
  const RequestAttachmentsField({
    super.key,
    required this.repository,
    required this.pickers,
    required this.attachments,
    required this.onChanged,
    this.onUploadingChanged,
  });
  final AttachmentRepository repository;
  final PickerLauncher pickers;
  final List<RequestAttachment> attachments;
  final ValueChanged<List<RequestAttachment>> onChanged;
  final ValueChanged<bool>? onUploadingChanged;
  @override
  State<RequestAttachmentsField> createState() =>
      _RequestAttachmentsFieldState();
}

class _RequestAttachmentsFieldState extends State<RequestAttachmentsField> {
  bool _busy = false;
  bool _failed = false;
  Future<void> _add() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    widget.onUploadingChanged?.call(true);
    try {
      final file = await widget.pickers.open<RequestAttachmentSelection>(
        context,
        RequestPickerKeys.attachment,
        request: PickerRequest(
          title: RequestLocalizations.of(context).attachmentSource,
        ),
      );
      if (!mounted) return;
      if (file != null) {
        final result = await widget.repository.upload(
          path: file.path,
          name: file.name,
          contentType: file.contentType,
        );
        if (!mounted) return;
        if (result case Success<RequestAttachment>(:final data)) {
          widget.onChanged([
            ...widget.attachments.where((item) => item.id != data.id),
            data,
          ]);
        } else {
          _failed = true;
        }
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

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppButton.outline(
        label: RequestLocalizations.of(context).addAttachment,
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
          title: Text(attachment.name),
          onTap: !_busy && isImageAttachment(attachment)
              ? () => showRequestAttachmentPreview(
                  context,
                  attachment: attachment,
                  load: () => widget.repository.download(attachment.name),
                )
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            color: context.appColors.destructiveText,
            tooltip: RequestLocalizations.of(context).removeAttachment,
            padding: EdgeInsets.zero,
            alignment: AlignmentDirectional.centerEnd,
            onPressed: _busy
                ? null
                : () => widget.onChanged(
                    widget.attachments
                        .where((item) => item.id != attachment.id)
                        .toList(),
                  ),
          ),
        ),
      if (_failed)
        AppText(
          RequestLocalizations.of(context).attachmentUploadFailed,
          tone: AppTextTone.error,
        ),
    ],
  );
}
