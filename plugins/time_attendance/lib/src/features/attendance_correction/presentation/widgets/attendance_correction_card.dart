import 'package:flutter/material.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../../../shared/requests/presentation/attendance_request_card.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_type.dart';
import 'attendance_correction_formatters.dart';

class AttendanceCorrectionCard extends StatelessWidget {
  const AttendanceCorrectionCard({super.key, required this.request});

  final AttendanceCorrection request;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final checkIn = formatAttendanceTime(
      request.checkIn,
      request.attendanceDate,
      strings,
    );
    final checkOut = formatAttendanceTime(
      request.checkOut,
      request.attendanceDate,
      strings,
    );
    final times = switch (request.type) {
      AttendanceCorrectionType.checkIn => checkIn,
      AttendanceCorrectionType.checkOut => checkOut,
      AttendanceCorrectionType.both => '$checkIn – $checkOut',
    };
    return AttendanceRequestCard(
      request: request,
      detail: '${formatCorrectionType(request.type, strings)} · $times',
      detailIcon: Icons.schedule_outlined,
    );
  }
}
