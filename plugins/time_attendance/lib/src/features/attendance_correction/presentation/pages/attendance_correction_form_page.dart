import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_draft.dart';
import '../../domain/entities/attendance_correction_type.dart';
import '../../domain/repositories/attendance_correction_repository.dart';
import '../cubits/attendance_correction_form_cubit.dart';
import '../widgets/attendance_correction_formatters.dart';
import '../widgets/attendance_correction_record.dart';

class AttendanceCorrectionFormPage extends StatelessWidget {
  const AttendanceCorrectionFormPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.contextProvider,
    required this.attendanceRecords,
    this.initialDate,
    this.request,
  });

  final AttendanceCorrectionRepository repository;
  final AttachmentRepository attachments;
  final BusinessContextProvider contextProvider;
  final AttendanceRecordRepository attendanceRecords;
  final AttendanceCorrection? request;
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestFormPage<
      AttendanceCorrection,
      AttendanceCorrectionDraft,
      AttendanceCorrectionFormValues,
      AttendanceCorrectionFormCubit
    >(
      createCubit: () => AttendanceCorrectionFormCubit(
        repository: repository,
        contextProvider: contextProvider,
        request: request,
        initialDate: initialDate == null
            ? null
            : DateUtils.dateOnly(initialDate!),
      ),
      attachments: attachments,
      request: request,
      title: request == null
          ? strings.newAttendanceCorrection
          : strings.editAttendanceCorrection,
      requestName: strings.attendanceCorrection,
      fieldsBuilder: _attendanceFields,
      skeletonSections: [
        (
          title: strings.attendanceDetails,
          fieldCount:
              (request?.type ?? AttendanceCorrectionType.both) ==
                  AttendanceCorrectionType.both
              ? 4
              : 3,
        ),
      ],
    );
  }

  Widget _attendanceFields(
    BuildContext context,
    AttendanceCorrectionFormCubit cubit,
  ) {
    final strings = TimeAttendanceLocalizations.of(context);
    final state = cubit.state;
    final values = state.values;
    final onChanged = cubit.setValues;
    final targetEmployee = state.assignment
        ? state.assignee
        : request?.metadata.employee ?? contextProvider.activeContext?.employee;
    final attendanceDate = values.attendanceDate;
    final type = values.type;
    final checkIn = values.checkIn;
    final checkOut = values.checkOut;
    final invalidCheckOut =
        type == AttendanceCorrectionType.both &&
        checkIn != null &&
        checkOut != null &&
        !checkOut.isAfter(checkIn);
    return AppFormSection(
      title: strings.attendanceDetails,
      children: [
        AppDateFormField(
          label: strings.attendanceDate,
          hint: strings.chooseDateRange,
          value: attendanceDate,
          firstDate: DateTime(1990),
          lastDate: DateTime(2050),
          requiredIndicator: true,
          validator: (value) => value == null ? strings.requiredField : null,
          onChanged: (value) => onChanged((
            type: type,
            attendanceDate: value,
            checkIn: checkIn,
            checkOut: checkOut,
          )),
        ),
        if (attendanceDate != null && targetEmployee != null)
          AttendanceCorrectionRecord(
            repository: attendanceRecords,
            employeeId: targetEmployee.id,
            date: attendanceDate,
          ),
        AppPickerFormField<AttendanceCorrectionType>(
          label: strings.correctionType,
          value: type,
          labelOf: (value) => formatCorrectionType(value, strings),
          requiredIndicator: true,
          onPick: (context) => _pickCorrectionType(context, type, strings),
          onChanged: (value) {
            if (value != null) {
              onChanged((
                type: value,
                attendanceDate: attendanceDate,
                checkIn: checkIn,
                checkOut: checkOut,
              ));
            }
          },
        ),
        if (type.includesCheckIn)
          AppPickerFormField<DateTime>(
            label: strings.checkIn,
            hint: strings.chooseDateRange,
            value: checkIn,
            icon: Icons.schedule_outlined,
            labelOf: (value) => formatAttendanceTime(
              value,
              attendanceDate,
              strings,
              includeDate: true,
            ),
            requiredIndicator: true,
            validator: (value) => value == null ? strings.requiredField : null,
            onPick: (context) => showAppDateTimePicker(
              context,
              title: strings.checkIn,
              initialDate:
                  checkIn ??
                  attendanceDate ??
                  (type.includesCheckOut ? checkOut : null),
              firstDate: DateTime(1990),
              lastDate:
                  (type.includesCheckOut ? checkOut : null) ?? DateTime(2050),
              alwaysUse24HourFormat: true,
            ),
            onChanged: (value) => onChanged((
              type: type,
              attendanceDate: attendanceDate,
              checkIn: value,
              checkOut: checkOut,
            )),
          ),
        if (type.includesCheckOut)
          AppPickerFormField<DateTime>(
            label: strings.checkOut,
            hint: strings.chooseDateRange,
            value: checkOut,
            icon: Icons.schedule_outlined,
            labelOf: (value) => formatAttendanceTime(
              value,
              attendanceDate,
              strings,
              includeDate: true,
            ),
            requiredIndicator: true,
            errorText: invalidCheckOut ? strings.invalidCheckOut : null,
            validator: (value) => value == null ? strings.requiredField : null,
            onPick: (context) => showAppDateTimePicker(
              context,
              title: strings.checkOut,
              initialDate:
                  checkOut ??
                  (type.includesCheckIn ? checkIn : null) ??
                  attendanceDate,
              firstDate:
                  (type.includesCheckIn ? checkIn : null) ?? DateTime(1990),
              lastDate: DateTime(2050),
              alwaysUse24HourFormat: true,
            ),
            onChanged: (value) => onChanged((
              type: type,
              attendanceDate: attendanceDate,
              checkIn: checkIn,
              checkOut: value,
            )),
          ),
      ],
    );
  }

  Future<AttendanceCorrectionType?> _pickCorrectionType(
    BuildContext context,
    AttendanceCorrectionType selected,
    TimeAttendanceLocalizations strings,
  ) async {
    final result = await showAppChoiceDialog(
      context,
      title: strings.correctionType,
      selected: {selected},
      singleSelection: true,
      barrierDismissible: true,
      options: [
        for (final type in AttendanceCorrectionType.values)
          AppChoiceOption(
            value: type,
            label: formatCorrectionType(type, strings),
          ),
      ],
    );
    return result?.firstOrNull;
  }
}
