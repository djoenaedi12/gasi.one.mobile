import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';

import '../design_system/components/dialogs/app_choice_dialog.dart';
import '../design_system/components/dialogs/app_date_picker.dart';
import '../design_system/components/dialogs/app_time_picker.dart';
import '../design_system/components/inputs/app_choice_option.dart';
import '../design_system/components/inputs/app_picker_form_field.dart';
import '../design_system/components/inputs/app_text_form_field.dart';
import '../design_system/components/typography/app_detail_value.dart';
import '../design_system/foundations/app_spacing.dart';
import '../localization/l10n/app_localizations.dart';

/// Custom fields keep their installed string wire values. The feature owns the
/// draft map, so errors and rebuilds do not discard entered values.
class CustomFieldsSection extends StatelessWidget {
  const CustomFieldsSection({
    super.key,
    required this.fields,
    required this.values,
    required void Function(int, String?) this.onChanged,
  }) : savedLabels = const {};

  const CustomFieldsSection.readOnly({
    super.key,
    required this.fields,
    required this.values,
    this.savedLabels = const {},
  }) : onChanged = null;

  final List<CustomFieldDefinition> fields;
  final Map<int, String?> values;
  final void Function(int, String?)? onChanged;
  final Map<int, String> savedLabels;

  String? _validate(
    BuildContext context,
    CustomFieldDefinition field,
    String? value,
  ) {
    final strings = AppLocalizations.of(context);
    if (value == null || value.isEmpty) {
      return field.required ? strings.requiredValue : null;
    }
    if (field.minLength case final minLength? when value.length < minLength) {
      return strings.validationMinLength(field.name, minLength);
    }
    if (field.maxLength case final maxLength? when value.length > maxLength) {
      return strings.validationMaxLength(field.name, maxLength);
    }
    if (field.type == 'INT' && int.tryParse(value) == null ||
        field.type == 'DOUBLE' && double.tryParse(value) == null) {
      return strings.invalidValue;
    }
    if (field.type == 'DATE' && _parseDate(value) == null ||
        field.type == 'TIME' && _parseTime(value) == null) {
      return strings.invalidValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (onChanged == null) {
      final fieldsById = {for (final field in fields) field.id: field};
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          for (final entry in values.entries)
            AppDetailValue(
              fieldsById[entry.key]?.name ??
                  savedLabels[entry.key] ??
                  '#${entry.key}',
              _displayValue(context, fieldsById[entry.key], entry.value),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final field in fields) _field(context, field, onChanged!),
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
      if (field.type == 'DATE') {
        final date = _parseDate(value);
        if (date != null) {
          return DateFormat.yMMMd(AppLocalizations.of(context).localeName)
              .format(date);
        }
      }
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
          CustomFieldOption('1', AppLocalizations.of(context).yes),
          CustomFieldOption('0', AppLocalizations.of(context).no),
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
    final enabled = field.editable;
    final description = field.description?.trim();
    final tooltip = description == null || description.isEmpty
        ? null
        : description;
    final icon = switch (field.type) {
      'DATE' => Icons.calendar_today_outlined,
      'TIME' => Icons.schedule_outlined,
      'BOOL' || 'LIST' || 'ENUMERATION' => Icons.chevron_right,
      _ => null,
    };
    if (icon != null) {
      return AppPickerFormField<String>(
        key: ValueKey(field.id),
        label: field.name,
        tooltip: tooltip,
        value: value == '' ? null : value,
        hint: AppLocalizations.of(context).selectResource(field.name),
        labelOf: (value) => _displayValue(context, field, value),
        icon: icon,
        enabled: enabled,
        allowClear: !field.required,
        requiredIndicator: field.required,
        onPick: (context) => _pickValue(context, field, value),
        onChanged: enabled ? (v) => onChanged(field.id, v) : null,
        validator: enabled ? (v) => _validate(context, field, v) : null,
        onSaved: enabled ? (v) => onChanged(field.id, v) : null,
      );
    }
    final maxLength = field.maxLength;
    return AppTextFormField(
      key: ValueKey(field.id),
      label: field.name,
      tooltip: tooltip,
      initialValue: value,
      enabled: enabled,
      requiredIndicator: field.required,
      maxLines: field.type == 'TEXT_AREA' ? 4 : 1,
      maxLength: maxLength != null && maxLength > 0 ? maxLength : null,
      keyboardType: switch (field.type) {
        'INT' => const TextInputType.numberWithOptions(signed: true),
        'DOUBLE' => const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        'TEXT_AREA' => TextInputType.multiline,
        _ => TextInputType.text,
      },
      onChanged: enabled ? (v) => onChanged(field.id, v) : null,
      onSaved: enabled ? (v) => onChanged(field.id, v) : null,
      validator: enabled ? (v) => _validate(context, field, v) : null,
    );
  }

  Future<String?> _pickValue(
    BuildContext context,
    CustomFieldDefinition field,
    String? value,
  ) async {
    if (field.type == 'DATE') {
      final initial = _parseDate(value);
      final first = DateTime(1990);
      final last = DateTime(2050, 12, 31);
      final selected = await showAppDatePicker(
        context,
        title: field.name,
        initialDate: initial,
        firstDate: initial != null && initial.isBefore(first) ? initial : first,
        lastDate: initial != null && initial.isAfter(last) ? initial : last,
      );
      return selected?.toIso8601String().substring(0, 10);
    }
    if (field.type == 'TIME') {
      final selected = await showAppTimePicker(
        context,
        title: field.name,
        initialTime: _parseTime(value),
        alwaysUse24HourFormat: true,
      );
      if (selected == null) return null;
      return '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    }

    final options = {
      for (final option in _options(context, field)) option.value: option.label,
    };
    if (value != null && value.isNotEmpty) {
      options.putIfAbsent(value, () => value);
    }
    final selected = await showAppChoiceDialog(
      context,
      title: field.name,
      options: [
        for (final option in options.entries)
          AppChoiceOption(value: option.key, label: option.value),
      ],
      selected: {if (value != null && value.isNotEmpty) value},
      singleSelection: true,
    );
    return selected?.firstOrNull;
  }

  DateTime? _parseDate(String? value) {
    if (value == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return null;
    }
    final parsed = DateTime.tryParse(value);
    return parsed?.toIso8601String().substring(0, 10) == value ? parsed : null;
  }

  TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$')
        .firstMatch(value);
    if (match == null) return null;
    return TimeOfDay(
      hour: int.parse(match.group(1)!),
      minute: int.parse(match.group(2)!),
    );
  }
}
