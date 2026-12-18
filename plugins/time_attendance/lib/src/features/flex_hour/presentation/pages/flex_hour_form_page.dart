import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_form_page.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../domain/entities/flex_hour.dart';
import '../../domain/entities/flex_hour_draft.dart';
import '../../domain/repositories/flex_hour_repository.dart';
import '../cubits/flex_hour_form_cubit.dart';

class FlexHourFormPage extends StatelessWidget {
  const FlexHourFormPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.contextProvider,
    this.request,
  });

  final FlexHourRepository repository;
  final AttachmentRepository attachments;
  final BusinessContextProvider contextProvider;
  final FlexHour? request;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AttendanceRequestFormPage<
      FlexHour,
      FlexHourDraft,
      FlexHourFormValues,
      FlexHourFormCubit
    >(
      createCubit: () => FlexHourFormCubit(
        repository: repository,
        contextProvider: contextProvider,
        request: request,
      ),
      attachments: attachments,
      request: request,
      title: request == null ? strings.newFlexHour : strings.editFlexHour,
      requestName: strings.flexHour,
      fieldsBuilder: _scheduleSection,
    );
  }

  Widget _scheduleSection(BuildContext context, FlexHourFormCubit cubit) {
    final strings = TimeAttendanceLocalizations.of(context);
    final state = cubit.state;
    final values = state.values;
    final onChanged = cubit.setValues;
    final from = values.dateFrom;
    final to = values.dateTo;
    final range = from == null || to == null || to.isBefore(from)
        ? null
        : DateTimeRange(start: from, end: to);
    return RequestFormSection(
      title: strings.workSchedule,
      children: [
        AppDateRangeFormField(
          label: strings.effectivePeriod,
          hint: strings.chooseDateRange,
          value: range,
          formatter: (_, value) =>
              formatAttendanceDateRange(value.start, value.end, strings),
          requiredIndicator: true,
          validator: (value) => value == null ? strings.requiredField : null,
          firstDate: DateTime(1990),
          lastDate: DateTime(2050),
          allowSingleDay: true,
          onChanged: (value) => onChanged((
            dateFrom: value.start,
            dateTo: value.end,
            shift: values.shift,
          )),
        ),
        AppPickerFormField<RequestReference>(
          label: strings.shift,
          hint: strings.chooseShift,
          value: values.shift,
          labelOf: (value) => value.label,
          requiredIndicator: true,
          validator: (value) => value == null ? strings.requiredField : null,
          onPick: (context) => PickerScope.of(context).open(
            context,
            RequestPickerKeys.shift,
            request: PickerRequest(title: strings.shift),
          ),
          onChanged: (value) =>
              onChanged((dateFrom: from, dateTo: to, shift: value)),
        ),
      ],
    );
  }
}
