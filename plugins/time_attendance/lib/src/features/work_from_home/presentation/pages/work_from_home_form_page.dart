import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../domain/entities/work_from_home.dart';
import '../../domain/entities/work_from_home_draft.dart';
import '../../domain/repositories/work_from_home_repository.dart';
import '../cubits/work_from_home_form_cubit.dart';
import '../widgets/work_from_home_formatters.dart';

class WorkFromHomeFormPage extends StatefulWidget {
  const WorkFromHomeFormPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.contextProvider,
    this.request,
  });

  final WorkFromHomeRepository repository;
  final AttachmentRepository attachments;
  final BusinessContextProvider contextProvider;
  final WorkFromHome? request;

  @override
  State<WorkFromHomeFormPage> createState() => _WorkFromHomeFormPageState();
}

class _WorkFromHomeFormPageState extends State<WorkFromHomeFormPage> {
  final _location = TextEditingController();

  @override
  void initState() {
    super.initState();
    _location.text = widget.request?.location ?? '';
  }

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestFormPage<
      WorkFromHome,
      WorkFromHomeDraft,
      WorkFromHomeFormValues,
      WorkFromHomeFormCubit
    >(
      createCubit: () => WorkFromHomeFormCubit(
        repository: widget.repository,
        contextProvider: widget.contextProvider,
        runDurationRequest: (request) => AppLoading.run(
          request,
          status: AppLocalizations.of(context).loading,
        ),
        request: widget.request,
      ),
      attachments: widget.attachments,
      request: widget.request,
      title: widget.request == null
          ? strings.newWorkFromHome
          : strings.editWorkFromHome,
      requestName: strings.workFromHome,
      fieldsBuilder: _fields,
      skeletonSections: [
        (title: strings.dates, fieldCount: 2),
        (title: strings.workLocationSection, fieldCount: 2),
      ],
      listenWhen: (previous, current) =>
          current.values.durationFailed && !previous.values.durationFailed,
      listener: (context, _) => AppSnackbar.error(
        context,
        TimeAttendanceLocalizations.of(context).durationUnavailable,
      ),
      saveFailureMessage: (context, failure) =>
          failure.code == WorkFromHomeFormCubit.durationUnavailable
          ? TimeAttendanceLocalizations.of(context).durationUnavailable
          : null,
    );
  }

  Widget _fields(BuildContext context, WorkFromHomeFormCubit cubit) {
    final strings = TimeAttendanceLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        _datesSection(context, cubit, strings),
        AppFormSection(
          title: strings.workLocationSection,
          children: [
            AppPickerFormField<RequestReference>(
              label: strings.workingLocation,
              hint: strings.chooseWorkingLocation,
              value: cubit.state.values.workingLocation,
              labelOf: (value) => value.label,
              requiredIndicator: true,
              validator: (value) =>
                  value == null ? strings.requiredField : null,
              onPick: (context) => PickerScope.of(context).open(
                context,
                RequestPickerKeys.workingLocation,
                request: PickerRequest(title: strings.workingLocation),
              ),
              onChanged: cubit.setWorkingLocation,
            ),
            AppTextFormField(
              controller: _location,
              label: strings.locationDetail,
              hint: strings.locationDetailHint,
              inputFormatters: [LengthLimitingTextInputFormatter(100)],
              onChanged: cubit.setLocation,
            ),
          ],
        ),
      ],
    );
  }

  Widget _datesSection(
    BuildContext context,
    WorkFromHomeFormCubit cubit,
    TimeAttendanceLocalizations strings,
  ) {
    final state = cubit.state.values;
    final from = state.dateFrom;
    final to = state.dateTo;
    final period = from == null || to == null || to.isBefore(from)
        ? null
        : DateTimeRange(start: from, end: to);
    final duration = state.duration;

    return AppFormSection(
      title: strings.dates,
      children: [
        AppDateRangeFormField(
          label: strings.dateRange,
          hint: strings.chooseDateRange,
          value: period,
          formatter: (_, range) =>
              formatAttendanceDateRange(range.start, range.end, strings),
          requiredIndicator: true,
          validator: (value) => value == null ? strings.requiredField : null,
          firstDate: DateTime(1990),
          lastDate: DateTime(2050),
          allowSingleDay: true,
          onChanged: (range) =>
              unawaited(cubit.setDateRange(from: range.start, to: range.end)),
        ),
        AppValueField(
          label: strings.duration,
          enabled: false,
          value: duration == null
              ? '—'
              : formatWorkFromHomeDuration(duration, strings),
          helperText: state.durationFailed ? strings.durationUnavailable : null,
        ),
        if (state.durationFailed)
          AppButton.link(
            label: RequestLocalizations.of(context).retry,
            onPressed: cubit.calculateDuration,
          ),
      ],
    );
  }
}
