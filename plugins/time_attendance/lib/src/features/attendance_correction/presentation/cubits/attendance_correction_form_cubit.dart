import '../../../../shared/requests/presentation/attendance_form_cubit.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_draft.dart';
import '../../domain/entities/attendance_correction_type.dart';
import '../../domain/repositories/attendance_correction_repository.dart';

typedef AttendanceCorrectionFormValues = ({
  AttendanceCorrectionType type,
  DateTime? attendanceDate,
  DateTime? checkIn,
  DateTime? checkOut,
});

final class AttendanceCorrectionFormCubit
    extends
        AttendanceFormCubit<
          AttendanceCorrection,
          AttendanceCorrectionDraft,
          AttendanceCorrectionFormValues
        > {
  AttendanceCorrectionFormCubit({
    required AttendanceCorrectionRepository repository,
    required super.contextProvider,
    super.request,
    DateTime? initialDate,
  }) : super(
         repository: repository,
         entityType: 'AttendanceCorrection',
         initialValues: (
           type: request?.type ?? AttendanceCorrectionType.both,
           attendanceDate: request?.attendanceDate ?? initialDate,
           checkIn: request?.checkIn,
           checkOut: request?.checkOut,
         ),
       );

  @override
  bool get reasonRequired => true;

  @override
  bool get validValues {
    final values = state.values;
    final checkIn = values.checkIn;
    final checkOut = values.checkOut;
    if (values.attendanceDate == null) return false;
    return switch (values.type) {
      AttendanceCorrectionType.checkIn => checkIn != null,
      AttendanceCorrectionType.checkOut => checkOut != null,
      AttendanceCorrectionType.both =>
        checkIn != null && checkOut != null && checkOut.isAfter(checkIn),
    };
  }

  @override
  AttendanceCorrectionDraft buildDraft(
    String description,
  ) => AttendanceCorrectionDraft.fromCommon(
    buildAttendanceDraft(
      dateFrom: state.values.attendanceDate!,
      dateTo: state.values.attendanceDate!,
      description: description,
    ),
    type: state.values.type,
    checkIn: state.values.type.includesCheckIn ? state.values.checkIn : null,
    checkOut: state.values.type.includesCheckOut ? state.values.checkOut : null,
  );
}
