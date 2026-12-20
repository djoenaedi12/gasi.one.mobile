import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_date_picker.dart';
import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/inputs/app_choice_option.dart';
import '../../design_system/components/inputs/app_radio_group.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../localization/request_localizations.dart';
import 'request_filters.dart';

abstract final class RequestStandardFilters {
  static const _periodFromKey = 'periodFrom';
  static const _periodToKey = 'periodTo';
  static const _periodPresetKey = 'periodPreset';
  static List<RequestFilterDefinition> build(
    BuildContext context,
    RequestMode mode,
    RequestQuery query, {
    required RequestReferenceRepository references,
  }) {
    final strings = RequestLocalizations.of(context);
    final requestStrings = strings;
    final isSubmission = mode == RequestMode.submission;
    final statusKey = requestStatusFilterKey(mode);
    final selectedStatuses = _strings(query.filters[statusKey]);
    final period = _period(query.filters);
    final periodPreset = _periodPreset(query.filters, period);
    final employees = RequestEmployeeFilter.read(query);
    return [
      RequestFilterDefinition.choice(
        title: strings.statusFilter,
        label: _statusLabel(
          strings.statusFilter,
          requestStrings,
          selectedStatuses,
        ),
        selectionKey: statusKey,
        selected: selectedStatuses,
        singleSelection: !isSubmission,
        options: [
          for (final value in [
            if (isSubmission) WorkflowStatus.drafted.wireValue,
            'PENDING',
            if (isSubmission) WorkflowStatus.pulledBack.wireValue,
            'APPROVED',
            'REJECTED',
            'CANCELLED',
          ])
            AppChoiceOption(value: value, label: requestStrings.status(value)),
        ],
      ),
      if (!isSubmission)
        RequestFilterDefinition.multiSelectReference(
          title: strings.employee,
          references: references,
          kind: RequestReferenceKind.employee,
          selected: employees,
          selectionKey: RequestEmployeeFilter.selectionKey,
          removedKeys: RequestEmployeeFilter.keys,
        ),
      RequestFilterDefinition(
        label: _periodLabel(context, strings, periodPreset, period),
        active: periodPreset != _PeriodPreset.allTime,
        clear: const RequestFilterUpdate(
          removedKeys: {_periodFromKey, _periodToKey, _periodPresetKey},
        ),
        open: (dialogContext) async {
          final result = await _showPeriodFilterDialog(
            dialogContext,
            title: strings.period,
            selectedPreset: periodPreset,
            selectedRange: period,
          );
          if (result == null) return null;
          if (result.preset == _PeriodPreset.allTime) {
            return const RequestFilterUpdate(
              removedKeys: {_periodFromKey, _periodToKey, _periodPresetKey},
            );
          }
          final range = result.range;
          if (range == null) return null;
          return RequestFilterUpdate(
            values: {
              _periodFromKey: _date(range.start),
              _periodToKey: _date(range.end),
              _periodPresetKey: result.preset.name,
            },
          );
        },
      ),
    ];
  }

  static Set<String> _strings(Object? value) => value is List
      ? {for (final item in value.whereType<String>()) item}
      : const {};

  static DateTimeRange? _period(Map<String, Object?> filters) {
    final from = DateTime.tryParse(filters[_periodFromKey] as String? ?? '');
    final to = DateTime.tryParse(filters[_periodToKey] as String? ?? '');
    return from == null || to == null
        ? null
        : DateTimeRange(start: from, end: to);
  }

  static _PeriodPreset _periodPreset(
    Map<String, Object?> filters,
    DateTimeRange? period,
  ) {
    final value = filters[_periodPresetKey];
    for (final preset in _PeriodPreset.values) {
      if (preset.name == value) return preset;
    }
    return period == null ? _PeriodPreset.allTime : _PeriodPreset.customRange;
  }

  static String _statusLabel(
    String fallback,
    RequestLocalizations strings,
    Set<String> selected,
  ) {
    if (selected.isEmpty) return fallback;
    final first = strings.status(selected.first);
    return selected.length == 1 ? first : '$first +${selected.length - 1}';
  }

  static String _periodLabel(
    BuildContext context,
    RequestLocalizations strings,
    _PeriodPreset preset,
    DateTimeRange? period,
  ) {
    if (preset == _PeriodPreset.allTime) return strings.period;
    if (preset != _PeriodPreset.customRange) {
      return _periodPresetLabel(strings, preset);
    }
    if (period == null) return strings.period;
    final format = MaterialLocalizations.of(context).formatCompactDate;
    return '${format(period.start)} – ${format(period.end)}';
  }

  static String _periodPresetLabel(
    RequestLocalizations strings,
    _PeriodPreset preset,
  ) => switch (preset) {
    _PeriodPreset.allTime => strings.allTime,
    _PeriodPreset.thisMonth => strings.thisMonth,
    _PeriodPreset.last30Days => strings.last30Days,
    _PeriodPreset.thisYear => strings.thisYear,
    _PeriodPreset.customRange => strings.customRange,
  };

  static String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}

enum _PeriodPreset { allTime, thisMonth, last30Days, thisYear, customRange }

final class _PeriodFilterResult {
  const _PeriodFilterResult({required this.preset, required this.range});

  final _PeriodPreset preset;
  final DateTimeRange? range;
}

Future<_PeriodFilterResult?> _showPeriodFilterDialog(
  BuildContext context, {
  required String title,
  required _PeriodPreset selectedPreset,
  required DateTimeRange? selectedRange,
}) => showDialog<_PeriodFilterResult>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _PeriodFilterDialog(
    title: title,
    selectedPreset: selectedPreset,
    selectedRange: selectedRange,
  ),
);

class _PeriodFilterDialog extends StatefulWidget {
  const _PeriodFilterDialog({
    required this.title,
    required this.selectedPreset,
    required this.selectedRange,
  });

  final String title;
  final _PeriodPreset selectedPreset;
  final DateTimeRange? selectedRange;

  @override
  State<_PeriodFilterDialog> createState() => _PeriodFilterDialogState();
}

class _PeriodFilterDialogState extends State<_PeriodFilterDialog> {
  final _form = GlobalKey<FormState>();

  Future<void> _select(_PeriodPreset preset) async {
    DateTimeRange? range = _presetRange(preset);
    if (preset == _PeriodPreset.customRange) {
      range = await showAppDateRangePicker(
        context,
        initialDateRange: widget.selectedRange,
        firstDate: DateTime(1990),
        lastDate: DateTime(2050),
      );
      if (!mounted) return;
      if (range == null) {
        _form.currentState?.reset();
        return;
      }
    }
    Navigator.pop(context, _PeriodFilterResult(preset: preset, range: range));
  }

  DateTimeRange? _presetRange(_PeriodPreset preset) {
    final today = DateUtils.dateOnly(DateTime.now());
    return switch (preset) {
      _PeriodPreset.allTime || _PeriodPreset.customRange => null,
      _PeriodPreset.thisMonth => DateTimeRange(
        start: DateTime(today.year, today.month),
        end: DateTime(today.year, today.month + 1, 0),
      ),
      _PeriodPreset.last30Days => DateTimeRange(
        start: today.subtract(const Duration(days: 29)),
        end: today,
      ),
      _PeriodPreset.thisYear => DateTimeRange(
        start: DateTime(today.year),
        end: DateTime(today.year, 12, 31),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    return AppDialog(
      header: AppDialogHeader(title: widget.title),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Form(
          key: _form,
          child: AppRadioGroup<_PeriodPreset>(
            label: widget.title,
            labelVisible: false,
            compact: true,
            value: widget.selectedPreset,
            options: [
              for (final preset in _PeriodPreset.values)
                AppChoiceOption(
                  value: preset,
                  label: RequestStandardFilters._periodPresetLabel(
                    strings,
                    preset,
                  ),
                ),
            ],
            onChanged: (preset) {
              if (preset != null) _select(preset);
            },
            onReselected: (preset) {
              if (preset == _PeriodPreset.customRange) _select(preset);
            },
          ),
        ),
      ),
    );
  }
}
